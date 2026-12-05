# tachikoma roadmap

tachikoma runs the best local models we can find, wide (many agent lanes at once, where the model allows it), on Apple machines with 128 GB of memory and up: the M5 Max MacBook Pro (128 GB) now, and an M5 Ultra Mac Studio (512 GB) next. Nothing below 128 GB is a target. The one measure is correct sprint cards per hour.

It is written in Rust and Metal, and it starts from inky's engine: inky has a lot of good work in it, and we start from it. The order is: inky as the foundation, then a model-family seam, then the other models ported in. MLX, llama.cpp and Chad's seeker are references and baselines to measure against, never the product. inky goes on serving Inkling meanwhile; in time it folds into tachikoma.

> "So the other models, you will start with say, inky in rust as a foundation, and then generalize to the other models and port in." Glenn Fiedler, 2026-12-05

## v0.1.0 research

<!-- nova-work:v010:start -->

| feature | done |
|---|:---:|
| Qwen4-35B-A3B feasibility study | ✅ |
| Model survey | ✅ |
| Looped-Qwen4-35B-A3B: loop structure, M5 memory and speed | ❌ |
| DeepSeek Flash on a 128 GB M5 via Chad's seeker | ❌ |
| Map of inky's Rust engine: what is generic, what is Inkling-only | ❌ |
| First measurement: Looped-Qwen4 against stock Qwen4 at T=1, correct sprint cards per hour on the M5 MacBook | ❌ |
| complete | 33% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:v010:end -->

## Foundation: inky's Rust engine

<!-- nova-work:foundation:start -->

| feature | done |
|---|:---:|
| tachikoma starts from inky-engine's Rust and Metal source, with inky's history and licence notices kept | ❌ |
| Per-PR CI: unit and smoke tests, about a minute; GPU, functional and TLA+ checks nightly | ❌ |
| Serves Inkling 2 Mini bit-identical to inky in exact mode | ❌ |
| inky's TLA+ models of the lane pool, KV pool and scheduler carried over, trace-checked in CI | ❌ |
| Inkling scored on sprint cards at inky's correct cards per hour, on the M5 MacBook | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:foundation:end -->

## Inkling in its released precision

inky's planned v4 moved here: Glenn decided inky stays on a stable 3.0.x and all further Inkling R&D happens in tachikoma.

<!-- nova-work:inkling-native:start -->

| feature | done |
|---|:---:|
| Native expert precision: serve the release's NVFP4 (layers 0-19) and MXFP8 (20-23) expert bytes unchanged, with four specialised decode kernels | ❌ |
| Tensor-core decode attention on by default (inky #268) | ❌ |
| A better KV cache: the 8-bit cache is the main drift past about 512 tokens | ❌ |
| Built as one target and judged by one scored run on correct cards per hour; a quick KL check per piece on the way in | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:inkling-native:end -->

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
| Serving settings derived from the measured machine: lanes, KV pool, context per lane, prefill chunking, kernel choice | ❌ |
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
