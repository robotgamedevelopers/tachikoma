# tachikoma roadmap

tachikoma is at v0.1.0, in the research stage: there is no engine code yet. The Qwen4 feasibility study and the model survey are in `docs/research/`.

> "And beyond inkling models, we have tachikoma v0.1.0, we can start research on qwen and anything else we want to run there." Glenn Fiedler, 2026-12-04

## v0.1.0 research

<!-- nova-work:v010:start -->

| feature | done |
|---|:---:|
| Qwen4-35B-A3B feasibility study | ✅ |
| Model survey | ✅ |
| First experiment: stock llama.cpp serving Qwen4, scored on sprint cards against inky's 8.00 correct cards/h | ❌ |
| DeepSeek Flash on a 128 GB M5 via Chad's seeker | ❌ |
| complete | 50% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:v010:end -->

**DeepSeek Flash via seeker.** Chad's [seeker](https://github.com/chadlyb/seeker) runs DeepSeek V4.1 Flash on a 128 GB M5 Max by keeping the dense weights resident and streaming the routed experts from the SSD. It now has its own engine, dsnative (C, Objective-C and Metal), beside the Apache-2.0 DeepInfer-Mac reference runtime; its README at `ff42a9f` reports 19.5 tok/s decode and 96 tok/s prefill in a real agent session. It would give tachikoma a second model family beyond Inkling, and DeepSeek 4.2 Flash did well on our card trials (68 passed, 2 failed, 3 timed out). First: run seeker as-is on the M5 and measure it against inky in correct cards per hour (check free disk first: the build is about 400 GiB), then decide whether to port or wrap it. seeker is Apache-2.0 since `ff42a9f`, so its code may come into tachikoma (AGPL-3.0) with seeker's LICENSE and NOTICE kept and credit to Chad Barb and to Haorui Li's DeepInfer-Mac.

## Later

<!-- nova-work:later:start -->

| feature | done |
|---|:---:|
| Model-family engine seam (later) | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:later:end -->
