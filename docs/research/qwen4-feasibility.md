# Qwen4-35B-A3B in inky ("tachikoma"): feasibility

Research only, 2026-12-04. Nothing was built, downloaded (beyond config, index, tokenizer files and safetensors headers), or run.

Sources read: Tim Kellogg's post [1], the Qwen model card [2] with its `config.json`, `model.safetensors.index.json`, the safetensors headers of all 33 shards (tensor shapes only), the `ple_embedding` integer tensors, `qwen4_detector.py`, `tokenizer-compat/chat_template.jinja`, `README-tokenizer.md` and `LICENSE`; the HF blog [3], the vLLM blog [4], the Unsloth Engram README [5], the ggml-org GGUF card [6], llama.cpp PR #33626 [7], the mlx-lm draft PR #2140 [8], the mlx-community oQ4e and 4-bit cards [9][10], the AtomicChat GGUF card [11], Qwen's score chart [12], the Inkling 2 Mini announcement [13], and inky's own `docs/DESIGN.md` and `docs/DSPARK.md` (release checkout at `work/inky-release-latest`, 4d4aef1).

The model is one to two days old. The llama.cpp support merged on 2026-12-03, and the mlx-lm support is still a draft. Expect template and parser bugs in every engine for a while.

---

## 1. Architecture

Every figure below comes from `config.json` or the safetensors headers unless another source is named. Parameter counts are summed from the tensor shapes.

| | Qwen4-35B-A3B |
|---|---|
| Layers | 40, in 10 blocks of [3 × Gated DeltaNet + 1 × Qwen Sparse Attention (QSA)]. Every layer is followed by an MoE (`full_attention_interval: 4`). |
| Hidden size | 2048. The residual is **4 streams × 2048** ("hyper-connections", `hc_count 4`, low-rank mixing gates of rank 256 before every attention and MoE block). |
| Linear attention (30 layers) | Gated DeltaNet: 16 QK heads, 32 V heads, head dim 128, causal conv kernel 4, state kept in fp32 (`mamba_ssm_dtype float32`). |
| Full attention (10 layers) | QSA. GQA with 16 Q heads, 2 KV heads, head dim 256, partial RoPE (25%, 64 dims; interleaved M-RoPE that reduces to 1-D for text), sigmoid output gate (q_proj is 8192 wide = Q + gate). **Sparse**: an MQA indexer (4 query heads, 1 key head, dim 128) scores the context in blocks of 4 tokens (keys averaged), and each query attends to its top 512 blocks (2,048 tokens) plus the trailing partial block. No sliding window. |
| KV per token | Only the 10 QSA layers keep KV: 10 × 2 heads × 256 × (K+V) = 10,240 elements, so **20 KiB bf16 or 10 KiB 8-bit**, plus indexer keys of about 320 elements per token (128 per 4-token block per layer). That totals **≈10.3 KiB per token at 8-bit**. The MTP layer adds one more QSA layer's worth when it drafts. vLLM's "1M tokens = 8 GiB" is quoted at NVFP4 KV [4]. |
| Recurrent state per lane | GDN: 30 × 32 heads × 128 × 128 × fp32 = **62.9 MB**. Conv rows ≈1.5 MB. Fixed size, whatever the context. |
| MoE | 256 routed experts, **top-8**, plus 1 shared expert with a sigmoid gate. Expert intermediate size 512 (fused gate_up [256, 1024, 2048], down [256, 2048, 512]). |
| Parameters (my sums from the headers) | Routed experts 32.21B. Gated DeltaNet 1.01B. QSA 0.29B. Hyper-connections 0.34B. Shared experts 0.13B. Embedding 0.51B and lm_head 0.51B (untied, vocab 248,320). **Backbone 35.04B.** N-gram table 20.48B. MTP 0.86B. Vision 0.45B. All in BF16, 113.6 GB in total. |
| Active per token | **≈3.3B matmul weights** (1.0B routed + 1.8B dense + 0.5B lm_head), plus an embedding row and 16 n-gram rows gathered. Qwen's own figures disagree: the card says "3B", the HF blog says "≈3.8B" [2][3]. |
| Context | 1,048,576 native. Output caps are 262K reasoning and 131K answer [2]. |
| N-gram table ("PLE", Engram-style) | One table at **decoder layer index 1** (the second layer; `ple_layer_ids: [2]` in config). It has **16 hash heads**: 8 for the bigram and 8 for the trigram ending at the current token. Each head is its own region of about 10M rows, with prime sizes 10,000,019 … 10,000,339 (offsets and sizes are stored as tensors). That is 160,003,584 rows (padded to a multiple of 512) × **128 wide**, BF16, stored in 128 shards. The hash is multiplicative-XOR with three 64-bit multipliers (`layer_multipliers` = 23703573157769, 20109073645365, 8052911324071), taken mod each head's prime. I have not read the exact formula; it is in transformers PR #51678. Per token, 16 rows × 128 = a 2,048-wide vector, 4 KiB at bf16. It goes through key and value projections (2048→8192 and 2048→2048) and norms, is gated into each of the 4 residual streams (the gate is set from the layer-1 streams), and then passes through a short conv (kernel 4, 8192 channels) [1][3][4]. |
| Drafting module ("2B MTP") | One MTP layer: fc_embedding/fc_hidden (2048²), then **a full QSA attention layer plus a full 256-expert MoE** with hyper-connections. It shares the embedding and lm_head. That is 0.86B of its own weights; the "2B" counts the shared lm_head and embeddings. It is trained for multi-step drafting, and vLLM runs 3 draft tokens with ≈2.25 accepted per step at concurrency 1 [4]. |
| Tokenizer | Qwen3.5 BPE vocabulary via `tiktoken` (`tiktoken.model`), vocab 248,320. The reference encoder `encoding_qwen4.py` needs `trust_remote_code`. A Jinja "compat" template is backward-compat only, and its control-token IDs can differ from the reference [2]. |
| Chat format | `<|im_start|>role\n…<|im_end|>`. The generation prompt ends `<|im_start|>assistant\n<think>`. `reasoning_effort` (`xhigh`/`high` default/`low`/`off`) is injected as a system line. Tool results use a **`tool` role** (`<|im_start|>tool\n…`). |
| Tool calls | Qwen3-Coder-style XML, not JSON: `<tool_call>\n<function=NAME>\n<parameter=KEY>\nVALUE\n</parameter>\n</function>\n</tool_call>`. Argument types are recovered from the JSON schema (`qwen4_detector.py`). The vLLM and SGLang parsers are named `qwen4`. |
| Licence | **Apache-2.0** (LICENSE file in the repo). That is compatible with inky's GPL-3.0. |

The architecture is the "Qwen3.8-Flash-Next" design [4]. llama.cpp already carried it as `qwen4exp`, and it got Metal sparse-FA work earlier (see §2).

## 2. Engine support today

| Engine | Status | Apple silicon | N-gram table | MTP |
|---|---|---|---|---|
| **llama.cpp** | `qwen4_moe` merged 2026-12-03 (#33626, 74e7f44) [7]. Metal sparse FA landed earlier for qwen4exp (#28098), and an indexer cache memory type exists. One release briefly disabled Qwen4 sparse attention, so check the build. | Yes. Qwen's blog reports a **+22% speedup from MTP (3 drafts) on an Apple M5, Q4** [3]. AtomicChat reports 77 tok/s decode on an M4 Max at IQ2_XS [11]. | Yes: it is the tensor `per_layer_token_embd.weight`, shipped as the second GGUF split. `--ple` swaps table precision, `-ot per_layer_token_embd=CPU` keeps it in RAM, and lazy-load from disk is the default [5][6]. | Yes, as a sidecar GGUF (Q4_0 1.07 GB, Q8_0 2.01 GB, BF16 3.76 GB) [6]. For earlier Qwen MTP, Unsloth noted that MTP is **not supported with `-np > 1`** in llama.cpp. If that still holds, there is no MTP with parallel slots. Unverified for Qwen4. |
| **MLX** | Not upstream: mlx-lm #2140 is a **draft**, text-only, with no kernels; it measured 46 tok/s on an unnamed chip at bf16 [8]. **oMLX** (third party) has custom Metal kernels for QSA and hyper-connections plus SSD offload of the table [3][9]. mlx-vlm loads the oQ builds. | Yes (oMLX, mlx-vlm). The mlx-lm PR has a template bug: pass `--ignore-chat-template`. | oMLX: the table at 4-bit g32 (5 bpw, 12.8 GB), in RAM or SSD-offloaded [9]. mlx-community "-text" builds do not mention it [10]. | oMLX oQ*e-mtp builds include it [9]. Not in the -text builds. |
| **vLLM** | Day-0, with table prefetch from pinned host RAM [4]. | **No.** It targets NVIDIA, AMD and Zhenwu only. | Yes (host RAM, side-stream prefetch). | Yes, 3 drafts. |
| **SGLang** | Day-0 [2][3]. | No. | Yes. | Yes (plus a third-party DFlash2 drafter on the Hub). |

**Quantised releases** (Hub search, 2026-12-04):
- Qwen: BF16 and **FP8** (39.7 GB model + 20.5 GB table).
- ggml-org GGUF: Q2_K 27.9 GB, **Q4_K_M 32.9 GB**, **Q8_0 49 GB**. Non-expert tensors are Q8_0 and hyper-connections BF16.
- Unsloth: UD-IQ1 to UD-Q8_K_XL, with the table bundled at IQ4_NL for ≤Q4, Q5_1 for Q5, and Q8_0 for Q6/Q8.
- Alternate tables: BF16 40.96 GB, Q8_0 21.76 GB, Q5_1 15.36 GB, IQ4_NL 11.52 GB. The table cannot use K-quants because its rows are 128 wide [5].
- mlx-community: 3/4/6-bit and **oQ3e/oQ4e/oQ6e-mtp**. oQ4e is 4.8 bpw backbone: 35.2 GB with the table, 22.4 GB without [9].
- Third-party NVFP4, W4A16 and others.

**Runs on the M5 Max MacBook Pro now with the table active:** llama.cpp master (GGUF, most mature, has a server with parallel slots) and oMLX/mlx-vlm (oQ builds). vLLM and SGLang do not run on Apple silicon.

## 3. Fit on the M5 Max (128 GB, ~525 GB/s)

### Memory

The layout follows inky's quality rules: experts at about 4.5 bpw, attention, embedding and dense parts 8-bit, head Q6_K.

| Item | GB |
|---|---|
| Routed experts 32.2B @ 4.5 bpw | 18.1 |
| Dense (GDN, QSA, hyper-connections, shared, PLE projections) 1.8B @ 8.5 bpw | 1.9 |
| Embedding (Q8) + lm_head (Q6_K) | 0.95 |
| MTP layer | 0.5–1 |
| **Backbone total** | **≈22** (oQ4e measures 22.4 [9]; Q4_K_M ≈ 21 + table) |
| N-gram table | Q8_0 21.8 / BF16 41.0 / IQ4_NL 11.5 |
| KV 8-bit, per lane | 32K: 0.35, 64K: 0.69, 128K: 1.38 |
| KV 8-bit, 24 lanes | 32K: 8.3, 64K: 16.6, 128K: 33.2 |
| GDN + conv state, 24 lanes (fp32) | 1.55 |
| Prefix-reuse start points | **64 MB each**, against Inkling's 3.66 MiB (17×) |

- **The worst case fits.** 24 lanes at a full 128K each, with a Q8_0 table, comes to ≈22 + 1 + 22 + 33 + 1.6 ≈ **80 GB** plus scratch and start points. With the lossless BF16 table it is ≈99 GB. That is tight against the GPU working set, but the table need not be inside it (see the next point).
- **The table can stay out of the GPU working set.** A step at 24 lanes needs only 24 × 16 rows × 256 B ≈ 100 KB of it, so it can sit in an mmap that the CPU gathers from (or the SSD) and never count against the GPU working set.
- **For comparison, Inkling at kv8 uses 16 KiB per token plus 80 MiB of window per lane.** At 128K × 24 that is ≈51 GB. Qwen4's KV is about 1.5× smaller per token.

### Bandwidth per decode step

| | Bytes |
|---|---|
| Batch 1, weights (above layout) | 1.0B routed @4.5 + 1.8B dense @8.5 + lm_head ≈ **2.9 GB** |
| Batch 1, GDN state read+write (fp32) | 0.13 GB |
| Batch 1, total | **≈3.0 GB/token** |
| Inkling, per token | ≈5.4B weight activations, with looping [13]; inky's measured single-stream step is 9.4 ms ≈ 5.3 GB at 565 GB/s (DESIGN.md) |

At batch 1, Qwen4 reads about 55–60% of Inkling's bytes per token.

### Batch 24 at 64K context

| Item | Basis | GB per step |
|---|---|---|
| Routed experts | Uniform-routing estimate of 136.5 of 256 distinct experts per layer, so 17.1B params read | 9.6 |
| Dense + head | | 2.3 |
| GDN state | 24 × 126 MB read+write, fp32 | **3.0** |
| QSA | Per lane: selected KV 10 × 2,048 tokens × 1 KiB = 21 MB, plus a scan of indexer keys 10 × 16K blocks × 128 B = 21 MB. 42 MB × 24. At 128K: 63 MB per lane | 1.0 |
| **Total** | | **≈16 GB** |

**The per-lane cost is the structural win.** A Qwen4 lane costs about **170 MB per token at 64K** (42 MB attention + 126 MB state). An Inkling lane reads **≈1.1 GB per token at 64K** (80 MiB window + 64K × 16 KiB full-attention KV at kv8; DESIGN.md:20). That is about 6.5× less per-lane traffic, and Qwen4's stays almost flat with context because QSA reads a fixed 2,048 tokens. It moves the wide-lane bottleneck from per-lane cache reads (Inkling's limit, DESIGN.md:32) back to expert weights, which are shared across lanes.

### Ceiling estimates

Assumptions: uniform routing (real routing is skewed, so fewer distinct experts, which is optimistic for the ceiling), decode only, no MTP, and no prefill share. Inky's own sustained rates are applied: experts ≈330 GB/s, cache gathers ≈210 GB/s, the rest ≈400 GB/s. A fixed per-pass overhead of roughly 30–40 ms is assumed for 40 un-looped layers, against inky's 58 ms for Inkling's 48 layer applications.

| | Per lane | Aggregate |
|---|---|---|
| Batch 1, theoretical bound | — | 525 / 3.0 ≈ **175 tok/s** |
| Batch 1, realistic (inky-like efficiency) | 100–120 tok/s | |
| 24 lanes, bandwidth bound | — | 16 GB / 525 ≈ 30 ms per step, so **≈790 tok/s** |
| 24 lanes, realistic: step ≈ 29 + 6 + 7.5 + 5 + ~35 fixed ≈ 80 ms | **≈12–18 tok/s** | **≈300–450 tok/s** decode-only |

How the realistic figures compare with inky v3:
- inky v3 sustains 161 output tok/s at 24 lanes, which includes 349 tok/s of prefill on the same GPU. Its decode-only step at a 64K mix by the DESIGN formula is ≈58 + 5 + 24 × 1.1 GB / 210 GB/s ≈ 190 ms, which is ≈125 tok/s.
- So on paper Qwen4 could decode **2–3× more tokens per second** at 24 lanes. It also makes 32+ lanes worthwhile, because the per-lane cost is small.
- **Caveats:**
  - Sparse gathers and the per-query top-512 selection over ctx/4 scores (32K scores per layer per lane at 128K) run less efficiently on Metal than contiguous reads.
  - The fp32 GDN state is a large fixed per-lane cost. Keeping it bf16 would halve it, but that needs a pass-rate check.
  - MTP at 24 lanes verifies 96 tokens per step. That touches ≈244 of 256 experts per layer, and GDN rollback needs per-position state snapshots, so MTP mainly helps at low lane counts.
  - **Tokens/s is not cards/h.** Effort level and output length per card decide that.

## 4. Quality for our workload

Qwen's chart [12] compares Qwen4-35B-A3B with Inkling 2 Mini. Inkling's own page [13] adds the rows Qwen leaves out.

| Benchmark | Qwen4-35B-A3B | Inkling 2 Mini |
|---|---|---|
| DeepSWE v1.1 | **61.8** | 48.2 (both pages agree) |
| Terminal-Bench 4.1 | **21.2** | 5.6 (Inkling's page gives 5.6 for **v4.0**, so the chart may mix versions) |
| FrontierCode-AA 2.0 | 16.1 | 15.1 |
| NL2Repo | **51.7** | 41.8 |
| APEX Agents v1.1 | 59.0 | 50.9 |
| AutomationBench-AA | 57.9 | 41.8 |
| GPQA | 86.9 | 86.9 |
| SWE-bench Verified (bash only) | not reported | 79.2 |
| Terminal-Bench 2.1 | not reported | 71.6 |
| MCP Atlas | not reported | 82.7 |
| BFCL, τ-bench | — | — (neither reports them) |

Caveats:
- These are vendor-run numbers at unstated reasoning effort (probably `high` or `xhigh`), against inky's effort `low`, and in BF16, not a local quant.
- Qwen chose which benchmarks to show and left out SWE-bench Verified.
- The Engram ablation in DeepSeek's paper attributes 24–42% of code-task score to the table [1]. **Table precision is a quality lever:** IQ4_NL has a relative RMSE of 0.076, against 0.005 for Q8_0 [5]. Following the "quality over speed" rule, start with a Q8_0 or BF16 table.
- On the benchmarks closest to sprint-bench (DeepSWE, NL2Repo, Terminal-Bench), Qwen4 shows a **real lead**: +13.6 points on DeepSWE. If that survives quantisation and low effort, the pass rate per card could rise, which compounds with the throughput.

## 5. What inky would need

### New or replaced (model-specific engine and kernels)

1. **Gated DeltaNet** (30 layers). Needs chunked-parallel prefill, the decode recurrence on a 32×128×128 fp32 state, the short conv, the gating, and state snapshot/restore for start points and speculative rollback. This is **large** and new to inky: Inkling's recurrent state is only conv rows. Reference implementations exist in llama.cpp (MIT, Metal), MLX/oMLX and fla.
2. **QSA**. Needs the indexer projection, a 4-token block-mean key cache, top-512 block selection per query per layer, sparse gather attention at head dim 256 with 8:1 GQA, the sigmoid output gate and 64-dim partial RoPE. This is **medium–large**. Inkling's sliding-window and full kernels do not transfer directly, though the paged block machinery does.
3. **Hyper-connections**. The residual is 4 × 2048 with low-rank (256) mix-in and inject gates around every block. This is **medium**, because it touches every layer's glue and the residual buffers.
4. **MoE re-tile**. 256 experts, top-8, intermediate 512, a shared expert with a sigmoid gate, and a different router normalisation. This is **small–medium**: the existing grouped-expert kernels and tiling get retuned.
5. **N-gram table**. Needs the per-head multiplicative-XOR hash mod prime, a CPU-side mmap gather of 16 × 128 rows per token (it can be prefetched at step start, because the token IDs are known before layer 0), the key/value projections, norms, gates and the 8192-channel conv. This is **small–medium**. The exact hash has to be checked against the reference.
6. **MTP drafter**. One QSA + MoE layer on top of inky's existing `verify.rs`/`dspark.rs` verify-and-rollback scaffolding. GDN rollback is new. **Medium**.
7. **Tokenizer and template**:
   - A tiktoken BPE with Qwen's pre-tokeniser regex, where inky has an o200k style.
   - The im_start format with a `tool` role and `reasoning_effort`.
   - XML tool-call parsing and constrained output, where inky's `json_grammar.rs` is JSON-oriented.
   - The OpenAI and Anthropic mapping.

   **Medium.**
8. **Cache layout**:
   - No window blocks any more.
   - Full blocks for 10 layers plus indexer blocks.
   - Start points carry about 64 MB of GDN state, so start-point spacing (EVERY 2,048/4,096) and SSD spill sizing need rethinking.
   - The prefix tree logic itself is unchanged.

   **Medium.**
9. **Loader**. Read the ggml-org/Unsloth GGUF (inky has `gguf.rs`), or convert from FP8/BF16 with inky's own quant policy. **Small–medium.**

### Carries over largely as is

- The HTTP serving API (OpenAI Chat Completions + Anthropic Messages).
- The scheduler, admission, fairness and 429 back-pressure.
- The paged block pool and prefix tree with namespaces.
- The SSD spill tier.
- Mixed prefill and decode steps.
- KV8 as a concept, and the pool sizing logic.
- Stitching and prefix reuse. The policy needs retuning for the large state.
- The sampler and the speculative verify and rejection sampling.
- Record/replay, sprint-bench scoring, and fleet wiring.

### Renaming to "tachikoma"

This needs a model-family seam in `engine.rs`: a layer-type graph, a per-family cache layout and per-family tokenizer and template. Inky's src is ≈105K lines. The Inkling-specific part is roughly `engine.rs` (13.7K) plus ≈9K lines of Metal.

### Rough size

The Qwen4 engine is a new engine of ≈10–15K Rust lines plus ≈5–8K Metal lines. The largest pieces are GDN and QSA. With the agent team, my estimate is **3–6 weeks to an exact, gated, correct-cards run** and further weeks of M5 tuning. GDN prefill and the QSA top-k are the risk items.

## Recommendation

Qwen4-35B-A3B is the strongest candidate seen so far for a second model:
- It is Apache-2.0 and fits easily.
- It reads fewer bytes per token than Inkling.
- Its per-lane cost is roughly 6× lower at long context, which is exactly inky's current bottleneck.
- Its vendor DeepSWE score is 13.6 points above Inkling 2 Mini's.

**Don't start engine work yet.** The two unknowns that decide it are cheap to measure: the real pass rate per card at a local quant and our effort level, and whether a stock engine already gets near inky's cards/h. Run the experiment below first, and decide on tachikoma from its correct-cards/h.

## Cheapest next experiment (not started)

1. **Off the M5 Max MacBook Pro first, on an M5 Mac with 64 GB.**
   - Build llama.cpp master at or after 74e7f44.
   - Serve ggml-org **Q4_K_M** (32.9 GB) with `--ple` pointed at the Unsloth **Q8_0 table** (21.8 GB), and keep the table CPU-side with `-ot per_layer_token_embd=CPU`.
   - Use 4–8 slots and no MTP.
   - Smoke-test the XML tool calls and the `tool` role through the sprint harness on about 10 sprint-bench cards at effort `low` and `high`.
   - The goal here is only to confirm that tool calling and templates work and that cards finish.
2. **Then one MacBook arm, after an AC-power check and with nothing else running.**
   - Run llama.cpp `llama-server` at 24 slots with 128K context, the Q4_K_M backbone, the Q8_0 table and 8-bit KV.
   - Use the same two-hour sprint-bench window and scoring as inky v3.
   - Score **correct cards/hour**, effort `low`, against inky v3's 8.00.
   - Record output tok/s and pass rate separately so the two effects can be told apart.
   - If time allows, add a second arm at effort `high`, and an MTP arm at a low slot count.
   - If the pass rate is clearly above Inkling's, even at llama.cpp's weaker batching, the case for building tachikoma is made. If it isn't, nothing was spent but a window.

---

### Sources
[1] https://timkellogg.me/blog/2026/12/04/qwen4-ngram-memory
[2] https://huggingface.co/Qwen/Qwen4-35B-A3B (config.json, model.safetensors.index.json, shard headers, README-tokenizer.md, qwen4_detector.py, tokenizer-compat/chat_template.jinja, LICENSE)
[3] https://huggingface.co/blog/qwen4
[4] https://vllm.ai/blog/2026-12-04-qwen4-35b-a3b
[5] https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/blob/main/engram/README.md
[6] https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF
[7] https://github.com/ggml-org/llama.cpp/pull/33626 ; Metal sparse FA #28098 (release notes via newreleases.io b10785, v0.4.0)
[8] https://github.com/ml-explore/mlx-lm/pull/2140
[9] https://huggingface.co/mlx-community/Qwen4-35B-A3B-oQ4e-mtp
[10] https://huggingface.co/mlx-community/Qwen4-35B-A3B-4bit-text
[11] https://huggingface.co/AtomicChat/Qwen4-35B-A3B-GGUF
[12] https://qianwen-res.oss-cn-beijing.aliyuncs.com/qwen4-35ba3b/score.png
[13] https://thinkingmachines.ai/news/inkling-2-mini/
[14] inky `docs/DESIGN.md`, `docs/DSPARK.md` at 4d4aef1 
