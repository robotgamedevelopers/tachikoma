# tachikoma roadmap

tachikoma is inky's successor: the same thing on the same hardware, just as specific, but with multiple models (Inkling included). The target is the most correct sprint cards per hour at width on the M5 Max MacBook Pro with 128 GB. It is tuned to that machine as hard as inky is; portability is not a goal. Like inky, it is not built for interactive use: it trades single-lane latency away for width whenever it can. Eventually an M5 Ultra Mac Studio with 512 GB may become a second target, tuned just as specifically. Nothing below 128 GB is a target.

It is written in Rust and Metal, and it starts from inky's engine: inky has a lot of good work in it, and we start from it. The order is: inky as the foundation, then a model-family seam, then the other models ported in. MLX, llama.cpp and Chad's seeker are references and baselines to measure against, never the product. inky remains available for Inkling and receives serious bug fixes only. New engine work belongs in tachikoma.

> "So the other models, you will start with say, inky in rust as a foundation, and then generalize to the other models and port in." Glenn Fiedler, 2026-12-05

## v0.1.0 research

<!-- nova-work:v010:start -->

| feature | done |
|---|:---:|
| Qwen4-35B-A3B feasibility study | ✅ |
| Model survey | ✅ |
| Looped-Qwen4-35B-A3B: loop structure, M5 memory and speed | ✅ |
| DeepSeek Flash on a 128 GB M5 via Chad's seeker | ✅ |
| Map of inky's Rust engine: what is generic, what is Inkling-only | ✅ |
| First measurement: Looped-Qwen4 against stock Qwen4 at T=1, correct sprint cards per hour on the M5 MacBook | ❌ |
| complete | 83% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:v010:end -->

## Foundation: inky's Rust engine

<!-- nova-work:foundation:start -->

| feature | done |
|---|:---:|
| tachikoma starts from inky-engine's Rust and Metal source, with inky's history and licence notices kept | ❌ |
| Every borrowed file credited: original headers kept, modified files marked, a CREDITS.md row per source (and NOTICE for Apache code), checked in CI | ❌ |
| Per-PR CI: unit and smoke tests, about a minute; GPU, functional and TLA+ checks nightly | ❌ |
| Serves Inkling 2 Mini bit-identical to inky in exact mode | ❌ |
| inky's TLA+ models of the lane pool, KV pool and scheduler carried over, trace-checked in CI | ❌ |
| Inkling scored on sprint cards at inky's correct cards per hour, on the M5 MacBook | ❌ |
| Carry one deadline from admission through response delivery | ❌ |
| Keep GPU buffers alive through timeout and isolate failures by lane | ❌ |
| Check long-context prefill, decode and checkpoint restore against a reference | ❌ |
| Qualify full-width serving on matched cards and under sustained load | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:foundation:end -->

## Inkling in its released precision

inky's planned v4 moved here: Glenn decided inky stays on a stable 3.0.x and all further Inkling R&D happens in tachikoma.

<!-- nova-work:inkling-native:start -->

| feature | done |
|---|:---:|
| Native expert precision: serve the release's NVFP4 (layers 0-19) and MXFP8 (20-23) expert bytes unchanged, with four specialised decode kernels | ❌ |
| Tensor-core decode attention on by default (inky #268) | ✅ |
| A better KV cache: the 8-bit cache is the main drift past about 512 tokens | ❌ |
| Built as one target and judged by one scored run on correct cards per hour; a quick KL check per piece on the way in | ❌ |
| complete | 25% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:inkling-native:end -->

## Inkling work from inky

These came from inky's roadmap when inky was set to finish on v3.0.x.

### Inkling: research

<!-- nova-work:inkling-research:start -->

| feature | done |
|---|:---:|
| Prefill share by GPU time or TTFT deadline, not ticks | ❌ |
| Bisect the v2.0.0 long-prefill gap (kv4 vs fp16 A/B) | ❌ |
| Batched B=1 serve path matches solo speed | ❌ |
| Crosspath and ArithKnobs for kv4 and sparse-topk | ❌ |
| Decode-size MoE tile fill and skew-aware expert dispatch | ❌ |
| JSON-grammar sampling over the GPU top-k candidates | ❌ |
| Start points at message and tool-result boundaries, with miss-cause counters | ❌ |
| Replay linked tool turns; measure time to the next actionable tool call | ❌ |
| Reply reuse under KV8 and kv4, proven by crosspath | ❌ |
| Keep tool-turn checkpoints by saved time per byte | ❌ |
| Program-aware scheduling with aging | ❌ |
| Census of repeated non-prefix tool chunks before approximate KV reuse | ❌ |
| Suffix, prompt-lookup and schema drafting into DSpark verify spans | ❌ |
| WaveFront self-speculation over Inkling's loops | ❌ |
| Goodput-adaptive speculation length per lane and batch | ❌ |
| Shared-prefix attention for many lanes, with a tensor-core cascade | ❌ |
| M5 tensor-unit kernels for prefill, verify spans and grouped MoE | ❌ |
| Cross-loop KV sharing or per-loop KV precision | ❌ |
| Adaptive loop count with continuous depth batching | ❌ |
| Batch-aware expert-union trimming | ❌ |
| 3-bit rotated KV after kv4 | ❌ |
| Reuse sparse top-k selection across loops and adjacent layers | ❌ |
| Tensor-core FlashAttention for long-context prefill | ❌ |
| True hybrid mixed steps: share GEMMs, keep decode attention | ❌ |
| Incremental DecAttnGroup caching and double-buffered step descriptors | ❌ |
| Lift MAX_SPANS from 128 to 256 | ❌ |
| Model-architecture watch: Mixture-of-Loops (MoLT) looped models | ❌ |
| Workload watch: equal-budget multi-agent teams (Recursive Collective Intelligence) served from many inky lanes | ❌ |
| Order-independent exact attention from integer matrix pieces (Ozaki-style splitting) | ❌ |
| Thinking-length steering by a residual edit (effort/overthinking direction), skeptical, Pro-gated | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:inkling-research:end -->

### Inkling: width, scheduling and lanes

<!-- nova-work:inkling-width:start -->

| feature | done |
|---|:---:|
| Chunked-prefill admission tuned while other lanes decode, with no new kernels first | ❌ |
| Shared prefix KV for lanes working the same card | ❌ |
| Memory per lane, measured at nova-sprint's real contexts and cut where lanes are memory-bound | ❌ |
| Deadline-aware scheduling by per-request slack and TTFT/response budgets (Emma, started) | ❌ |
| DSpark combined with sparse (`--sparse-topk`) and mixed steps, plus fake-exclusion audit (Emma / Johnny / Aurora, started) | ❌ |
| Warm-up rush: cold-start admission and staggered prefill smoothing so 24 cold cards do not all prefill at once (Emma, started) | ❌ |
| Wasted thinking: effort and thinking-budget sweep, and think-steering (`t-research-think-steer`) | ❌ |
| Reuse misses on last turns (`miss_diverged` / `hit_prefix_diverged`): `/v1/messages` echoed thinking ([#239](https://github.com/robotgamedevelopers/inky/pull/239) arm) | ❌ |
| `inky`-vs-forks head-to-head on same cards, same Mac, scored on correct cards/h | ❌ |
| `DFlash2` ~0.5B block-diffusion drafter (`incoai/Inkling-2-Mini-DFlash2`, Apache-2.0): design and speculative arm behind `DSpark` + sparse + mixed | ❌ |
| Any ErisInky import only through the lane-width filter, after the baseline exists | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:inkling-width:end -->

### Inkling: context

<!-- nova-work:inkling-context:start -->

| feature | done |
|---|:---:|
| Ultra-long 512K, 1M and 2M context scaling on block-pooled KV4 + Sparse Top-K: lift the 262,080 u32 contiguous cap and widen sketch scoring to 16,384–32,768 blocks (later) | ❌ |
| A larger context window per tier: the GGUF declares 1,048,576 tokens and inky serves 131,072; size KV for a few long pro cards (a mixed budget) and measure quality at depth | ❌ |
| Lane count chosen from summed context, not a fixed width (tier-aware serving) | ❌ |
| Rare threshold compaction (for example, once at 64K context), keeping append-only reuse | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:inkling-context:end -->

### Inkling: ideas from sprint-bench

<!-- nova-work:inkling-ideas:start -->

| feature | done |
|---|:---:|
| LoopCD sweep on pro cards: omega 0 / 0.3 / 1 / 2, tuned on the tuning half and confirmed on the held-out half | ❌ |
| Effort low / medium / high on pro cards | ❌ |
| Parallel attempts per card (n = 1 / 2 / 4) with distinct recorded seeds and forced divergence; pick by the card's own public checks only, never the referee | ❌ |
| Retry only cards that failed fast (not timeouts) with a new seed; measure the flip rate, which also measures how correlated attempts are | ❌ |
| Worker framing variants (expert frame, plan-test-verify loop, stop when the gates pass), as fixed text early in the prompt | ❌ |
| Decode KV-read bandwidth: about 1.9 ms per lane per step at about 210 GB/s effective against 565 peak; profile first (batch 1/4/8/16/24 histogram plus a phase profile) | ❌ |
| Loop count 4 against the trained 3 on pro cards (expected worse; a cheap check) | ❌ |
| Share the identical harness prefix (system prompt plus tool definitions, about 10K tokens) across cards, within the reuse isolation rules | ❌ |
| B=1 decode fast path, and a batched neural drafter (DSpark as tested lost: 2.9% acceptance) | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:inkling-ideas:end -->

### Inkling: LoRA, RFT and GRPO

<!-- nova-work:inkling-lora:start -->

| feature | done |
|---|:---:|
| Runtime LoRA in inky: the adapter applied beside each attention projection at full precision, switchable, never merged into the 8-bit weights | ❌ |
| Score harness-hub's RL-trained Inkling-2-Mini-pi-adapted LoRA on/off on sprint-bench, judged on correct cards/h | ❌ |
| Measure how much of a LoRA update survives a merge and requantise to Q8_0, against runtime application | ❌ |
| Rejection-sampling fine-tuning (RFT): a QLoRA trained on our exact quantised weights from passed, efficient sprint-bench trajectories, on the studio | ❌ |
| Expert iteration: repeat RFT rounds (serve the adapter, keep its new winners, retrain), stepping toward RL | ❌ |
| A separate reviewer LoRA beside the coder LoRA on one base, chosen per request (coder lanes and reader lanes), trained on reader findings that led to fixes plus clean passes | ❌ |
| Real RL (GRPO, verifiable rewards) on short verifiable tasks locally, or on rented GPUs only if Glenn asks | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:inkling-lora:end -->

### Inkling: later

<!-- nova-work:inkling-later:start -->

| feature | done |
|---|:---:|
| Time/stride axis — Wide speculative verification (lg_rows >= 512, shared per-lane key-tile staging across 1+k rows) and DSpark neural drafter forward pass (later) | ❌ |
| Time/stride axis — Tool-call grammar token fast-forwarding: advance deterministic forced JSON wrapper/schema token runs in one span instead of one step per token (later) | ❌ |
| Weight/bus axis — Full 256-thread ring weight staging in k_moe_dec_sg8 / k_gemm_dec_sg8 (~50% -> >85% M5 Max bus, 0-bit dbatch diff) and lifting MAX_SPANS to 256 concurrent KV4 lanes (later) | ❌ |
| Weight/tensor axis — M5 Max Int8 tensor-unit prefill GEMMs (W4A8, ~60 TOPS vs ~30 TFLOPS FP16), MMA fixed-split attention, and 3-bit WHT cold MoE expert quantization behind the quality gate (later) | ❌ |
| Duty-cycle/prefill axis — Dedicated ~256 MiB prefill split-partial scratch buffer and query-row K/V tile sharing in k_attn_fixed_b_blk (50–100x fewer barriered dispatches at 20K–256K+, bit-exact) (later) | ❌ |
| Duty-cycle axis — Zero-dark-GPU step overlap: parallel/GPU top-64 candidate reduction for default top-k/top-p sampling, chunked multi-layer command-buffer commits, and GPU token pre-encoding (later) | ❌ |
| Profile GPU waits between kernels in single-token decode on M5 Max (later) | ❌ |
| Turn-to-turn memory axis — Seal decode-written reply K/V blocks into the prefix cache, mid-span ShortConv state capture (k_state_keep), and cheaper interior start-point window eviction (later) | ❌ |
| Multi-Mac axis — Distributed MoE expert parallelism and sharded KV block pools across unified-memory Macs over Thunderbolt 5 RDMA (later) | ❌ |
| Model-scale axis — Parameterize inky for Inkling 2 Small (594B / 17B active, 384 experts) and Inkling (975B / 41B active) on 512 GB M5 Ultra Mac Studio (and dual-Studio TB5) (later) | ❌ |
| Research: serve Qwen4-35B-A3B (multi-model; rename to tachikoma) (later) | ❌ |
| Research: search over the lane's raw log against compaction (after the effort sweep) (later) | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:inkling-later:end -->

## The model-family seam

<!-- nova-work:seam:start -->

| feature | done |
|---|:---:|
| A model description read from the weights' metadata: layers, attention kind, MoE shape, loop structure, no Inkling constants | ❌ |
| Loop structure generic: which layers loop, how often, controller, coda; LoopCD and LoRA-per-visit written against it | ❌ |
| Attention kinds behind one interface: GQA with sliding windows and sinks, MLA, Gated DeltaNet and other linear attention, sparse attention | ❌ |
| MoE routing kinds: top-k, shared experts, expert precision per family | ❌ |
| Quant formats per tensor class, quality first: 8-bit attention and embedding, Q6_K head, FP4 and NV4 experts | ❌ |
| KV formats per attention kind, sized per lane, with recurrent state for linear attention | ❌ |
| Routed experts streamed from SSD into a resident expert cache, for models larger than memory (from seeker) | ❌ |
| Tokenizer, chat template and tool-call grammar per family | ❌ |
| Tuned to the M5 Max MacBook Pro as specifically as inky: lanes, KV pool, context per lane, prefill chunking, kernel choice; no portability layer | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:seam:end -->

## Model families

<!-- nova-work:families:start -->

| feature | Inkling 2 Mini | Qwen4-35B-A3B | Looped-Qwen4-35B-A3B | DeepSeek V4.1 Flash |
|---|:---:|:---:|:---:|:---:|
| Loads and matches the reference runtime's logits | ❌ | ❌ | ❌ | ❌ |
| Serves one lane at the expected decode rate | ❌ | ❌ | ❌ | ❌ |
| Serves wide: as many lanes as the machine profile allows | ❌ | ❌ | ❌ | ❌ |
| Scored: correct sprint cards per hour at T=1, against inky's Inkling | ❌ | ❌ | ❌ | ❌ |
| complete | 0% | 0% | 0% | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:families:end -->

**DeepSeek Flash via seeker.** Chad's [seeker](https://github.com/chadlyb/seeker) runs DeepSeek V4.1 Flash on a 128 GB M5 Max by keeping the dense weights resident and streaming the routed experts from the SSD (19.5 tok/s decode and 96 tok/s prefill in a real agent session, per its README at `ff42a9f`). It is Apache-2.0, so its code may come into tachikoma (AGPL-3.0) with its LICENSE and NOTICE kept and credit to Chad Barb and to Haorui Li's DeepInfer-Mac.

## Machines

<!-- nova-work:machines:start -->

| feature | MacBook Pro M5 Max, 128 GB | Mac Studio M5 Ultra, 512 GB |
|---|:---:|:---:|
| A measured machine profile: memory, bandwidth, GPU cores, tensor units | ❌ | ❌ |
| The best model for correct cards per hour on this machine, chosen by a scored run | ❌ | ❌ |
| complete | 0% | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:machines:end -->

## Later

<!-- nova-work:later:start -->

| feature | done |
|---|:---:|
| Survey the models that fit only in 512 GB at quality quants (later) | ❌ |
| inky folds into tachikoma as its Inkling family (later) | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:later:end -->
