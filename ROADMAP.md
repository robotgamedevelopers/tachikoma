# tachikoma roadmap

tachikoma is at v0.1.0, in the research stage: there is no engine code yet. The model survey is in progress and is not yet in `docs/research/`.

> "And beyond inkling models, we have tachikoma v0.1.0, we can start research on qwen and anything else we want to run there." Glenn Fiedler, 2026-12-04

## v0.1.0 research

<!-- nova-work:v010:start -->

| feature | done |
|---|:---:|
| Qwen4-35B-A3B feasibility study | ✅ |
| Model survey | ❌ |
| First experiment: stock llama.cpp serving Qwen4, scored on sprint cards against inky's 8.00 correct cards/h | ❌ |
| DeepSeek Flash on a 128 GB M5 via Chad's seeker | ❌ |
| complete | 25% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:v010:end -->

**DeepSeek Flash via seeker.** Chad's [seeker](https://github.com/chadlyb/seeker) runs DeepSeek V4.1 Flash on a 128 GB M5 Max by keeping the dense weights resident and streaming the routed experts from the SSD (Python on MLX, built on the Apache-2.0 DeepInfer-Mac runtime; its README reports 8 to 11 tok/s decode). It would give tachikoma a second model family beyond Inkling, and DeepSeek 4.2 Flash did well on our card trials (68 passed, 2 failed, 3 timed out). First: run seeker as-is on the M5 and measure tok/s and correct cards per hour against inky, then decide whether to port or wrap it. seeker has no licence file yet: no seeker code comes into tachikoma until Chad grants an AGPL-compatible licence (MIT, BSD, Apache-2.0, GPL-3.0 or AGPL-3.0). Until then, research and measurement only.

## Later

<!-- nova-work:later:start -->

| feature | done |
|---|:---:|
| Model-family engine seam (later) | ❌ |
| complete | 0% |

[Source data](docs/roadmap.sexp)

<!-- nova-work:later:end -->
