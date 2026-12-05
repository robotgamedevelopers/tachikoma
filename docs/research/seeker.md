# seeker (chadlyb/seeker): DeepSeek V4.1 Flash on a 128 GB Mac

A read-only study of seeker (https://github.com/chadlyb/seeker), which runs DeepSeek V4.1 Flash on a 128 GB M5 Mac, and of what tachikoma can take from it. Dated 2026-12-05, at commit `ff42a9f` (2026-12-04, "license under Apache-2.0"), 103 commits. Nothing was built or run, and no weights were downloaded. Estimates are paper arithmetic, not M5 measurements. Paths below are relative to the seeker repo. tachikoma is Rust built on inky (inky-engine, hand-fused Metal kernels), so each technique is framed as something to port into a Rust+Metal engine.

## 0. Licence (read first)

- `LICENSE`: **Apache License 2.0**, full text. `NOTICE`: "seeker, Copyright 2026 Chad Barb. Licensed under the Apache License, Version 2.0."
- NOTICE credits three outside sources:
  - `converter/dsconvert.py` re-implements DeepInfer-Mac (Haorui Li, Apache-2.0, commit a4df33c).
  - `deploy.sh` copies DeepInfer-Mac code from an untracked local copy. That code is not in the repo.
  - DeepSeek's `encoding.py` (MIT) is used at run time and is not in the repo.
- Metal sources say in their headers that their arithmetic is copied from MLX v0.32.2 (MIT, Copyright 2023-2026 Apple Inc.): `native/metal/quantized.metal`, the fp8 rounding in `ops.metal`, and the NAX fragment layout in `nax.metal`.
- `native/ARCHITECTURE.md` says engine structure was borrowed from ds4 `b3f5018` (MIT). No ds4 file is vendored, and borrowed code "keeps its license header".
- No per-file SPDX headers on the C sources.

## 1. The model, and how seeker fits it in 128 GB

**DeepSeek V4.1 Flash, release -1017** (`deepseek-ai/DeepSeek-V4.1-Flash-1017`, rev `1bae0e10…`).

Shape, from `native/logs/inspect-20261109.jsonl`, `native/docs/ds4-survey.md` and `native/ARCHITECTURE.md`:

- 40 layers, dim 5120, vocab 129,280.
- **MoE:** 384 routed experts per layer, top-6, plus 1 shared expert. Expert FFN inner dim 2304 (SwiGLU w1, w3, w2).
- **Engram:** a 196B-parameter n-gram-hashed lookup table on layers 1 and 14, about 384M rows per layer, 256 values per row.
- **Hyper-Connections:** 4 residual streams, with a 20-iteration Sinkhorn on a 4x4 mix twice per layer.
- **DSpark/MTP:** 3 draft layers with 128 experts each.

**Parameters.** 748.5B text weights in total (paper figure). My derivation:

- Routed experts: 40 x 384 x 3 x 5120 x 2304 = 543.6B.
- Engram: 196B.
- Dense part: about 8.6B (8.23 GiB at mxfp8).

**Active parameters are not stated in the repo.** Derived: 6 x 40 x 35.4M = 8.5B routed, plus about 8.6B dense, so **about 17B active per token**. Engram adds a few row lookups.

**Attention is not MLA.** It is a single shared 512-dim latent KV row per position, MQA-style:

- 64 query heads of dim 512 read the same row. The q path is low-rank (q_lora 1280). The output is grouped low-rank (`wo_a` in 8 groups, then `wo_b`). There is an attention sink.
- **Every layer** has a 128-token sliding window ring.
- **Compressed sparse attention with cross-layer KV sharing.** Only layers 2, 8, 14 and 20 write compressed KV: 2:1 learned pooling in layers 2, 8 and 14, and 1:1 in layer 20. Other layers read the shared source.
- **A "lightning indexer"** picks the top 512 compressed positions per token. Its keys are dim 128, fp4-rounded, and it scores in layers 2, 8, 14, 20, 24, 28, 32 and 36. From layer 20 there is also a candidate-block prefilter: blocks of 8, best 2,048.
- Layers 0 and 1 use the window only.

**Context.** The model card says about 1M (65,536 x YaRN 16). dsnative caps at 131,072 (`COMP_CAP` in `native/src/engine.c:22`).

**KV per token: 3,200 bytes.**

- Layer 20: 1,024 B of kv plus 256 B of index_k.
- Layers 2, 8 and 14: half that each, because of the 2:1 pooling.

That comes to about 0.4 GiB at 128K and 3.2 GB at 1M, plus a fixed 40 x 128 x 512 x 2 B (about 5 MB) of window rings per sequence. dsnative over-allocates COMP_CAP rows for every source layer, about 0.67 GB per sequence. **There is no KV compression beyond the model's own design.** Values are stored as bf16 containers holding fp8- or fp4-rounded values. Storing them at their real precision would give roughly 1.9 KB per token.

**The 398 GiB build on SSD** (`converter/`, `PAPER.md` §5):

| Tensor class | Format | Size | Where it lives |
|---|---|---|---|
| Routed experts, all 40 layers | **Original FP4 (mxfp4, e8m0 scale per 32), lossless**, MLX layout. One record = w1, w3, w2, padded to 16 KiB, 18,808,832 B | 269 GiB | SSD, streamed into the cache |
| Dense (attention, routers, shared expert, hc, norms) | mxfp8 (lossless re-encoding of FP8), small tensors bf16/f32 | 8.23 GiB | Resident, copied to 256-B-aligned GPU buffers. Mapped safetensors were misaligned and gave NaNs |
| Output head | affine 8-bit, group 64 (cosine 0.99998) | about 0.7 GB | Resident |
| Embeddings | bf16 | 1.3 GB | Resident |
| Engram | affine 4-bit, group 32, 160-B rows (cosine 0.9968) | 114 GiB | SSD, `pread` by row (48 rows in parallel per token) |
| DSpark draft experts | affine 2/2/3-bit | 4.8 GB | Resident when DSpark runs |

**Memory plan** (`native/ARCHITECTURE.md` §Memory):

- `iogpu.wired_limit_mb=114688` (112 GiB GPU).
- About 10 GB resident.
- **95 GiB expert LRU cache** (5,423 slots), split over two Metal buffers because the maximum buffer is 80.6 GiB.
- Reads use `pread` with `F_NOCACHE` directly into the slots: no mmap, no page cache. The page cache was measured slower.
- **The 100 GiB cliff.** A 100 GiB cache put the engine at 115.7 GiB, past the GPU's recommended working set. GPU time went from 43 to 78 ms per token with no swap at all. So 95 GiB is the maximum.

**Quality choice.** FP4 lossless experts beat affine 4-bit, even though affine 4-bit has a weight cosine of 0.9955:

- Agreement with Fireworks serving the same 1017 weights: 97.6% against 95.9% on short prompts, and 96.4% against 95.1% on 8K–32K prompts.
- FP4 is also smaller and no slower.
- Restoring 8-bit Engram or the original head showed no gain.

## 2. Engine architecture

Two engines serve one OpenAI API, `server/dsserve.py`:

- the reference runtime: DeepInfer-Mac on Python/MLX, patched;
- **dsnative** (`native/`): about 11.3K lines of C, Objective-C and Metal. Shaders are compiled at runtime with `newLibraryWithSource`. dsserve loads `libdsnative.dylib` through ctypes (`server/native_llm.py`).

Kernels:

- **`metal/quantized.metal`** (1,077 lines). MLX's `fp_qmv_fast` arithmetic, so results are bit-identical to the reference.
  - Entry points: dense `qmv_fast_mxfp8`; `qmv2_fast` (two projections of one input in one dispatch: w1+w3, wq_a+wkv); `gather_qmv`/`gather2_qmv_fast_mxfp4` (a list of (row, cache-slot) pairs, reading weights straight from the slot, over two slabs); `qmv_rows{2..8}_fast` (M rows with M fixed at compile time, each row bit-identical to one-row); `grouped_qmv_fast` (wo_a's 8 groups in one dispatch); `gather_rows` (4 rows per expert weight read, for prefill); `qmm_mx`/`gather_qmm_mx` (simdgroup_matrix 32x32).
  - Threadgroups are (32,2,1).
- **`metal/ops.metal`** (805 lines). hc_mix_partial plus hc_mix_finish (16 threadgroups, then Sinkhorn on one simdgroup), hc_pre/post, act_quant (a simdgroup per block), router_topk (parallel argmax), index_score_keys, `index_select` (a 16-bit order-key radix select in one 1,024-thread threadgroup, for top-512 and top-2,048 blocks), compress_pool2, attn_core, engram_dequant/gate, moe_sum (adds in the router's order, so the sum does not depend on what was cached), and `gpu_fill`.
- **`metal/nax.metal`** (377 lines). M5 matrix units through Metal 4 MetalPerformancePrimitives `matmul2d`:
  - `nax_qmm` and `nax_gather_qmm` for mxfp8/mxfp4, dequantized to bf16 tiles. About 23 TFLOPS on wq_b at 512 rows.
  - `attn_scores`, `attn_softmax`, `attn_output`: the 64 heads share one key, so attention is a matmul. 1.4 ms per token against 3.4.
  - `index_score_mma`: 16x faster at 20K context.

Scheduling (`ARCHITECTURE.md` §decode step, `src/engine.c`, `src/gpu.m`):

- **Encode ahead.** A command buffer is committed every 8 dispatches without waiting (53.9 against 62.5 ms).
- **One routing sync per layer, without draining the queue.** The router writes ids, then `dsn_batch_mark` signals an MTLSharedEvent. The host spins in `dsn_gpu_wait_mark` while the GPU runs the shared expert. This saved about 6 ms per token over a full drain.
- **Hits first.** Cached experts compute in a command buffer committed before the misses land.
- **`gpu_fill` filler during read waits.** An idle M5 GPU drops to slower clock states (measured at three levels: 32.6, 51.5 and 70 ms per token). A self-recommitting one-simdgroup kernel keeps the clock up: −14% per token.
- **Read queue** (`src/readq.c`): 8 pthread workers, 1 MiB chunks, two priority levels (demand before guess). `promote` turns a guess into a demand read once its layer routes to it; `cancel` drops the unread chunks of an unused guess. Guesses go in at the cold end of the LRU. A claim takes an empty slot before evicting.
- **Mirror:** reads split 70/30 with a second drive (TB5 enclosure) for 19.7 GB/s against 14.0.
- **Provisional routing ("probe")** (`probe_next`, `wait_reads_and_probe`, engine.c:898–1031). While a layer waits on reads, dry passes run the next 2 layers' attention and router on the partial output, and read what they pick. It names 90% of misses, changes no output, and gave +5%.
- **Batched forward** `dsn_engine_forward` (L ≤ 8) plus `dsn_engine_trim`. Every row's arithmetic is bit-identical to single-token decode, so DSpark output equals plain decode exactly.
- **Prefill** (`pf_span`, `pf_moe`, `pf_guess`):
  - It is layer-major over spans of up to 8,192 rows, in 2,048-row chunks, so each expert is read once per span.
  - Next-layer experts are read ahead once 3 rows vote for them.
  - **Prefill records are inserted cold**, so they do not evict decode's working set.
  - Attention's projections run over all rows on the matrix units, and the core runs in blocks of 32 rows.
- **No-wait mode** (optional, lossy, off by default). Missing experts are skipped, lightest first, while the kept experts carry at least 85% of the routing weight.

**Width: one lane.**

- One `dsn_engine` holds one sequence. `dsnative.h` says "calls on one handle must come from one thread at a time".
- dsserve has a single worker thread. Prefix reuse is a snapshot of one conversation (`TODO.md`: "Only one conversation stays cached, so subagents and parallel sessions force full prefills").
- Batch rows exist only for DSpark verify (8) and prefill.
- **Width is limited by SSD bandwidth, not memory.** One exact lane's realistic session read 2,651 GB in 389 s, a 6.8 GB/s average. That is half the internal drive's 14 GB/s and a third of the mirrored 19.7 GB/s. KV is tiny (3.2 KB per token).
- A verify batch did not cut misses per row (16–19 against 15.2 alone), so lanes add reads roughly linearly.

## 3. Claimed numbers, and how they were measured

Machine: M5 Max 128 GB, 1 TB internal SSD, macOS 27.2.

**Session benchmark.** `dsn_run --from-scratch --session` replays a real agent session (`tagrle-codec`: 13 prompt turns of 8,252 tokens and 12 replies of 5,847 tokens), teacher-forced. The cache is 95 GiB.

| Measure | Value |
|---|---|
| Reply decode, exact | **19.5 tok/s** |
| With mirror | 21.4 |
| No-wait at 85% | 22.3–23.3 (+0.07–0.4% NLL) |
| No-wait plus mirror | 24.9 |
| Prefill, prompt turns | 96 tok/s |
| Prefill, large tool results | 103–118 tok/s |
| Prefill, 6,144-token cold prompt | 150 tok/s |
| Whole session | 386 s, against 673 s on the reference runtime |
| Cached-only step | 31.5 ms |
| First token, 1,700-token tool result | about 15 s |
| First token, 6,144 tokens cold | 52 s |

- Other speed figures come from profiles (`--profile`, `DSN_DUP` doubling) and 1,200-token teacher-forced runs (`long1200`). Most come from one run each. They treat differences under 5% as noise.
- **Exactness:**
  - Each kernel was checked bit-for-bit against MLX.
  - Each op was checked against reference dumps (`smoke/dump_reference.py`).
  - Top-token agreement with the reference is 90.8%, against the reference's own 90.8–91.4% under one-ULP noise.
  - A per-step `logits_hash` proves that batching, trim, prefill and the probe are bit-identical.
- **Quality:** NLL and top-token agreement against Fireworks answers from the same 1017 weights (ds4's prompts: 100 short and 9 long).
- **Coding:**
  - SWE-bench Verified, 20 tasks: 19/20 on the paper's scheme with one leak-assisted, then 17/20 on FP4 with reviewers rating fewer patches mergeable (10 against 15).
  - Custom Go tasks: 3/5 to 5/5 across runs with identical settings, so the noise is large.
  - These coding runs were on the reference runtime, not dsnative.
- **Pitfalls they measured:**
  - A Python host binary linked against an old SDK ran Metal about 40% slower: prefill 83 against 133 tok/s.
  - Under launchd without `ProcessType Interactive`, prefill fell from 140 to 123 tok/s.
  - One busy CPU loop in another process cut decode by 15–20%.
  - Two engines at once panicked the Mac.
  - `top_p<1` host sampling over the full vocabulary cost 21 ms per token.

## 4. Techniques to port into tachikoma (Rust+Metal), ranked by expected effect on correct tasks per hour

1. **Cross-lane expert-union batching, layer-major.**
   - Generalise `pf_moe`/`routed` plus `gather2_qmv_fast` and `nax_gather_qmm` (a (row, slot) pair list reading each expert record once per step) from "rows of one sequence" to "rows of all lanes".
   - This is the core of serving any MoE wide: dense weights are read once per step, and each routed expert once per union.
   - Without it, width on a big MoE costs one full weight pass per lane.
2. **Serving-process hygiene.** Cheap, and measured at +14–60%:
   - the main binary linked against the current macOS SDK (`server/pyhost.c`; a Rust binary built on the Mac is fine, but check any Python host);
   - launchd `ProcessType Interactive`;
   - a hard guard against two engines;
   - stay under `recommendedMaxWorkingSetSize`, since the 100 GiB cliff doubled GPU time;
   - buffers of at most 80.6 GiB;
   - no CPU spinners beside the engine.

   Check all of these for inky's server today.
3. **Keep the GPU queue full and the clock up:**
   - commit every N dispatches (`flush_every`);
   - MTLSharedEvent marks instead of `waitUntilCompleted` for any host readback (`dsn_batch_mark`/`dsn_gpu_wait_mark`, `src/gpu.m`);
   - the `gpu_fill` filler (`ops.metal:790`, `dsn_gpu_fill_start`) whenever the host stalls between lane steps.

   Measured gains: −14% (filler), −14% (commit-ahead), −6 ms (marks). **For inky:** measure whether its scheduler has GPU idle gaps between lane batches. If it does, the clock-state drop applies directly.
4. **Matrix-unit kernels for shared-KV attention and prefill** (`metal/nax.metal`): a `matmul2d` tile of 16x32x16 with mxfp4/mxfp8 dequantized to bf16 in threadgroup memory.
   - Attention 2.4x when many heads share a key.
   - The indexer 16x at 20K.
   - Prefill matmuls about 2x over simdgroup_matrix.

   Inky's Inkling attention and prefill should be checked against this: "use the M5 to the max".
5. **Bit-identical batch rows plus a per-step logits hash.** `qmv_rows{M}_fast` uses a compile-time M so the accumulators stay in registers. Each row sums in single-token order. Cost: 6 rows cost about 2x one row.
   - This makes lane batching, speculative verify, trim and prefill provably lossless.
   - It turns quality regressions into a hash diff instead of a pass-rate hunt. That protects correct results.
   - For inky: a loop/batch path that drifts from single-lane is a hidden quality variable.
6. **Prefill cache discipline** (`pf_span`, `pf_guess`, `DSN_PF_COLD`, claim-empty-first):
   - layer-major spans;
   - read-ahead by vote;
   - cold insertion so prefill does not evict decode's hot experts.

   This is relevant whenever weights or KV are tiered (SSD, or a shared cache across lanes).
7. **Demand-first chunked read queue with promote and cancel** (`src/readq.c`), plus 70/30 mirror striping. Only matters for SSD-streamed models: DeepSeek on 128 GB.
8. **Provisional-routing probe** (`probe_next`). +5%, streaming only.
9. **Fast host sampling** (`smoke/speed_patches.py`, `DEEPINFER_FAST_SAMPLING`): a nucleus prefilter by weight threshold, a two-level block draw, f32 weights with f64 sums. Matters if tachikoma samples on the host for many lanes.
10. **Not taken by default: the no-wait mode and bounded replay.** Both are lossy for speed. Policy: nothing lossy is adopted for speed without a pass-rate check.

## 5. DeepSeek V4.1 Flash wide in tachikoma

**Common figures:**

- FP4 experts 269 GiB (289 GB); dense, head and embeddings about 10 GB (9.5 GB read per step).
- Engram 4-bit 114 GiB, fine to leave on SSD: a token reads tens of 160-B rows.
- KV 3.2 KB per token, so lanes x context x 3.2 KB.
- One lane's per-token expert bytes: 6 x 40 x 18.8 MB = 4.5 GB.

**128 GB MacBook (112 GiB GPU budget).**

- Resident: 10 GB. The model cannot be held in memory: even 1.6-bit needs about 122 GB.
- KV is not the constraint:

  | Lanes x context | KV |
  |---|---|
  | 4 x 128K | 1.7 GB |
  | 8 x 128K | 3.4 GB |
  | 16 x 128K | 6.7 GB |
  | 32 x 128K | 13.4 GB (shrinks a 95 GiB cache by about 14%) |
  | 1 x 1M | 3.2 GB |

- **The SSD is the constraint.** One exact lane averages 6.8 GB/s of reads (2,651 GB over 389 s).
  - The internal drive gives 14 GB/s, so about **2x one lane**. A mirror gives 19.7 GB/s, so about **2.9x**.
  - That ceiling is roughly 40–55 tok/s aggregate. More lanes only split it. Hit rate will likely fall as lanes diverge.
  - Batching lanes' prefills into one expert sweep is the one lever. A full sweep reads at most 289 GB (about 21 s) for any number of prompt tokens.
- **Verdict:** 2–3 lanes x 128K at about 13–19 tok/s each. On the MacBook it is a strong single-lane "pro" model, not a wide one.

**512 GB M5 Ultra.** Assumptions, not measured: about 480 GiB GPU wired limit by sysctl, as 112 of 128; about 1.1 TB/s bandwidth, about 2x M5 Max.

All experts become resident: 269 + 10 = 279 GiB, and no SSD streaming. Two memory options:

| Option | Free for KV and buffers | KV budget | Fits | Does not fit |
|---|---|---|---|---|
| A: Engram resident (393 GiB of weights) | about 87 GiB | about 80 GiB = 26.8M tokens | 128 x 128K (16.8M tokens, 54 GB), 64 x 256K, 16 x 1M | |
| B: Engram on SSD | about 200 GiB | about 194 GiB = 65M tokens | 48 x 1M | 64 x 1M (67M tokens) |

Throughput is bandwidth-bound. Per step: 9.5 GB dense, plus the union of experts across B lanes (uniform routing gives an upper bound of 384·(1−(1−1/64)^B) per layer x 40 x 18.8 MB):

| B lanes | Experts per layer | GB per step | Step at 1.1 TB/s | Aggregate tok/s | Per lane |
|---|---|---|---|---|---|
| 1 | 6 | 14 | about 13 ms (about 20 ms with overheads) | about 50 | about 50 |
| 8 | 45 | 43 | 39 ms | about 205 | about 26 |
| 16 | 85 | 73 | 66 ms | about 240 | about 15 |
| 32 | 152 | 124 | 112 ms | about 285 | about 9 |
| 64 | 243 | 192 | 175 ms | about 365 | about 6 |

- Real routing is skewed. The measured union is 121 experts per layer for 100 tokens, against 304 uniform. So these are pessimistic.
- Compute is fine: about 33 GFLOP per token x 365 tok/s ≈ 12 TFLOPS.
- At 128K the indexer adds about 0.2 GB per token per step, about 13 GB at B=64.
- **Verdict:** KV allows 100+ lanes. Bandwidth makes about 8–16 lanes x 128K–256K the sweet spot, at about 15–26 tok/s per lane.
- **Needed in tachikoma:**
  - the DeepSeek V4.1 forward: hc/Sinkhorn, compressed-KV sharing, the indexer and `index_select`, Engram hashing (`smoke/export_engram_hash.py`'s constants);
  - mxfp4/mxfp8 kernels;
  - technique 1 (union batching);
  - per-lane compressed-KV allocation sized to actual context, not COMP_CAP.

## 6. Licence compatibility

seeker is **Apache-2.0**, with MIT-derived Metal from MLX and Apache-derived converter logic from DeepInfer-Mac. tachikoma is **AGPL-3.0** (`gh api repos/robotgamedevelopers/tachikoma/license` gives `AGPL-3.0`). inky is **GPL-3.0**.

- Apache-2.0 is one-way compatible with GPLv3 and AGPLv3. FSF: Apache-2.0 code can go into a (A)GPLv3 work, and the combination is distributed under (A)GPLv3. The reverse is not allowed.
- **We may port seeker code (C and Metal) into tachikoma or inky.** Conditions:
  - keep the Apache-2.0 licence text;
  - carry seeker's NOTICE lines (Chad Barb, plus the DeepInfer-Mac credit if converter logic is used) into our NOTICE;
  - state in each ported file that it was modified, with the source file and commit `ff42a9f`;
  - keep the MLX MIT notice on any kernel arithmetic taken from `quantized.metal`, `ops.metal` or `nax.metal`.
- Apache's patent-termination clause is compatible with GPLv3 and AGPLv3.
- Our AGPL and GPL code cannot flow back into seeker under Apache.
