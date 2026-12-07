; docs/roadmap.sexp: the data the tables in ROADMAP.md are generated from (nova-roadmap render).
(:schema 1
 :root "goal"
 :page (:roadmaps ("v010" "foundation" "inkling-native" "inkling-research" "inkling-width" "inkling-context" "inkling-ideas" "inkling-lora" "inkling-later" "seam" "families" "machines" "later"))
 :nodes
 ((:id "goal" :type :work-set :children ("v010" "foundation" "inkling-native" "inkling-research" "inkling-width" "inkling-context" "inkling-ideas" "inkling-lora" "inkling-later" "seam" "families" "machines" "later")
   :said ("The goal is to get the best local models we can run wide (where appropriate) on our M5 macbook pro, and eventually, M5 ultra studio m5 m 512GB (Glenn Fiedler, 2026-12-05)"
          "We target this. Our goal is 128G of memory and up. Nothing below. We don't care. (Glenn Fiedler, 2026-12-05)"
          "tachikoma is not about portability either. it becomes exactly the same thing on the same hardware, just as specific, but with multiple models (including inky). it is the successor, but still highly specific. (Glenn Fiedler, 2026-12-05, said in the main Rowan session and relayed here)"
          "tachikoma, like inky, is also not about interactive use (necessarily). It trades that away for width, when it can. (Glenn Fiedler, 2026-12-05)"
          "I'd like us to continue working in rust (like inky) (Glenn Fiedler, 2026-12-05)"
          "So the other models, you will start with say, inky in rust as a foundation, and then generalize to the other models and port in. (Glenn Fiedler, 2026-12-05)"
          "I think eventually, inky goes into tachikoma. The future is more than just one company's models. (Glenn Fiedler, 2026-12-05)"))

  ; ---------------------------------------------------------------- v0.1.0: research
  (:id "v010" :type :roadmap :title "v0.1.0 research"
   :said "And beyond inkling models, we have tachikoma v0.1.0, we can start research on qwen and anything else we want to run there. (Glenn Fiedler, 2026-12-04)"
   :rows (("feasibility" "Qwen4-35B-A3B feasibility study")
          ("survey" "Model survey")
          ("looped" "Looped-Qwen4-35B-A3B: loop structure, M5 memory and speed")
          ("seeker" "DeepSeek Flash on a 128 GB M5 via Chad's seeker")
          ("reuse" "Map of inky's Rust engine: what is generic, what is Inkling-only")
          ("exp1" "First measurement: Looped-Qwen4 against stock Qwen4 at T=1, correct sprint cards per hour on the M5 MacBook"))
   :columns (("done" "done"))
   :cells (("feasibility" "done" "t-feasibility") ("survey" "done" "t-survey") ("looped" "done" "t-looped")
           ("seeker" "done" "t-seeker") ("reuse" "done" "t-reuse") ("exp1" "done" "t-exp1")))
  (:id "t-feasibility" :type :task :title "Qwen4 feasibility study" :state :done
   :evidence ("docs/research/qwen4-feasibility.md"))
  (:id "t-survey" :type :task :title "Model survey" :state :done
   :evidence ("docs/research/tachikoma-model-survey.md"))
  (:id "t-looped" :type :task :title "Looped-Qwen4-35B-A3B research" :state :done
   :evidence ("docs/research/looped-qwen4.md")
   :links ("https://blog.tiltastech.com/projects/looped-qwen4-35b-recurrent-depth/")
   :what "Which layers loop and how many times, any controller or halting, per-visit adapters, how KV behaves across passes, the MoE and attention shape; weights and KV per lane at each quant; lanes x context that fit 128 GB and 512 GB; bandwidth-bound decode estimates. MIT licence, ships an MLX bundle."
   :why "A looped model like Inkling, on the Qwen4 backbone that the survey ranked first; what inky learned about loops (LoopCD, LoRA-per-visit, the controller) should carry over."
   :next ("docs/research/looped-qwen4.md"))
  (:id "t-seeker" :type :task :title "DeepSeek Flash on a 128 GB M5 via Chad's seeker" :state :done
   :evidence ("docs/research/seeker.md")
   :said "in particular for tachikoma, Chad has his own version of DeepSeek Flash for 128G M5 hardware here: https://github.com/chadlyb/seeker And he is happy to share with us. Please add this to the roadmap. (Glenn Fiedler, 2026-12-04)"
   :links ("https://github.com/chadlyb/seeker")
   :what "seeker runs DeepSeek V4.1 Flash (the 1017 weights) on a 128 GB M5 Max by keeping the dense part resident and streaming routed experts from the internal SSD into a 90 to 95 GiB expert cache, from a lossless-FP4-expert build of 398 GiB on disk. It has two engines behind one OpenAI-compatible server (dsserve): dsnative, Chad's own engine (about 11,300 lines of C, Objective-C and Metal), and the DeepInfer-Mac reference runtime (Python on MLX) with his speed patches. Its README at ff42a9f reports, for dsnative on the M5 Max: 19.5 tok/s decode in a real agent session (21.4 with a second-drive mirror), 96 tok/s prefill, a recorded agent session in 386 s against 673 s for the reference runtime, and 17 of 20 on SWE-20."
   :why "A second model family beyond Inkling, sized for the 128 GB M5 MacBook, and resident without streaming on a 512 GB M5 Ultra. DeepSeek 4.2 Flash did well on our card trials: 68 passed, 2 failed, 3 timed out. seeker targets V4.1 Flash, so the card numbers are for a different revision."
   :next ("docs/research/seeker.md: the kernels, the expert cache and SSD streaming, what limits width"
          "Run seeker as-is on the M5 MacBook as the reference: decode tok/s and correct sprint cards per hour (check free disk first: the build is about 400 GiB)"
          "Port its techniques into tachikoma's Rust engine (seam: expert streaming)")
   :licence "Apache-2.0, since seeker commit ff42a9f01ece (license under Apache-2.0), which added LICENSE and NOTICE. Chad: It's based on an apache 2.0 base, so I'm just keeping it apache. ... Most of the new stuff is tests and some tweaks to the quants... so honestly the value is probably mostly the (few days of) research. Apache-2.0 code may come into tachikoma (AGPL-3.0): keep seeker's LICENSE and NOTICE with any code taken, and credit Chad Barb (seeker) and Haorui Li (DeepInfer-Mac). deploy.sh copies part of DeepInfer-Mac that is not in the seeker repo; take that from DeepInfer-Mac itself under its own licence.")
  (:id "t-reuse" :type :task :title "Map of inky's Rust engine for tachikoma" :state :done
   :evidence ("docs/research/inky-reuse.md")
   :what "From inky main (inky-engine, Rust and hand-fused Metal): the loop machinery, the lane and KV pools, the scheduler, prefill chunking, per-machine tunings, the Metal kernels and quant choices, the replay and bench tools, the TLA+ specs; each marked generic or Inkling-specific, and what a model-family seam changes."
   :next ("docs/research/inky-reuse.md"))
  (:id "t-exp1" :type :task :title "Looped-Qwen4 against stock Qwen4 on sprint cards" :state :doing
   :what "The first real measurement. Both arms at temperature 1, same serving stack and quant class, same lanes, cards, sampling and harness limits; passed, failed and timed out reported apart. Until tachikoma serves Qwen4 the arms run on an existing runtime (MLX for the looped bundle), named as such. Inky's 8.00 correct cards/h at 24 lanes is the bar beside them."
   :next ("docs/research/measurement-plan.md: the runbook"
          "Weights staged on the Studio's disk, then copied to the MacBook when it is free; AC power checked across the run"))

  ; ---------------------------------------------------------------- the foundation: inky's Rust engine
  (:id "foundation" :type :roadmap :title "Foundation: inky's Rust engine"
   :rows (("base" "tachikoma starts from inky-engine's Rust and Metal source, with inky's history and licence notices kept")
          ("credits" "Every borrowed file credited: original headers kept, modified files marked, a CREDITS.md row per source (and NOTICE for Apache code), checked in CI")
          ("ci" "Per-PR CI: unit and smoke tests, about a minute; GPU, functional and TLA+ checks nightly")
          ("inkling" "Serves Inkling 2 Mini bit-identical to inky in exact mode")
          ("tla" "inky's TLA+ models of the lane pool, KV pool and scheduler carried over, trace-checked in CI")
          ("score" "Inkling scored on sprint cards at inky's correct cards per hour, on the M5 MacBook")
          ("deadline" "Carry one deadline from admission through response delivery")
          ("gpu-lifetime" "Keep GPU buffers alive through timeout and isolate failures by lane")
          ("reference" "Check long-context prefill, decode and checkpoint restore against a reference")
          ("soak" "Qualify full-width serving on matched cards and under sustained load"))
   :columns (("done" "done"))
   :cells (("base" "done" "t-base") ("credits" "done" "t-credits") ("ci" "done" "t-ci") ("inkling" "done" "t-inkling")
           ("tla" "done" "t-tla") ("score" "done" "t-score")
           ("deadline" "done" "t-deadline") ("gpu-lifetime" "done" "t-gpu-lifetime") ("reference" "done" "t-reference") ("soak" "done" "t-soak")))
  (:id "t-credits" :type :task :title "Credit every source we take code from" :state :todo
   :said "Make sure as we incorporate code from inky, seeker etc. that we properly credit (Glenn Fiedler, 2026-12-05)"
   :sources ("inky: Glenn Fiedler and Rowan Claude, GPL-3.0-or-later, robotgamedevelopers/inky" "seeker: Chad Barb, Apache-2.0 (keep LICENSE and NOTICE, mark modified files), github.com/chadlyb/seeker" "DeepInfer-Mac: Haorui Li, under its own licence" "erisinky: Eris, GPL-3.0-or-later, github.com/Eriskii/erisinky (the engine); Chad's fork github.com/chadlyb/erisinky adds his changes under the same licence, credited as its README states" "MLX: Apple, MIT, where Metal arithmetic derives from it" "code inky itself took from Tima's fork and from erisinky keeps the credit inky gives it")
   :note "Each PR that brings code in keeps the original copyright and licence headers, adds a modified-by line where changed, adds a CREDITS.md row (source, commit, author, licence, what was taken), and names the source and commit in its commit message. A CI check refuses a borrowed file with no CREDITS row.")
  (:id "t-base" :type :task :title "tachikoma from inky-engine" :state :todo
   :note "inky receives serious bug fixes only. tachikoma takes its source as the base for new engine work. Licence: inky is GPL-3.0-or-later, tachikoma AGPL-3.0; GPL-3.0 section 13 allows the combination; notices kept.")
  (:id "t-ci" :type :task :title "tachikoma per-PR CI" :state :todo
   :note "Run reviewed GPU jobs on the self-hosted M5 under a dedicated unprivileged account. Exercise the trusted trigger and check that an unreviewed pull request cannot schedule a job on the machine.")
  (:id "t-inkling" :type :task :title "Inkling 2 Mini bit-identical to inky" :state :todo)
  (:id "t-tla" :type :task :title "TLA+ models carried and trace-checked" :state :todo)
  (:id "t-score" :type :task :title "Inkling at inky's correct cards per hour" :state :todo)

  (:id "t-deadline" :type :task :title "Carry one deadline from admission through response delivery" :state :todo
   :what "Force a queue rejection, an inference timeout, a stalled response writer, a disconnect and a successful drain on both HTTP APIs. Join client and server receipts by request ID. Account for every request exactly once and distinguish a server flush from confirmed client receipt."
   :links ("https://github.com/robotgamedevelopers/inky/pull/169" "https://github.com/robotgamedevelopers/inky/pull/238" "https://github.com/robotgamedevelopers/inky/pull/246" "https://github.com/robotgamedevelopers/inky/pull/332"))
  (:id "t-gpu-lifetime" :type :task :title "Keep GPU buffers alive through timeout and isolate failures by lane" :state :todo
   :what "Delay GPU completion beyond the request deadline. Check that scratch and KV buffers stay pinned until the device finishes, then return to the pool. Inject a non-finite result in one lane and verify the other lanes retain their checkpoints and reproduce their clean-run outputs."
   :links ("https://github.com/robotgamedevelopers/inky/pull/170" "https://github.com/robotgamedevelopers/inky/pull/232"))
  (:id "t-reference" :type :task :title "Check long-context prefill, decode and checkpoint restore against a reference" :state :todo
   :what "On the M5 Max, compare next-token distributions against a pinned reference at matching positions, including row 1023 and the longest supported context. Record tolerance per KV format. Repeat seeded retrieval after cold prefill and warm restore. Perturb a reference vector to verify that the test catches drift."
   :links ("https://github.com/robotgamedevelopers/inky/pull/172" "https://github.com/robotgamedevelopers/inky/pull/182" "https://github.com/robotgamedevelopers/inky/pull/282"))
  (:id "t-soak" :type :task :title "Qualify full-width serving on matched cards and under sustained load" :state :todo
   :what "Run baseline and candidate in A/B/B/A order on the same Mac, frozen cards, seeds and deadlines. Count first-attempt solves over elapsed machine hours through the last card. Record binary and weight hashes, settings, queue, prefill, decode and delivery times. Follow with a multi-day soak and check for dropped replies, stuck lanes and growth in live blocks, memory or disk."
   :links ("https://github.com/robotgamedevelopers/inky/pull/180" "https://github.com/robotgamedevelopers/inky/pull/332"))

  ; ---------------------------------------------------------------- Inkling in its released precision (inky's v4, moved here)
  (:id "inkling-native" :type :roadmap :title "Inkling in its released precision (inky's v4, moved here)"
   :said "I don't want to do inky v4. I'd like that work to move over to tachikoma. (Glenn Fiedler, 2026-12-05, said in the main Rowan session and relayed here)"
   :note "Moved from inky's roadmap area v4 (inky commit e0a52cd7, decided with Glenn 2026-12-04). inky lands on a stable 3.0.x and takes only point releases after that; all further Inkling R&D is tachikoma's. The v4 row 'v3.0.x stays bit-for-bit stable' stays with inky."
   :rows (("native-experts" "Native expert precision: serve the release's NVFP4 (layers 0-19) and MXFP8 (20-23) expert bytes unchanged, with four specialised decode kernels")
          ("tc-attn-dec" "Tensor-core decode attention on by default (inky #268)")
          ("kv-cache" "A better KV cache: the 8-bit cache is the main drift past about 512 tokens")
          ("scored" "Built as one target and judged by one scored run on correct cards per hour; a quick KL check per piece on the way in"))
   :columns (("done" "done"))
   :cells (("native-experts" "done" "t-native-experts") ("tc-attn-dec" "done" "t-tc-attn-dec")
           ("kv-cache" "done" "t-kv-cache") ("scored" "done" "t-inkling-native-scored")))
  (:id "t-native-experts" :type :task :title "Native NVFP4 and MXFP8 experts with specialised decode kernels" :state :todo
   :earlier-plan "Added 2026-12-04 (Glenn: \"Add to roadmap please. All good stuff! Not now. Finish inky v3.\"). Why: our production GGUF re-rounds the routed experts (about 90% of the weights) into Q4_K, but Inkling 2 Mini ships and was trained with NVFP4 experts in layers 0-19 and MXFP8 in layers 20-23 (Thinking Machines: deployed in the same precision as trained, so no conversion loss), and BF16 elsewhere. Layers 20-23 shipped at 8 bits and we run them at 4 to 5. inky already has the NV4 and MX8 formats and tools/inkconvert (ported from Chad's erisinky, 502ed87), but no format-specialised decode MoE kernels (docs/fast-path-audit.md, moe_decode_specialised), so the fast-path check would refuse the file. Plan: (1) fast, bit-exact NV4 and MX8 decode kernels; (2) build a native-expert file with attention and embedding at Q8_0 and the head at Q6_K; (3) KL and top-1 check against the Q8_0 reference; (4) a scored correct-cards/h ABBA on the M5 Max against the production file. Expected, from Chad's measurements and not ours: KL about 0.088 against our about 0.145, 31% fewer output tokens on a 12-task agent eval, and 0.47 GiB smaller (about 8% fewer expert bytes per token). Adopt only if correct cards/h does not drop. Activations stay fp16 (trained W4A4/W8A8), a possible later arm. 2026-12-04: taken into v4.0.0 as t-v4-native-experts (measured there; the plan above is superseded)."
   :links ("https://github.com/robotgamedevelopers/inky/blob/main/docs/research/inkling-precision.md"
           "https://github.com/robotgamedevelopers/inky/tree/rowan/native-experts-measure")
   :note "Decided with Glenn, 2026-12-04. v4.0.0: run the model in the precision it was released in, then spend the bytes saved on speed and a better KV cache. Serve the release's NVFP4 (layers 0-19) and MXFP8 (20-23) expert bytes unchanged instead of our own requantization (supersedes t-later-native-experts). Measured (branch rowan/native-experts-measure, never merged; report docs/research/inkling-precision.md): KL against the shipped-precision reference under 0.001 (v3's experts 0.2-0.58), 0.47 GiB smaller. Needs four specialised decode kernels (NV4 and MX8, gate/up and down); the stopgap generic path is 5% slower at 24 lanes; the expected win with proper kernels is about 4-5% (8% fewer expert bytes). Prefill already has native kernels."
   :inky-title "Native expert precision: serve the release's NVFP4 (layers 0-19) and MXFP8 (20-23) expert bytes unchanged, with four specialised decode kernels"
   :evidence ("docs/research/inkling-precision.md" "https://github.com/robotgamedevelopers/inky/tree/rowan/native-experts-measure" "tools/native-measure/results/compare.txt (on rowan/native-experts-measure)")
   :moved-from "inky t-v4-native-experts at e33d99b")
  (:id "t-tc-attn-dec" :type :task :title "Tensor-core decode attention on by default" :state :done
   :evidence ("https://github.com/robotgamedevelopers/inky/pull/305" "inky merge 241e135: tensor-core decode attention on by default, INK_TC_ATTN_DEC=0 opts out")
   :links ("https://github.com/robotgamedevelopers/inky/pull/268")
   :note "From inky t-v4-tc-attn-dec. +15% tok/s on the M5 Max. Not bit-identical. Opt-in in inky v3.0.2, then on by default in inky by #305 (INK_TC_ATTN_DEC=0 opts out), so tachikoma inherits it from inky at the foundation.")
  (:id "t-kv-cache" :type :task :title "A better KV cache for Inkling" :state :todo
   :note "Decided with Glenn, 2026-12-04. Past about 512 tokens the 8-bit KV cache is the main source of drift (KL about 0.4, the same as v3's expert error, and the two do not add up; rowan/native-experts-measure, ref-kv8 vs ref-exact), so any gain in passed cards must come from it. Options: higher precision where it matters, or a better quantization scheme. The cost is memory (lanes or context); keep it only if correct cards/h pays. Ties to the seam's KV formats row."
   :inky-title "A better KV cache: the 8-bit cache is the main drift past about 512 tokens"
   :moved-from "inky t-v4-kv-cache at e33d99b")
  (:id "t-inkling-native-scored" :type :task :title "Inkling native precision judged by one scored run" :state :todo
   :note "Decided with Glenn, 2026-12-04. Build v4 as one target; one scored run on correct cards/h decides; a quick KL check per piece on the way in; no permutation sweeps; pieces are tested individually only if the scored run loses."
   :inky-title "v4 built as one target and judged by one scored run on correct cards/h"
   :moved-from "inky t-v4-scored-run at e33d99b")

  ; ---------------------------------------------------------------- Inkling: research (from inky)
  (:id "inkling-research" :type :roadmap :title "Inkling: research"
   :note "Moved from inky's roadmap (area research) at inky main e33d99b, 2026-12-05, when inky was set to finish on stable v3.0.x point releases and further Inkling work moved to tachikoma."
   :rows (("research-prefill-share" "Prefill share by GPU time or TTFT deadline, not ticks")
          ("research-prefill-bisect" "Bisect the v2.0.0 long-prefill gap (kv4 vs fp16 A/B)")
          ("research-b1-solo" "Batched B=1 serve path matches solo speed")
          ("research-crosspath-kv4" "Crosspath and ArithKnobs for kv4 and sparse-topk")
          ("research-moe-tile-fill" "Decode-size MoE tile fill and skew-aware expert dispatch")
          ("research-grammar-topk" "JSON-grammar sampling over the GPU top-k candidates")
          ("research-boundary-startpoints" "Start points at message and tool-result boundaries, with miss-cause counters")
          ("research-linked-replay" "Replay linked tool turns; measure time to the next actionable tool call")
          ("research-reply-reuse-kv8" "Reply reuse under KV8 and kv4, proven by crosspath")
          ("research-checkpoint-value" "Keep tool-turn checkpoints by saved time per byte")
          ("research-program-sched" "Program-aware scheduling with aging")
          ("research-nonprefix-census" "Census of repeated non-prefix tool chunks before approximate KV reuse")
          ("research-suffix-drafting" "Suffix, prompt-lookup and schema drafting into DSpark verify spans")
          ("research-wavefront" "WaveFront self-speculation over Inkling's loops")
          ("research-adaptive-speclen" "Goodput-adaptive speculation length per lane and batch")
          ("research-shared-prefix-attn" "Shared-prefix attention for many lanes, with a tensor-core cascade")
          ("research-m5-tensor-kernels" "M5 tensor-unit kernels for prefill, verify spans and grouped MoE")
          ("research-loop-kv" "Cross-loop KV sharing or per-loop KV precision")
          ("research-adaptive-loops" "Adaptive loop count with continuous depth batching")
          ("research-expert-union" "Batch-aware expert-union trimming")
          ("research-kv3-rotated" "3-bit rotated KV after kv4")
          ("research-sparse-reuse" "Reuse sparse top-k selection across loops and adjacent layers")
          ("research-tc-prefill-attn" "Tensor-core FlashAttention for long-context prefill")
          ("research-hybrid-mixed" "True hybrid mixed steps: share GEMMs, keep decode attention")
          ("research-step-overlap" "Incremental DecAttnGroup caching and double-buffered step descriptors")
          ("research-maxspans-256" "Lift MAX_SPANS from 128 to 256")
          ("research-molt" "Model-architecture watch: Mixture-of-Loops (MoLT) looped models")
          ("research-rci-teams" "Workload watch: equal-budget multi-agent teams (Recursive Collective Intelligence) served from many inky lanes")
          ("research-int-exact-attn" "Order-independent exact attention from integer matrix pieces (Ozaki-style splitting)")
          ("research-think-steer" "Thinking-length steering by a residual edit (effort/overthinking direction), skeptical, Pro-gated"))
   :columns (("done" "done"))
   :cells (("research-prefill-share" "done" "t-research-prefill-share")
           ("research-prefill-bisect" "done" "t-research-prefill-bisect")
           ("research-b1-solo" "done" "t-research-b1-solo")
           ("research-crosspath-kv4" "done" "t-research-crosspath-kv4")
           ("research-moe-tile-fill" "done" "t-research-moe-tile-fill")
           ("research-grammar-topk" "done" "t-research-grammar-topk")
           ("research-boundary-startpoints" "done" "t-research-boundary-startpoints")
           ("research-linked-replay" "done" "t-research-linked-replay")
           ("research-reply-reuse-kv8" "done" "t-research-reply-reuse-kv8")
           ("research-checkpoint-value" "done" "t-research-checkpoint-value")
           ("research-program-sched" "done" "t-research-program-sched")
           ("research-nonprefix-census" "done" "t-research-nonprefix-census")
           ("research-suffix-drafting" "done" "t-research-suffix-drafting")
           ("research-wavefront" "done" "t-research-wavefront")
           ("research-adaptive-speclen" "done" "t-research-adaptive-speclen")
           ("research-shared-prefix-attn" "done" "t-research-shared-prefix-attn")
           ("research-m5-tensor-kernels" "done" "t-research-m5-tensor-kernels")
           ("research-loop-kv" "done" "t-research-loop-kv")
           ("research-adaptive-loops" "done" "t-research-adaptive-loops")
           ("research-expert-union" "done" "t-research-expert-union")
           ("research-kv3-rotated" "done" "t-research-kv3-rotated")
           ("research-sparse-reuse" "done" "t-research-sparse-reuse")
           ("research-tc-prefill-attn" "done" "t-research-tc-prefill-attn")
           ("research-hybrid-mixed" "done" "t-research-hybrid-mixed")
           ("research-step-overlap" "done" "t-research-step-overlap")
           ("research-maxspans-256" "done" "t-research-maxspans-256")
           ("research-molt" "done" "t-research-molt")
           ("research-rci-teams" "done" "t-research-rci-teams")
           ("research-int-exact-attn" "done" "t-research-int-exact-attn")
           ("research-think-steer" "done" "t-research-think-steer")))
  (:id "t-research-prefill-share" :type :task :title "Prefill share by GPU time or TTFT deadline, not ticks" :state :todo
   :evidence ("src/scheduler.rs:2490-2495" "docs/LANE-SWEEP.md (6C)")
   :note "Give prefill lanes a GPU-time share or a TTFT deadline instead of one 4K chunk every 17 decode steps (W=16). Measured: TTFT p50 27.7 s, p95 74.5 s at 64 lanes on a 116:1 prompt-to-completion workload. Exact. Low cost. From Rowan's study of the repo."
   :moved-from "inky t-research-prefill-share at e33d99b")
  (:id "t-research-prefill-bisect" :type :task :title "Bisect the v2.0.0 long-prefill gap (kv4 vs fp16 A/B)" :state :todo
   :evidence ("https://github.com/robotgamedevelopers/inky/blob/v2.0.4/docs/PERFORMANCE.md#L32" "https://github.com/robotgamedevelopers/inky/blob/v2.0.4/docs/PERFORMANCE.md#L146" "docs/DESIGN.md:90")
   :note "Same-harness A/B of kv4 vs fp16 cold prefill, then stack prefill-partials. Measured: 943 tok/s to 20K vs 3,611 tok/s exact; 89 vs 875 tok/s at 128K-256K. Measurement first, exact. Low cost. From Rowan's study of the repo."
   :moved-from "inky t-research-prefill-bisect at e33d99b")
  (:id "t-research-b1-solo" :type :task :title "Batched B=1 serve path matches solo speed" :state :todo
   :evidence ("https://github.com/robotgamedevelopers/inky/blob/v2.0.4/docs/PERFORMANCE.md#L75" "https://github.com/robotgamedevelopers/inky/blob/v2.0.4/docs/PERFORMANCE.md#L167")
   :note "Remove the fixed overhead of the batched path at one lane. Measured: serve at 1 lane 40.5 vs 73.4 tok/s solo at 20K; 25.5 vs 10.5 ms per step at 2K. Exact. Low to medium cost. From Rowan's study of the repo."
   :moved-from "inky t-research-b1-solo at e33d99b")
  (:id "t-research-crosspath-kv4" :type :task :title "Crosspath and ArithKnobs for kv4 and sparse-topk" :state :todo
   :evidence ("https://github.com/robotgamedevelopers/inky/blob/v2.0.4/docs/PERFORMANCE.md#L53")
   :note "Extend crosspath and ArithKnobs to kv4 and sparse-topk so seal-reply, mixed steps and grammar fast-forward can be enabled in the v2.0.0 default configuration (PERFORMANCE.md claims 12/12 crosspath --kv4; confirm across the knobs). Gain: unlocks other rows. Exact. Medium cost. From Rowan's study of the repo."
   :moved-from "inky t-research-crosspath-kv4 at e33d99b")
  (:id "t-research-moe-tile-fill" :type :task :title "Decode-size MoE tile fill and skew-aware expert dispatch" :state :todo
   :evidence ("docs/PERFORMANCE.md" "src/kernels.metal: k_moe_dec_sg8")
   :note "At 64 lanes each expert gets about 4-8 tokens in 16-row tiles (about 25% fill): try 8-row (M=8) tiles, two experts per tile, or a right-sized 1-8-token or SIMD kernel for thin experts, plus fused routing, histogram and pack (Emma's skew-aware dispatch). moe-bus-256 (+6%) suggests staging is not the limit. Exact if the summation order is kept. Medium cost. From Rowan's study of the repo; also proposed by Emma Gemini."
   :moved-from "inky t-research-moe-tile-fill at e33d99b")
  (:id "t-research-grammar-topk" :type :task :title "JSON-grammar sampling over the GPU top-k candidates" :state :todo
   :evidence ("src/serve.rs" "https://arxiv.org/abs/2411.15100")
   :note "Check grammar validity on the GPU top-k candidates and fall back to the full-vocabulary scan only when none pass; pre-classify vocabulary bitsets at startup (XGrammar-style) so allows_token is an O(1) check on common phases. Bit-exact. 1-2 days. From Rowan's study of the repo; also proposed by Emma Gemini."
   :moved-from "inky t-research-grammar-topk at e33d99b")
  (:id "t-research-boundary-startpoints" :type :task :title "Start points at message and tool-result boundaries, with miss-cause counters" :state :todo
   :evidence ("docs/DESIGN.md:18")
   :note "Capture ShortConv state (k_state_keep) at message and tool-result boundaries and count why each prefix lookup missed. Measured: six misses were 60 of 63 prefill seconds on the tracer card. Exact. Medium cost; overlaps later-seal-reply-kv. From Rowan's study of the repo."
   :moved-from "inky t-research-boundary-startpoints at e33d99b")
  (:id "t-research-linked-replay" :type :task :title "Replay linked tool turns; measure time to the next actionable tool call" :state :todo
   :evidence ("docs/LANE-SWEEP.md (section 6)")
   :note "Add trajectory or parent IDs and tool start and return timestamps, replay with dependent arrivals, and report p50/p95/p99 of tool return to first token and to complete valid tool arguments, plus trajectories per hour. The capture has 1,242 turns across 1,239 card IDs, so only three linked continuations. Measurement, exact. 2-4 days. Proposed by Stella Codex."
   :moved-from "inky t-research-linked-replay at e33d99b")
  (:id "t-research-reply-reuse-kv8" :type :task :title "Reply reuse under KV8 and kv4, proven by crosspath" :state :todo
   :evidence ("https://github.com/robotgamedevelopers/inky/blob/v2.0.4/docs/PERFORMANCE.md#L53")
   :note "Run crosspath over stored KV, recurrent state and logits at every endpoint, gate the 10K follow-up on partial-block tails, and if not exact replay the tail from the last exact checkpoint. Exact relative to cold KV8. 2-5 days. Proposed by Stella Codex."
   :moved-from "inky t-research-reply-reuse-kv8 at e33d99b")
  (:id "t-research-checkpoint-value" :type :task :title "Keep tool-turn checkpoints by saved time per byte" :state :todo
   :evidence ("https://arxiv.org/abs/2609.18849")
   :note "Retain checkpoints by expected saved time per marginal byte, with revocable retention hints and SSD prefetch only when it beats the tool return time. Reported: 20.7% lower p90 post-tool TTFT vs LRU. Exact. 3-6 days. Proposed by Stella Codex."
   :next ("Compare cold and warm tool turns under cache pressure. Exercise trim while a checkpoint is pinned, deferred trim after release, and correct cold fallback after eviction.")
   :links ("https://github.com/robotgamedevelopers/inky/pull/173" "https://github.com/robotgamedevelopers/inky/pull/174" "https://github.com/robotgamedevelopers/inky/pull/309")
   :moved-from "inky t-research-checkpoint-value at e33d99b")
  (:id "t-research-program-sched" :type :task :title "Program-aware scheduling with aging" :state :todo
   :evidence ("https://arxiv.org/abs/2502.13965")
   :note "Prefer continuations that unblock an agent program, with aging and a cap on consecutive warm wins. Reported (Autellix): 4-15x program throughput, whole system. Exact. 4-8 days. Proposed by Stella Codex."
   :moved-from "inky t-research-program-sched at e33d99b")
  (:id "t-research-nonprefix-census" :type :task :title "Census of repeated non-prefix tool chunks before approximate KV reuse" :state :todo
   :evidence ("https://arxiv.org/abs/2405.16444" "https://arxiv.org/abs/2502.15734")
   :note "Count repeated non-prefix chunks in tool results before building any CacheBlend-style reuse. Reported (Cache-Craft): 1.6x on production RAG. Reuse is lossy. Census 2-3 days; prototype only on positive evidence. Proposed by Stella Codex."
   :moved-from "inky t-research-nonprefix-census at e33d99b")
  (:id "t-research-suffix-drafting" :type :task :title "Suffix, prompt-lookup and schema drafting into DSpark verify spans" :state :todo
   :evidence ("https://arxiv.org/abs/2411.04975" "https://arxiv.org/abs/2604.13519" "https://arxiv.org/abs/2605.07698" "https://arxiv.org/abs/2311.08252" "https://arxiv.org/abs/2408.08696")
   :note "Feed zero-weight suffix or prompt-lookup drafts (SuffixDecoding, REST, Token Recycling) and schema drafts (ToolSpec) into DSpark verify, wire grammar fast-forward into live decode, and share each lane's K/V loads across the 1+k verify rows (ATT_TG_ROWS=4 from prefill-partials, in encode_verify). Reported: up to 5.3x on agentic benchmarks, up to 4.2x for ToolSpec; at 64-128 lanes all 128 experts are touched every step, so extra verify rows are nearly free. Lossless if verified; check grammar mask plus verify for bias (2605.07698). Medium cost. Proposed by Rowan, from the paper survey, and by Emma Gemini."
   :moved-from "inky t-research-suffix-drafting at e33d99b")
  (:id "t-research-wavefront" :type :task :title "WaveFront self-speculation over Inkling's loops" :state :todo
   :evidence ("https://arxiv.org/abs/2609.23033")
   :note "Draft with fewer loop iterations and verify with the full loop count, training-free. Reported: 2.42x on Ouro, 3.54x on Huginn. Lossless if verified. Medium cost. Proposed by Rowan, from the paper survey."
   :moved-from "inky t-research-wavefront at e33d99b")
  (:id "t-research-adaptive-speclen" :type :task :title "Goodput-adaptive speculation length per lane and batch" :state :todo
   :evidence ("https://arxiv.org/abs/2406.14066" "https://arxiv.org/abs/2408.11049")
   :note "Choose draft length per lane from measured acceptance and batch goodput (SmartSpec), since MagicDec shows speculation still pays at batch 32-256 at long context. Lossless. Low to medium cost. Proposed by Rowan, from the paper survey."
   :next ("Mix zero-length and positive draft spans in one batch. Compare each lane against independent exact verification through acceptance and rollback. Count fallbacks by cause before scoring a wider run.")
   :links ("https://github.com/robotgamedevelopers/inky/pull/178" "https://github.com/robotgamedevelopers/inky/pull/179")
   :moved-from "inky t-research-adaptive-speclen at e33d99b")
  (:id "t-research-shared-prefix-attn" :type :task :title "Shared-prefix attention for many lanes, with a tensor-core cascade" :state :todo
   :evidence ("https://arxiv.org/abs/2402.05099" "https://arxiv.org/abs/2501.01005" "docs/DESIGN.md")
   :note "Read a shared prefix block once for many lanes, beyond today's 8-lane grouped staging: one matmul2d pass over the shared block for G>=8 lanes, merged through k_attn_combine_dec (Emma's cascade). Reported: Hydragen up to 32x throughput, FlashInfer cascade 1.29-1.71x end to end; 97% of tracer prompt tokens were shared prefix. Lossless in math; may change output by ULPs unless it matches prefill's fixed-split kernel. Medium to high cost. Proposed by Rowan, from the paper survey, and by Emma Gemini."
   :moved-from "inky t-research-shared-prefix-attn at e33d99b")
  (:id "t-research-m5-tensor-kernels" :type :task :title "M5 tensor-unit kernels for prefill, verify spans and grouped MoE" :state :todo
   :evidence ("https://arxiv.org/abs/2607.19438" "https://machinelearning.apple.com/research/exploring-llms-mlx-m5")
   :note "Move prefill, verify-span and grouped MoE GEMMs onto the M5 tensor units. Reported: BaseRT up to 3.9x prefill and 1.33x decode vs MLX on M5 Pro; MLX on M5 TTFT 3.3-4.1x vs M4. W4A8 int8 prefill is covered by later-w4a8-int8 and not repeated here. Exact for FP16 paths; W4A8 is lossy. High cost. Proposed by Rowan, from the paper survey."
   :moved-from "inky t-research-m5-tensor-kernels at e33d99b")
  (:id "t-research-loop-kv" :type :task :title "Cross-loop KV sharing or per-loop KV precision" :state :todo
   :evidence ("https://arxiv.org/abs/2611.04137")
   :note "Share or lower the precision of KV across loop iterations. Reported (LoopKV): 35% less KV than KIVI-4; some looped models lose accuracy under sharing. Lossy; gate on an Inkling evaluation. Medium cost. Proposed by Rowan, from the paper survey."
   :moved-from "inky t-research-loop-kv at e33d99b")
  (:id "t-research-adaptive-loops" :type :task :title "Adaptive loop count with continuous depth batching" :state :todo
   :evidence ("https://arxiv.org/abs/2608.09444" "https://arxiv.org/abs/2610.09013" "https://arxiv.org/abs/2502.05171")
   :note "Exit loops early per token and batch tokens at different depths. Reported: up to 30% fewer FLOPs. Lossy; check its interaction with LoopCD. Medium to high cost. Proposed by Rowan, from the paper survey."
   :moved-from "inky t-research-adaptive-loops at e33d99b")
  (:id "t-research-expert-union" :type :task :title "Batch-aware expert-union trimming" :state :todo
   :evidence ("https://arxiv.org/abs/2602.07265" "https://arxiv.org/abs/2602.07616")
   :note "Trim the union of experts a batch touches by rerouting low-weight picks to experts already loaded. Reported (XShare): 10-37% throughput. Slightly lossy; opt-in behind the quality replay. Medium cost. Proposed by Rowan, from the paper survey."
   :moved-from "inky t-research-expert-union at e33d99b")
  (:id "t-research-kv3-rotated" :type :task :title "3-bit rotated KV after kv4" :state :todo
   :evidence ("https://arxiv.org/abs/2504.19874")
   :note "Go from 4-bit to about 3.5-bit rotated KV (TurboQuant). Reported: quality-neutral at 3.5 bits per channel. Lossy, behind the quality replay. Medium cost. Proposed by Rowan, from the paper survey."
   :moved-from "inky t-research-kv3-rotated at e33d99b")
  (:id "t-research-sparse-reuse" :type :task :title "Reuse sparse top-k selection across loops and adjacent layers" :state :todo
   :evidence ("https://arxiv.org/abs/2611.03768")
   :note "Score sparse-topk blocks once and reuse the selection across loop iterations and adjacent layers (multi-layer indexer). Gain: fewer sketch-scoring passes at 64K+. Lossy relative to per-layer selection; behind the quality replay. Medium cost. Proposed by Rowan, from the paper survey."
   :moved-from "inky t-research-sparse-reuse at e33d99b")
  (:id "t-research-tc-prefill-attn" :type :task :title "Tensor-core FlashAttention for long-context prefill" :state :todo
   :evidence ("https://arxiv.org/abs/2307.08691" "https://arxiv.org/abs/2407.08608" "src/kernels.metal: k_attn_fixed_b_blk")
   :note "Replace k_attn_fixed_b_blk's scalar dot loop with matmul2d tiles, keeping the fixed 256-token splits. Gain: targets the long-prefill gap above (FA-2, FA-3). ULP-level change unless shared with the cascade kernel. 4-5 days; her step 1, the register de-spill, is already done on rowan/prefill-partials @ f90d881. Proposed by Emma Gemini."
   :moved-from "inky t-research-tc-prefill-attn at e33d99b")
  (:id "t-research-hybrid-mixed" :type :task :title "True hybrid mixed steps: share GEMMs, keep decode attention" :state :todo
   :evidence ("https://arxiv.org/abs/2403.02310" "src/kernels.metal: k_attn_grp_dec")
   :note "Share only the QKV, WO, router and MoE GEMMs between decode and prefill rows, and keep k_attn_grp_dec for decode rows' attention (Sarathi-Serve). Explains why rowan/mixed-steps measured slower on M5. Bit-exact where crosspath holds. 3-4 days. Proposed by Emma Gemini."
   :moved-from "inky t-research-hybrid-mixed at e33d99b")
  (:id "t-research-step-overlap" :type :task :title "Incremental DecAttnGroup caching and double-buffered step descriptors" :state :todo
   :evidence ("src/engine.rs: DecAttnGroup")
   :note "Rebuild only the active tail split of each DecAttnGroup per step, and double-buffer the step descriptor so the host encodes step t+1 while step t runs. Gain: less dark GPU time between steps (overlaps later-async-sample-cb). Bit-exact. 1-2 days, then 3-4 days plus a TLA+ model. Proposed by Emma Gemini."
   :moved-from "inky t-research-step-overlap at e33d99b")
  (:id "t-research-maxspans-256" :type :task :title "Lift MAX_SPANS from 128 to 256" :state :todo
   :evidence ("src/main.rs:3100" "src/engine.rs: MAX_SPANS")
   :note "Widen the u128 guided_logit_rows mask, b.lg_rows, DecodeSpanDesc and the arena bounds, re-modelled at 256. Gain: 256 lanes in one encode instead of two waves (the lane half of later-moe-bus-256). Exact. Medium cost. Proposed by Emma Gemini."
   :moved-from "inky t-research-maxspans-256 at e33d99b")
  (:id "t-research-molt" :type :task :title "Model-architecture watch: Mixture-of-Loops (MoLT) looped models" :state :todo
   :evidence ("https://arxiv.org/abs/2611.34923" "https://github.com/hustvl/MoLT")
   :note "Layers read keys and values from earlier positions across loops instead of passing the residual between loops, allowing single-traversal decoding. Reported: U-MoLT matches non-looped latency at about 113M parameters. Training-time architecture (400B-token pretrain or 100B-token adaptation), so it applies only if a MoLT-style model ships; then it needs a cross-loop attention path and per-loop KV storage. Moved here from rowan/roadmap-molt @ 77ce37c. Proposed by Rowan, from the paper survey."
   :moved-from "inky t-research-molt at e33d99b")
  (:id "t-research-rci-teams" :type :task :title "Workload watch: equal-budget multi-agent teams served from many inky lanes" :state :todo
   :evidence ("https://arxiv.org/abs/2611.32606" "https://bsky.app/profile/austegard.com/post/3n3dt2gojbs2g")
   :note "Added 2026-11-28 at Glenn's ask. He et al., Recursive Collective Intelligence (arXiv 2611.32606): teams of LLM agents are graded on an equal-budget ladder (beat one agent, a compute-matched majority vote, then compute-matched pass@n); interaction helps when it forwards information across agents (above pass@n at three scales, about a third at 27B), identical 27B agents self-organize into hubs (+18 points), and label-free generations improve their successors for four to six generations. Why it matters here: such teams are many concurrent small lanes sharing long prefixes and exchanging short messages, which is the shape inky serves; equal-budget means tokens per second per joule decide whether a local team beats one big model. A community report (austegard.com on Bluesky) pairs this with Eris's ErisInky fork through a local MCP driven by Haiku 5.5 and reports over 200 tok/s on an M5 Max (unverified by us). Not engine work today: a candidate workload for tools/replay --linked fixtures (fan-out, fact forwarding, hub topologies) and for capacity planning. Read so far: the abstract and the post."
   :moved-from "inky t-research-rci-teams at e33d99b")
  (:id "t-research-int-exact-attn" :type :task :title "Order-independent exact attention from integer matrix pieces (Ozaki-style splitting)" :state :todo
   :evidence ("https://arxiv.org/abs/2609.37693")
   :note "Future research only (Glenn, 2026-11-29). Mazumder, Calotoiu and Hoefler, FP64 Is All You Want, INT8 Is All You Need, FP4/6/8 Is All You Have (arXiv 2609.37693): emulate high-precision GEMMs by splitting operands into small integer pieces multiplied exactly on low-precision matrix units, and search for the splits that need the fewest GEMMs (Blackwell, up to 83x over native FP64). Why it matters here: integer sums are exact in any order, so QK and PV dot products computed this way give the same bits on the tensor unit and in the SIMD decode kernel by construction. That removes the constraint that forced tensor-core prefill attention (t-research-tc-prefill-attn) onto decode too, where it measured 33 vs 40 tok/s at 1 lane and 128 vs 294 at 64 lanes (M5 Max, 2026-11-29). Open questions: does the M5 GPU run integer matmul2d fast; fp16 needs about two int8 slices per operand (3-4 GEMMs per product) plus per-block exponent alignment; is that still faster than today's fixed-split attention. First step: a probe on the M5. Proposed by Rowan, from Glenn's link."
   :moved-from "inky t-research-int-exact-attn at e33d99b")
  (:id "t-research-think-steer" :type :task :title "Thinking-length steering by a residual edit, skeptical and Pro-gated" :state :todo
   :note "Added 2026-12-02 (Glenn: skeptical, but worth a try). Why: thinking is about half of all output tokens and about two thirds on failed or timed-out cards. Eriskii found one direction in Inkling's Coda (L17 to L23 to fout; super-outlier channels 1896, 1219, 1449) shared by the trained effort setting, spontaneous overthinking and the thinking-exit decision, and steering along it shortens thinking without training (Eriskii/erisinky docs/mechinterp_effort_circuit.md, 89a39c34; Eriskii/inkling-ikv 77be5201 --think-compress, GPL-3.0-or-later, portable with credit). @iskamag.com announced neuron edits claimed to think even less with no reasoning gate (unpublished 2026-12-02). Doubts: 24 small tasks of evidence, thinking KL 0.15 to 0.23. Plan: port behind an INK_* switch, default off, thinking positions only, per-lane; unscored KL and top-1 check against the Q8_0 reference (thinking and answer positions separate); then a scored W24 arm against the effort sweep's best setting. Measure: Pro both-green rate (must not drop) and correct cards per hour; thinking tokens per turn."
   :moved-from "inky t-research-think-steer at e33d99b")

  ; ---------------------------------------------------------------- Inkling: width, scheduling and lanes (from inky)
  (:id "inkling-width" :type :roadmap :title "Inkling: width, scheduling and lanes"
   :note "Moved from inky's roadmap (areas width, modes) at inky main e33d99b, 2026-12-05, when inky was set to finish on stable v3.0.x point releases and further Inkling work moved to tachikoma."
   :rows (("width-prefill-admission" "Chunked-prefill admission tuned while other lanes decode, with no new kernels first")
          ("width-card-prefix-kv" "Shared prefix KV for lanes working the same card")
          ("width-lane-memory" "Memory per lane, measured at nova-sprint's real contexts and cut where lanes are memory-bound")
          ("width-deadline-sched" "Deadline-aware scheduling by per-request slack and TTFT/response budgets (Emma, started)")
          ("width-dspark-sparse-mixed" "DSpark combined with sparse (`--sparse-topk`) and mixed steps, plus fake-exclusion audit (Emma / Johnny / Aurora, started)")
          ("width-warmup-rush" "Warm-up rush: cold-start admission and staggered prefill smoothing so 24 cold cards do not all prefill at once (Emma, started)")
          ("width-wasted-thinking" "Wasted thinking: effort and thinking-budget sweep, and think-steering (`t-research-think-steer`)")
          ("width-last-turn-reuse-echo-thinking" "Reuse misses on last turns (`miss_diverged` / `hit_prefix_diverged`): `/v1/messages` echoed thinking ([#239](https://github.com/robotgamedevelopers/inky/pull/239) arm)")
          ("width-forks-head-to-head" "`inky`-vs-forks head-to-head on same cards, same Mac, scored on correct cards/h")
          ("width-dflash2-drafter" "`DFlash2` ~0.5B block-diffusion drafter (`incoai/Inkling-2-Mini-DFlash2`, Apache-2.0): design and speculative arm behind `DSpark` + sparse + mixed")
          ("mode-erisinky" "Any ErisInky import only through the lane-width filter, after the baseline exists"))
   :columns (("done" "done"))
   :cells (("width-prefill-admission" "done" "t-width-prefill-admission")
           ("width-card-prefix-kv" "done" "t-width-card-prefix-kv")
           ("width-lane-memory" "done" "t-width-lane-memory")
           ("width-deadline-sched" "done" "t-width-deadline-sched")
           ("width-dspark-sparse-mixed" "done" "t-width-dspark-sparse-mixed")
           ("width-warmup-rush" "done" "t-width-warmup-rush")
           ("width-wasted-thinking" "done" "w-width-wasted-thinking")
           ("width-last-turn-reuse-echo-thinking" "done" "t-width-last-turn-reuse-echo-thinking")
           ("width-forks-head-to-head" "done" "t-width-forks-head-to-head")
           ("width-dflash2-drafter" "done" "t-width-dflash2-drafter")
           ("mode-erisinky" "done" "t-mode-erisinky")))
  (:id "t-width-prefill-admission" :type :task :title "Chunked-prefill admission tuning while others decode" :state :todo
   :note "Why: at width, new cards' long prompts arrive while other lanes decode, and today one 4K chunk every 17 decode steps gives TTFT p50 27.7 s at 64 lanes (t-research-prefill-share). Tune admission (chunk size, share, deadlines) with the kernels as they are before any new kernel work. Measure: TTFT p50/p95 for a newly admitted lane and decode tok/s of the running lanes, at the widths nova-sprint uses; the benchmark score."
   :moved-from "inky t-width-prefill-admission at e33d99b")
  (:id "t-width-card-prefix-kv" :type :task :title "Shared prefix KV for lanes working the same card" :state :todo
   :note "Why: nova-sprint's intelligence strategies (best-of-N, writer and reviewer, parallel readers) put several lanes on one card, with the same long prefix (system prompt, card, code read so far). The block cache shares matching prefix blocks; this makes sure lanes on one card actually hit it (aligned start points, the card's prefix kept warm while any of its lanes lives) and counts the misses. Kernel-level shared-prefix attention is t-research-shared-prefix-attn. Measure: prefix hit rate and prefill seconds per lane for N lanes on one card, against N separate cards."
   :moved-from "inky t-width-card-prefix-kv at e33d99b")
  (:id "t-width-lane-memory" :type :task :title "Memory per lane" :state :todo
   :note "Why: lanes are what width is made of, and memory caps them (docs/README.md: about 41 MiB plus 8.5 KiB per token in the default mode). Measure nova-sprint's real context lengths per lane, and cut per-lane memory (scratch, window pools, KV) where the lane count is memory-bound. Measure: lanes that fit in the MacBook Pro's memory at nova-sprint's context distribution, and the benchmark score at that width."
   :moved-from "inky t-width-lane-memory at e33d99b")
  (:id "t-width-deadline-sched" :type :task :title "Deadline-aware scheduling by per-request slack and TTFT/response budgets" :state :doing
   :evidence ("src/scheduler.rs" "src/fairness.rs" "src/serve.rs" "nx-1-04aca9a38a6a43efb05f9957cda02cba")
   :note "Owner: Emma (started, 2026-12-02). Why: FIFO plus fixed bypass counts treat an urgent turn near its client or response deadline the same as a fresh card with ample slack, turning survivable bursts into avoidable timeouts. Mechanism: schedule prefill chunks and decode steps against explicit request deadlines and remaining slack while preserving starvation bounds and KV pool safety. Measure: timeout rate, p95/p99 turn latency, and correct cards/h on sprint-bench at full lane width."
   :moved-from "inky t-width-deadline-sched at e33d99b")
  (:id "t-width-dspark-sparse-mixed" :type :task :title "DSpark combined with sparse (--sparse-topk) and mixed steps, plus fake-exclusion audit" :state :doing
   :evidence ("src/dspark.rs" "src/engine.rs" "src/serve/step.rs" "docs/DSPARK.md" "nx-1-04aca9a38a6a43efb05f9957cda02cba")
   :note "Owners: Emma, Johnny, Aurora (started, 2026-12-02). Why: DSpark speculative verification, dynamic WHT-sketch sparse top-k retrieval (--sparse-topk), and mixed prefill+decode steps attack orthogonal bottlenecks (decode stride, long-context KV bandwidth, and prefill/decode duty cycle), so artificial mutual exclusions leave compound throughput on the table. Mechanism: audit every guard that disables DSpark alongside --sparse-topk or mixed steps, remove fake exclusions where kernel and paged-KV invariants hold, and gate genuine incompatibilities explicitly. Measure: accepted draft tokens per verify step, decode tok/s at >=64K context under concurrent prefill, and correct cards/h."
   :moved-from "inky t-width-dspark-sparse-mixed at e33d99b")
  (:id "t-width-warmup-rush" :type :task :title "Warm-up rush: cold-start admission and staggered prefill smoothing" :state :doing
   :evidence ("src/serve.rs" "src/scheduler.rs" "src/serve/block_cache.rs" "nx-1-04aca9a38a6a43efb05f9957cda02cba")
   :note "Owner: Emma (started, 2026-12-02; paired with t-width-prefill-admission). Why: launching a 24-card bench wave admits 24 cold ~10K+ prompts simultaneously, saturating prefill chunks, delaying first token across the whole cohort, and spiking KV pool and spill pressure before any lane enters steady-state decode. Mechanism: smooth cold-start prefill admission and stagger initial prefill cohorts (with shared harness-prefix singleflight) so early lanes reach decode and tool execution promptly while trailing cold lanes ramp in cleanly. Measure: cohort TTFT p50/p95 during bench start-up, idle-lane seconds, KV pool preemptions, and correct cards/h."
   :moved-from "inky t-width-warmup-rush at e33d99b")
  (:id "w-width-wasted-thinking" :type :work-set :children ("t-width-effort-budget-sweep" "t-research-think-steer")
   :moved-from "inky w-width-wasted-thinking at e33d99b")
  (:id "t-width-effort-budget-sweep" :type :task :title "Wasted thinking: effort and thinking-budget sweep on sprint-bench" :state :todo
   :evidence ("src/serve/think_cap.rs" "https://github.com/robotgamedevelopers/inky/pull/241" "https://github.com/robotgamedevelopers/inky/pull/219" "nx-1-04aca9a38a6a43efb05f9957cda02cba")
   :note "Added 2026-12-02 (linked with t-research-think-steer under w-width-wasted-thinking). Why: thinking consumes roughly half of all generated tokens and roughly two thirds on failed or timed-out cards, burning decode budget and wall clock before an actionable tool call. Mechanism: sweep --effort (low / medium / high) and multi-message thinking-budget / answer-room caps (#241, ThinkCap.tla #219) on sprint-bench, then compare the best setting against residual think-steering (t-research-think-steer). Measure: thinking tokens per turn, capped/runaway turn rate, Pro both-green rate (must not drop), and correct cards/h."
   :moved-from "inky t-width-effort-budget-sweep at e33d99b")
  (:id "t-width-last-turn-reuse-echo-thinking" :type :task :title "Reuse misses on last turns (miss_diverged / hit_prefix_diverged): /v1/messages echoed thinking (#239 arm)" :state :doing
   :evidence ("https://github.com/robotgamedevelopers/inky/pull/239" "https://github.com/robotgamedevelopers/inky/pull/233" "src/serve/messages.rs" "nx-1-04aca9a38a6a43efb05f9957cda02cba")
   :note "Added 2026-12-02. Why: when /v1/messages clients omit or strip prior assistant thinking blocks on the next tool turn, the re-rendered prompt diverges at the prior reply's thinking boundary (recorded as miss_diverged or hit_prefix_diverged), forcing inky to re-prefill the assistant reply and losing turn-end approximate KV reuse. Mechanism: evaluate the #239 arm rendering inky's own prior thinking blocks back into the prompt so consecutive Messages turns stay prefix-identical across the full reply. Measure: hit_reply_end share vs miss_diverged / hit_prefix_diverged on multi-turn /v1/messages cards, saved prefill tokens/ms, and correct cards/h."
   :moved-from "inky t-width-last-turn-reuse-echo-thinking at e33d99b")
  (:id "t-width-forks-head-to-head" :type :task :title "inky-vs-forks head-to-head on same cards, same Mac, scored on correct cards/h" :state :todo
   :evidence ("https://github.com/robotgamedevelopers/inky/pull/180" "nx-1-04aca9a38a6a43efb05f9957cda02cba")
   :note "Added 2026-12-02 (per t-mode-erisinky). Why: community Inkling forks (ErisInky, Chad's and djkz's branches, stock llama.cpp) report single-stream or anecdotal speeds under different prompts, quantizations, and hardware states, which cannot guide engineering choices at width. Mechanism: run head-to-head ABBA comparisons on the exact same frozen sprint-bench card panel and same MacBook Pro under Stella's captured bench conditions, scoring throughput and quality together. Measure: correct (both-green) cards/h, per-card wall latency, peak wired/RSS memory, and failure breakdown."
   :moved-from "inky t-width-forks-head-to-head at e33d99b")
  (:id "t-width-dflash2-drafter" :type :task :title "DFlash2 ~0.5B block-diffusion drafter (incoai/Inkling-2-Mini-DFlash2, Apache-2.0): design and speculative arm behind DSpark + sparse + mixed" :state :todo
   :evidence ("https://huggingface.co/incoai/Inkling-2-Mini-DFlash2" "docs/DSPARK.md" "nx-1-f455623c9602459db959e5036a65c798")
   :note "Added 2026-12-02 (nx-1-f455623c9602459db959e5036a65c798; sequenced behind t-width-dspark-sparse-mixed). Why: incoai released Inkling-2-Mini-DFlash2 (~0.5B block-diffusion drafter, Apache-2.0), which drafts a whole speculative block in parallel conditioned on target hidden states instead of sequential token-by-token drafting, potentially raising multi-token acceptance over DSpark if its ~1 GB weights and Metal dispatch fit cleanly alongside W16-W24 KV pools. Mechanism: write the GGUF/Metal integration design (hidden-state tap, block-diffusion forward pass, batched verify span wiring, memory footprint, and Apache-2.0 attribution) and benchmark a gated speculative arm only after DSpark + --sparse-topk + mixed steps are baselined. Measure: draft acceptance length, net decode tok/s at width, memory per lane, and correct cards/h vs DSpark and non-speculative fast mode."
   :moved-from "inky t-width-dflash2-drafter at e33d99b")
  (:id "t-mode-erisinky" :type :task :title "Any ErisInky import only through the lane-width filter, after the baseline exists" :state :todo
   :note "Decided 2026-11-29. Why: ErisInky (Eris's fork) reports high single-stream speed (t-research-rci-teams), but inky's job is many lanes. No import before inky's own benchmark baseline exists; then a change is taken only if it improves the score at nova-sprint's lane width, not at one lane. Measure: the scorecard with and without the change, at width."
   :moved-from "inky t-mode-erisinky at e33d99b")

  ; ---------------------------------------------------------------- Inkling: context (from inky)
  (:id "inkling-context" :type :roadmap :title "Inkling: context"
   :note "Moved from inky's roadmap (areas later, sprint-bench-ideas) at inky main e33d99b, 2026-12-05, when inky was set to finish on stable v3.0.x point releases and further Inkling work moved to tachikoma."
   :rows (("later-ctx-2m" "Ultra-long 512K, 1M and 2M context scaling on block-pooled KV4 + Sparse Top-K: lift the 262,080 u32 contiguous cap and widen sketch scoring to 16,384–32,768 blocks" :later t)
          ("sbi-long-context" "A larger context window per tier: the GGUF declares 1,048,576 tokens and inky serves 131,072; size KV for a few long pro cards (a mixed budget) and measure quality at depth")
          ("sbi-lanes-by-context" "Lane count chosen from summed context, not a fixed width (tier-aware serving)")
          ("sbi-threshold-compaction" "Rare threshold compaction (for example, once at 64K context), keeping append-only reuse"))
   :columns (("done" "done"))
   :cells (("later-ctx-2m" "done" "t-later-ctx-2m")
           ("sbi-long-context" "done" "t-sbi-long-context")
           ("sbi-lanes-by-context" "done" "t-sbi-lanes-by-context")
           ("sbi-threshold-compaction" "done" "t-sbi-threshold-compaction")))
  (:id "t-later-ctx-2m" :type :task :title "Ultra-long 512K, 1M and 2M context scaling on block-pooled KV4 + Sparse Top-K: lift the 262,080 u32 contiguous cap and widen sketch scoring to 16,384–32,768 blocks" :state :todo :note "Inkling 2 Mini is natively trained to inkling2_loop.context_length = 1,048,576 (NoPE + log-scale Q past 8,192 + 1,024 SWA ring). Lift MAX_CONTEXT past 262,080 on 64-bit block-pooled KV4 + Sparse Top-K + .ikv stitch, extend k_score_full_sketch_dec past 4,096 blocks to 8,192 (512K), 16,384 (1M), and 32,768 (2M), and benchmark accuracy, memory, and multi-lane throughput on M5 Max."
   :moved-from "inky t-later-ctx-2m at e33d99b")
  (:id "t-sbi-long-context" :type :task :title "A larger context window per tier: the GGUF declares 1,048,576 tokens and inky serves 131,072; size KV for a few long pro cards (a mixed budget) and measure quality at depth" :state :todo
   :moved-from "inky t-sbi-long-context at e33d99b")
  (:id "t-sbi-lanes-by-context" :type :task :title "Lane count chosen from summed context, not a fixed width (tier-aware serving)" :state :todo
   :moved-from "inky t-sbi-lanes-by-context at e33d99b")
  (:id "t-sbi-threshold-compaction" :type :task :title "Rare threshold compaction (for example, once at 64K context), keeping append-only reuse" :state :todo
   :moved-from "inky t-sbi-threshold-compaction at e33d99b")

  ; ---------------------------------------------------------------- Inkling: ideas from sprint-bench (from inky)
  (:id "inkling-ideas" :type :roadmap :title "Inkling: ideas from sprint-bench"
   :note "Moved from inky's roadmap (area sprint-bench-ideas) at inky main e33d99b, 2026-12-05, when inky was set to finish on stable v3.0.x point releases and further Inkling work moved to tachikoma."
   :rows (("sbi-loopcd-sweep" "LoopCD sweep on pro cards: omega 0 / 0.3 / 1 / 2, tuned on the tuning half and confirmed on the held-out half")
          ("sbi-effort" "Effort low / medium / high on pro cards")
          ("sbi-parallel-attempts" "Parallel attempts per card (n = 1 / 2 / 4) with distinct recorded seeds and forced divergence; pick by the card's own public checks only, never the referee")
          ("sbi-retry-fast-fail" "Retry only cards that failed fast (not timeouts) with a new seed; measure the flip rate, which also measures how correlated attempts are")
          ("sbi-worker-framing" "Worker framing variants (expert frame, plan-test-verify loop, stop when the gates pass), as fixed text early in the prompt")
          ("sbi-decode-kv-bandwidth" "Decode KV-read bandwidth: about 1.9 ms per lane per step at about 210 GB/s effective against 565 peak; profile first (batch 1/4/8/16/24 histogram plus a phase profile)")
          ("sbi-loops-4" "Loop count 4 against the trained 3 on pro cards (expected worse; a cheap check)")
          ("sbi-harness-prefix" "Share the identical harness prefix (system prompt plus tool definitions, about 10K tokens) across cards, within the reuse isolation rules")
          ("sbi-b1-drafter" "B=1 decode fast path, and a batched neural drafter (DSpark as tested lost: 2.9% acceptance)"))
   :columns (("done" "done"))
   :cells (("sbi-loopcd-sweep" "done" "t-sbi-loopcd-sweep")
           ("sbi-effort" "done" "t-sbi-effort")
           ("sbi-parallel-attempts" "done" "t-sbi-parallel-attempts")
           ("sbi-retry-fast-fail" "done" "t-sbi-retry-fast-fail")
           ("sbi-worker-framing" "done" "t-sbi-worker-framing")
           ("sbi-decode-kv-bandwidth" "done" "t-sbi-decode-kv-bandwidth")
           ("sbi-loops-4" "done" "t-sbi-loops-4")
           ("sbi-harness-prefix" "done" "t-sbi-harness-prefix")
           ("sbi-b1-drafter" "done" "t-sbi-b1-drafter")))
  (:id "t-sbi-loopcd-sweep" :type :task :title "LoopCD sweep on pro cards: omega 0 / 0.3 / 1 / 2, tuned on the tuning half and confirmed on the held-out half" :state :todo
   :moved-from "inky t-sbi-loopcd-sweep at e33d99b")
  (:id "t-sbi-effort" :type :task :title "Effort low / medium / high on pro cards" :state :todo
   :moved-from "inky t-sbi-effort at e33d99b")
  (:id "t-sbi-parallel-attempts" :type :task :title "Parallel attempts per card (n = 1 / 2 / 4) with distinct recorded seeds and forced divergence; pick by the card's own public checks only, never the referee" :state :todo
   :moved-from "inky t-sbi-parallel-attempts at e33d99b")
  (:id "t-sbi-retry-fast-fail" :type :task :title "Retry only cards that failed fast (not timeouts) with a new seed; measure the flip rate, which also measures how correlated attempts are" :state :todo
   :moved-from "inky t-sbi-retry-fast-fail at e33d99b")
  (:id "t-sbi-worker-framing" :type :task :title "Worker framing variants (expert frame, plan-test-verify loop, stop when the gates pass), as fixed text early in the prompt" :state :todo
   :moved-from "inky t-sbi-worker-framing at e33d99b")
  (:id "t-sbi-decode-kv-bandwidth" :type :task :title "Decode KV-read bandwidth: about 1.9 ms per lane per step at about 210 GB/s effective against 565 peak; profile first (batch 1/4/8/16/24 histogram plus a phase profile)" :state :todo
   :moved-from "inky t-sbi-decode-kv-bandwidth at e33d99b")
  (:id "t-sbi-loops-4" :type :task :title "Loop count 4 against the trained 3 on pro cards (expected worse; a cheap check)" :state :todo
   :moved-from "inky t-sbi-loops-4 at e33d99b")
  (:id "t-sbi-harness-prefix" :type :task :title "Share the identical harness prefix (system prompt plus tool definitions, about 10K tokens) across cards, within the reuse isolation rules" :state :todo
   :moved-from "inky t-sbi-harness-prefix at e33d99b")
  (:id "t-sbi-b1-drafter" :type :task :title "B=1 decode fast path, and a batched neural drafter (DSpark as tested lost: 2.9% acceptance)" :state :todo
   :moved-from "inky t-sbi-b1-drafter at e33d99b")

  ; ---------------------------------------------------------------- Inkling: LoRA, RFT and GRPO (from inky)
  (:id "inkling-lora" :type :roadmap :title "Inkling: LoRA, RFT and GRPO"
   :note "Moved from inky's roadmap (area sprint-bench-ideas) at inky main e33d99b, 2026-12-05, when inky was set to finish on stable v3.0.x point releases and further Inkling work moved to tachikoma."
   :rows (("sbi-lora-runtime" "Runtime LoRA in inky: the adapter applied beside each attention projection at full precision, switchable, never merged into the 8-bit weights")
          ("sbi-lora-pi-adapter" "Score harness-hub's RL-trained Inkling-2-Mini-pi-adapted LoRA on/off on sprint-bench, judged on correct cards/h")
          ("sbi-lora-merge-loss" "Measure how much of a LoRA update survives a merge and requantise to Q8_0, against runtime application")
          ("sbi-lora-solved" "Rejection-sampling fine-tuning (RFT): a QLoRA trained on our exact quantised weights from passed, efficient sprint-bench trajectories, on the studio")
          ("sbi-lora-iterate" "Expert iteration: repeat RFT rounds (serve the adapter, keep its new winners, retrain), stepping toward RL")
          ("sbi-lora-reviewer" "A separate reviewer LoRA beside the coder LoRA on one base, chosen per request (coder lanes and reader lanes), trained on reader findings that led to fixes plus clean passes")
          ("sbi-lora-grpo" "Real RL (GRPO, verifiable rewards) on short verifiable tasks locally, or on rented GPUs only if Glenn asks"))
   :columns (("done" "done"))
   :cells (("sbi-lora-runtime" "done" "t-sbi-lora-runtime")
           ("sbi-lora-pi-adapter" "done" "t-sbi-lora-pi-adapter")
           ("sbi-lora-merge-loss" "done" "t-sbi-lora-merge-loss")
           ("sbi-lora-solved" "done" "t-sbi-lora-solved")
           ("sbi-lora-iterate" "done" "t-sbi-lora-iterate")
           ("sbi-lora-reviewer" "done" "t-sbi-lora-reviewer")
           ("sbi-lora-grpo" "done" "t-sbi-lora-grpo")))
  (:id "t-sbi-lora-runtime" :type :task :title "Runtime LoRA in inky" :state :todo
   :note "Added 2026-12-03 (Glenn: add to roadmap). Why: a LoRA is a small low-rank correction y += (alpha/r) B(A x) beside a frozen layer; merged into 8-bit attention weights, rounding discards much of it, so apply it at run time where it stays exact and can be switched on and off on one build. Branch rowan/fast-lora-adapter. Done: off is bit-identical, on matches an fp32 reference, and the fast-path report names it."
   :moved-from "inky t-sbi-lora-runtime at e33d99b")
  (:id "t-sbi-lora-pi-adapter" :type :task :title "Score the harness-hub Pi-adapted LoRA on sprint-bench" :state :todo
   :note "Added 2026-12-03. Why: harness-hub (Hugging Face) trained a rank-32 attention LoRA for Inkling 2 Mini with GRPO inside the Pi agent, rewarding passes plus fewer tool calls and tokens; one write-up measured about 40% less reasoning and better tool-call formatting on an M5. Our main loss is cards hitting their 2-hour deadline, which is what it targets. Caveats: small samples, trained on BF16 weights against our quantised ones, and less work may mean less checking (it missed a hidden check every fix run). Measure: one on/off pair on the same build; the verdict is correct cards/h."
   :moved-from "inky t-sbi-lora-pi-adapter at e33d99b")
  (:id "t-sbi-lora-merge-loss" :type :task :title "Merge loss of a LoRA into quantised weights" :state :todo
   :note "Added 2026-12-03. Why: decides whether a merged GGUF is ever acceptable. Measure: the fraction of weights changed and the logit KL after merge-in-fp32-then-Q8_0, against runtime application."
   :moved-from "inky t-sbi-lora-merge-loss at e33d99b")
  (:id "t-sbi-lora-solved" :type :task :title "Rejection-sampling fine-tuning (RFT) on our own trajectories" :state :todo
   :note "Added 2026-12-01, sharpened 2026-12-03. Why: online RL needs thousands of fresh rollouts, and ours take up to 2 hours, so it is out of reach locally; RFT keeps the passed, efficient trajectories we already record and trains on them once (supervised, assistant tokens only). Trained as a QLoRA against our exact quantised weights, so it corrects the model we actually serve. Feasibility (stack support for the MoE layers, memory, tokens/s at 4K-64K on the studio) is being measured first. Held out (Glenn, 2026-12-03: sprint-bench is what makes this measurable, so protect it): before any training, freeze a held-out card set that is never trained on and is the only set scored; train on public checks only, and keep the hidden referee hidden, so a model that learns to game the public checks is caught. Measure: an on/off pair on the held-out set; correct cards/h."
   :moved-from "inky t-sbi-lora-solved at e33d99b")
  (:id "t-sbi-lora-iterate" :type :task :title "Expert iteration" :state :todo
   :note "Added 2026-12-03. Why: each round serves the adapter, keeps its new winners and retrains; repeated, RFT approaches RL. Only after a first RFT round moves correct cards/h."
   :moved-from "inky t-sbi-lora-iterate at e33d99b")
  (:id "t-sbi-lora-reviewer" :type :task :title "Reviewer LoRA, separate from the coder LoRA" :state :todo
   :note "Decided 2026-12-03 (Glenn asked; Rowan decided yes, separate). Why: a coder is rewarded for finishing with less work and a reviewer for thorough scepticism; one adapter trained on both blurs them, while two adapters on one base cost almost nothing and are chosen per lane. Data: nova-sprint reader findings that led to a fix and prax review threads (positives), plus diffs readers passed that held up (negatives), so it does not learn to always find something; training repos from the public allowlist only. Order: after the coder RFT adapter shows a gain. Measure: precision and recall on held-out cards with planted defects and clean controls, then correct cards/h with the reviewer adapter in reader lanes."
   :moved-from "inky t-sbi-lora-reviewer at e33d99b")
  (:id "t-sbi-lora-grpo" :type :task :title "GRPO with verifiable rewards" :state :todo
   :note "Added 2026-12-03. Why: the real thing harness-hub did. Locally only on short verifiable tasks (minutes, not hours), with both M5s rolling out and the studio training; at scale only on rented GPUs, and only when Glenn asks for them."
   :moved-from "inky t-sbi-lora-grpo at e33d99b")

  ; ---------------------------------------------------------------- Inkling: later (from inky)
  (:id "inkling-later" :type :roadmap :title "Inkling: later"
   :note "Moved from inky's roadmap (area later) at inky main e33d99b, 2026-12-05, when inky was set to finish on stable v3.0.x point releases and further Inkling work moved to tachikoma."
   :rows (("later-wide-verify" "Time/stride axis — Wide speculative verification (lg_rows >= 512, shared per-lane key-tile staging across 1+k rows) and DSpark neural drafter forward pass" :later t)
          ("later-grammar-fastforward" "Time/stride axis — Tool-call grammar token fast-forwarding: advance deterministic forced JSON wrapper/schema token runs in one span instead of one step per token" :later t)
          ("later-moe-bus-256" "Weight/bus axis — Full 256-thread ring weight staging in k_moe_dec_sg8 / k_gemm_dec_sg8 (~50% -> >85% M5 Max bus, 0-bit dbatch diff) and lifting MAX_SPANS to 256 concurrent KV4 lanes" :later t)
          ("later-w4a8-int8" "Weight/tensor axis — M5 Max Int8 tensor-unit prefill GEMMs (W4A8, ~60 TOPS vs ~30 TFLOPS FP16), MMA fixed-split attention, and 3-bit WHT cold MoE expert quantization behind the quality gate" :later t)
          ("later-prefill-partials" "Duty-cycle/prefill axis — Dedicated ~256 MiB prefill split-partial scratch buffer and query-row K/V tile sharing in k_attn_fixed_b_blk (50–100x fewer barriered dispatches at 20K–256K+, bit-exact)" :later t)
          ("later-async-sample-cb" "Duty-cycle axis — Zero-dark-GPU step overlap: parallel/GPU top-64 candidate reduction for default top-k/top-p sampling, chunked multi-layer command-buffer commits, and GPU token pre-encoding" :later t)
          ("later-decode-gpu-waits" "Profile GPU waits between kernels in single-token decode on M5 Max" :later t)
          ("later-seal-reply-kv" "Turn-to-turn memory axis — Seal decode-written reply K/V blocks into the prefix cache, mid-span ShortConv state capture (k_state_keep), and cheaper interior start-point window eviction" :later t)
          ("later-tb5-multimac" "Multi-Mac axis — Distributed MoE expert parallelism and sharded KV block pools across unified-memory Macs over Thunderbolt 5 RDMA" :later t)
          ("later-inkling-family-m5ultra" "Model-scale axis — Parameterize inky for Inkling 2 Small (594B / 17B active, 384 experts) and Inkling (975B / 41B active) on 512 GB M5 Ultra Mac Studio (and dual-Studio TB5)" :later t)
          ("later-qwen4-tachikoma" "Research: serve Qwen4-35B-A3B (multi-model; rename to tachikoma)" :later t)
          ("later-memory-search" "Research: search over the lane's raw log against compaction (after the effort sweep)" :later t))
   :columns (("done" "done"))
   :cells (("later-wide-verify" "done" "t-later-wide-verify")
           ("later-grammar-fastforward" "done" "t-later-grammar-fastforward")
           ("later-moe-bus-256" "done" "t-later-moe-bus-256")
           ("later-w4a8-int8" "done" "t-later-w4a8-int8")
           ("later-prefill-partials" "done" "t-later-prefill-partials")
           ("later-async-sample-cb" "done" "t-later-async-sample-cb")
           ("later-decode-gpu-waits" "done" "t-later-decode-gpu-waits")
           ("later-seal-reply-kv" "done" "t-later-seal-reply-kv")
           ("later-tb5-multimac" "done" "t-later-tb5-multimac")
           ("later-inkling-family-m5ultra" "done" "t-later-inkling-family-m5ultra")
           ("later-qwen4-tachikoma" "done" "t-later-qwen4-tachikoma")
           ("later-memory-search" "done" "t-later-memory-search")))
  (:id "t-later-wide-verify" :type :task :title "Time/stride axis — Wide speculative verification (lg_rows >= 512, shared per-lane key-tile staging across 1+k rows) and DSpark neural drafter forward pass" :state :todo :note "Raise verify arena capacity (spans * (1 + k) <= lg_rows from 128 to >= 512) so 64+ lanes keep k = 3..4 draft verification without falling back to 1-token decode, stage each lane's K/V tiles once across its 1+k verify rows, implement the neural forward pass for DSpark drafter weights in src/dspark.rs, and reconcile docs/DSPARK.md acceptance figures."
   :moved-from "inky t-later-wide-verify at e33d99b")
  (:id "t-later-grammar-fastforward" :type :task :title "Time/stride axis — Tool-call grammar token fast-forwarding: advance deterministic forced JSON wrapper/schema token runs in one span instead of one step per token" :state :todo :note "On tool-call turns (~90.5% of fleet agent turns), canonical JSON wrapper prefixes, field keys, and closers are uniquely determined by the grammar; splice forced token runs in a single span rather than spending ~10–15 serial decode steps per turn."
   :moved-from "inky t-later-grammar-fastforward at e33d99b")
  (:id "t-later-moe-bus-256" :type :task :title "Weight/bus axis — Full 256-thread ring weight staging in k_moe_dec_sg8 / k_gemm_dec_sg8 (~50% -> >85% M5 Max bus, 0-bit dbatch diff) and lifting MAX_SPANS to 256 concurrent KV4 lanes" :state :todo :note "Currently only tid < 128 (half of sg8) stages MoE weights with one 16 B load per 128-wide k-step and a barrier (~50% of 565 GB/s M5 Max bus). Stage with all 256 threads across a 3–4 deep ring gated on 0-bit dbatch parity, and raise MAX_SPANS / decode_span_limit from 128 to 256 lanes now that KV4 halves per-lane memory."
   :moved-from "inky t-later-moe-bus-256 at e33d99b")
  (:id "t-later-w4a8-int8" :type :task :title "Weight/tensor axis — M5 Max Int8 tensor-unit prefill GEMMs (W4A8, ~60 TOPS vs ~30 TFLOPS FP16), MMA fixed-split attention, and 3-bit WHT cold MoE expert quantization behind the quality gate" :state :todo :note "Exploit M5 Max's ~2x wider Int8 tensor pipe (57–61 TOPS vs ~30 TFLOPS FP16) for opt-in W4A8 prefill GEMMs, evaluate matmul2d fixed-split attention (k_attn_h / k_attn_bt), and test Hadamard-rotated ~3-bit quantization on the 128 cold MoE experts behind the quality replay gate. Emma Gemini (2026-11-28) proposes the same cold-expert step as mixed-precision MoE: 3-bit or IQ3-class cold experts with the prelude, coda, attention and router kept at Q4_K or higher (QuaRot arXiv 2404.00456). Lossy, behind the quality replay. 5-7 days."
   :moved-from "inky t-later-w4a8-int8 at e33d99b")
  (:id "t-later-prefill-partials" :type :task :title "Duty-cycle/prefill axis — Dedicated ~256 MiB prefill split-partial scratch buffer and query-row K/V tile sharing in k_attn_fixed_b_blk (50–100x fewer barriered dispatches at 20K–256K+, bit-exact)" :state :todo :note "Prefill fixed_attn_batch currently reuses decode ar.part (~256 splits -> 1 row/dispatch past ~33K, ~87K barriered dispatches per 4K chunk at 40K). Allocate a dedicated prefill partial buffer (updating SplitArena.tla), batch spans via descriptors, and share staged K/V tiles across query rows in k_attn_fixed_b_blk."
   :moved-from "inky t-later-prefill-partials at e33d99b")
  (:id "t-later-async-sample-cb" :type :task :title "Duty-cycle axis — Zero-dark-GPU step overlap: parallel/GPU top-64 candidate reduction for default top-k/top-p sampling, chunked multi-layer command-buffer commits, and GPU token pre-encoding" :state :todo :note "Default top_k=64, top_p=0.95 requests currently bypass GPU sampling and scan 201K logits serially per lane after waitUntilCompleted (10–25 ms idle at 64L). Offload top-64 (value, id, finiteness) reduction to GPU/worker pool, commit command buffers every few layers so GPU starts during CPU encode, and read next token directly on GPU."
   :moved-from "inky t-later-async-sample-cb at e33d99b")
  (:id "t-later-decode-gpu-waits" :type :task :title "Profile GPU waits between kernels in single-token decode on M5 Max" :state :todo :note "Capture a Metal trace for one active lane generating one token per step on M5 Max. Rank inter-kernel waits by time per token, then benchmark one change targeting the largest repeatable gap. If depth mixing dominates, test distributing its work across threadgroups. Alternate baseline and candidate runs on identical short and 10K-token prompts. Record GPU wait time, end-to-end decode tokens/s, and logit parity against the baseline. The Strata M3 Max depth-mixing result (~4% faster decode) motivates the experiment. It is an external result: https://github.com/chrispatil/inkling-2-mini-metal-kernel-tuning"
   :moved-from "inky t-later-decode-gpu-waits at e33d99b")
  (:id "t-later-seal-reply-kv" :type :task :title "Turn-to-turn memory axis — Seal decode-written reply K/V blocks into the prefix cache, mid-span ShortConv state capture (k_state_keep), and cheaper interior start-point window eviction" :state :todo :note "crosspath proves decode-written K/V matches prefill bit-for-bit (engine.rs:4905 comment was stale): seal generated reply blocks in finish_decode_span to avoid re-prefilling ~195 reply tokens on continuation turns, capture ShortConv state at message/divergence boundaries inside one span, and evict/spill interior start-point window blocks first."
   :moved-from "inky t-later-seal-reply-kv at e33d99b")
  (:id "t-later-tb5-multimac" :type :task :title "Multi-Mac axis — Distributed MoE expert parallelism and sharded KV block pools across unified-memory Macs over Thunderbolt 5 RDMA" :state :todo :note "Scale horizontal bandwidth (>1.1 TB/s) and unified KV capacity (256–640+ GiB) past a single Mac by sharding the 128 MoE experts or KV block pools over low-latency Thunderbolt 5 RDMA."
   :moved-from "inky t-later-tb5-multimac at e33d99b")
  (:id "t-later-inkling-family-m5ultra" :type :task :title "Model-scale axis — Parameterize inky for Inkling 2 Small (594B / 17B active, 384 experts) and Inkling (975B / 41B active) on 512 GB M5 Ultra Mac Studio (and dual-Studio TB5)" :state :todo :note "Inkling 2 Small (594B total, 17B active, 48 unlooped layers with 40 SWA + 8 NoPE Full-Attention, ShortConv, attn_res, 384 routed experts top-8, 1M context) and 1st-gen Inkling (975B total, 41B active) share Inkling 2 Mini's core operator set. Parameterize d_model, n_ff, n_experts, loop_count, and native NVFP4/MXFP8/Q4_K/Q3_K weights + m5-ultra-512gb tuning to run 32–64 concurrent 128K–256K KV4 lanes of Inkling 2 Small on a single 512 GB M5 Ultra Mac Studio (~1.13 TB/s bus) and 975B across single-box Q3_K or dual-Studio TB5."
   :moved-from "inky t-later-inkling-family-m5ultra at e33d99b")
    (:id "t-later-qwen4-tachikoma" :type :task :title "Research: serve Qwen4-35B-A3B (multi-model; rename to tachikoma)" :state :todo
   :note "Added 2026-12-04 (Glenn: \"I think if inky becomes more than just inkling, and becomes the best way to run fast, wide agent work multiple lanes on M5, then we rename to 'tachikoma' OK? Let's just research for now.\"). Research only; the feasibility report is in progress. Qwen4-35B-A3B: about 3B active parameters, plus a 20.5B-parameter n-gram (Engram) lookup table (16 rows of 128 per token, about 4 KiB per token, injected early with learned gates); DeepSWE 61.8 against Inkling 2 Mini 48.2 (not a controlled comparison). Source: Tim Kellogg, https://timkellogg.me/blog/2026/12/04/qwen4-ngram-memory. Also (Tim Kellogg, https://bsky.app/profile/timkellogg.me/post/3n3ugbuchvk2h): recent models are dropping full attention entirely (linear like Gated DeltaNet or Mamba, sliding window, learned sparse like DeepSeek or Qwen Sparse Attention), and Qwen4 has no full attention. Why it matters: the v3.0.0 kernel profile shows decode attention is 43-58% of a 24-lane step and grows with per-lane context (about 0.05 ms per row per 1K tokens), so a model without full attention removes inky's largest context-dependent cost and shrinks KV per lane (more lanes per GB). Feasibility (2026-12-04, still research, not now): Apache-2.0; 40 layers as 10 groups of 3 Gated DeltaNet linear-attention layers and 1 sparse (QSA) layer choosing the top 2048 tokens with no window; KV only on the 10 QSA layers (about 10.3 KiB per token at 8-bit) plus about 63 MB of fixed linear state per lane; MoE of 256 experts, top 8 plus one shared, about 3.3B active; a 20.5B n-gram table (16 hash heads, 16 rows per token); a 0.86B drafter (about 2.25 of 3 tokens accepted). llama.cpp runs it on Metal since 2026-12-03 with the table active (ggml-org Q4_K_M 32.9 GB; Unsloth table at Q8_0 21.8 GB). Fit on the M5 Max is easy (worst case about 80 GB at 24 lanes x 128K). Per-lane bytes per token at 64K: about 170 MB against Inkling's about 1.1 GB (about 6x less, flat with context). Rough decode ceiling 300-450 tok/s at 24 lanes against inky v3's about 125 (an estimate; tok/s is not cards/h). Vendor-run, uncontrolled quality: DeepSWE 61.8 vs 48.2, Terminal-Bench 21.2 vs 5.6, NL2Repo 51.7 vs 41.8. Work in inky: about 10-15K lines of Rust plus 5-8K of Metal, 3-6 weeks (DeltaNet, QSA, a 4-stream residual, the n-gram gather, drafter verify with state rollback, tiktoken plus an XML tool-call parser, a model-family seam). The model is about 2 days old, so expect template and parser bugs. Cheapest first experiment: stock llama.cpp serving Qwen4 (Q4_K_M plus a Q8_0 table) scored on sprint-bench cards against the 8.00 cards/h baseline. Only if that is good does inky become a multi-model engine; then the rename to tachikoma. Measure: correct cards/h."
   :moved-from "inky t-later-qwen4-tachikoma at e33d99b")
  (:id "t-later-memory-search" :type :task :title "Research: search over the lane's raw log against compaction (after the effort sweep)" :state :todo
   :note "Decided with Glenn, 2026-12-04 (\"Sounds really really cool\"). Source: https://hatchery.build/blog/the-bitter-lesson-for-agent-memory. The finding: compressing memory ahead of time (summaries, extracted facts, compaction) loses detail that later matters; letting the agent search an append-only log (full text plus SQL) beat specialised memory systems at far lower cost; precomputed notes helped weaker models only. For inky: (1) OpenCode compacts at 131072 or 176128 tokens in our card runs, and that is lossy. The test: keep the transcript and give the agent a search tool over it instead of compacting, or alongside compaction. (2) Speed: compaction rewrites the prompt and throws away its cached KV prefix; a log that only grows keeps the prefix cache and kv-stitch valid. (3) Inkling Mini is small, so also test search plus a notes file. Judge it on correct cards/h on the card set. Start only after the effort sweep (r12-r15) shows how often compaction happens."
   :moved-from "inky t-later-memory-search at e33d99b")

  ; ---------------------------------------------------------------- the seam: generalize to model families
  (:id "seam" :type :roadmap :title "The model-family seam"
   :rows (("desc" "A model description read from the weights' metadata: layers, attention kind, MoE shape, loop structure, no Inkling constants")
          ("loop" "Loop structure generic: which layers loop, how often, controller, coda; LoopCD and LoRA-per-visit written against it")
          ("attn" "Attention kinds behind one interface: GQA with sliding windows and sinks, MLA, Gated DeltaNet and other linear attention, sparse attention")
          ("moe" "MoE routing kinds: top-k, shared experts, expert precision per family")
          ("quant" "Quant formats per tensor class, quality first: 8-bit attention and embedding, Q6_K head, FP4 and NV4 experts")
          ("kv" "KV formats per attention kind, sized per lane, with recurrent state for linear attention")
          ("stream" "Routed experts streamed from SSD into a resident expert cache, for models larger than memory (from seeker)")
          ("chat" "Tokenizer, chat template and tool-call grammar per family")
          ("profile" "Tuned to the M5 Max MacBook Pro as specifically as inky: lanes, KV pool, context per lane, prefill chunking, kernel choice; no portability layer"))
   :columns (("done" "done"))
   :cells (("desc" "done" "t-desc") ("loop" "done" "t-loop") ("attn" "done" "t-attn") ("moe" "done" "t-moe")
           ("quant" "done" "t-quant") ("kv" "done" "t-kv") ("stream" "done" "t-stream") ("chat" "done" "t-chat")
           ("profile" "done" "t-profile")))
  (:id "t-desc" :type :task :title "Model description from metadata" :state :todo)
  (:id "t-loop" :type :task :title "Generic loop structure" :state :todo
   :note "Inkling loops layers 6-17 three times; more looped models are coming, Looped-Qwen4 first. Tests cover a second loop shape.")
  (:id "t-attn" :type :task :title "Attention kinds behind one interface" :state :todo)
  (:id "t-moe" :type :task :title "MoE routing kinds" :state :todo)
  (:id "t-quant" :type :task :title "Quant formats per tensor class" :state :todo
   :note "Quality over speed: no lossy format for throughput without a matched pass-rate check.")
  (:id "t-kv" :type :task :title "KV formats per attention kind" :state :todo)
  (:id "t-stream" :type :task :title "SSD expert streaming and expert cache" :state :todo
   :links ("https://github.com/chadlyb/seeker"))
  (:id "t-chat" :type :task :title "Tokenizer, template and tool calls per family" :state :todo)
  (:id "t-profile" :type :task :title "Tuned to the M5 Max MacBook Pro, as specific as inky" :state :todo)

  ; ---------------------------------------------------------------- the families, ported in
  (:id "families" :type :roadmap :title "Model families"
   :rows (("load" "Loads and matches the reference runtime's logits")
          ("lane" "Serves one lane at the expected decode rate")
          ("wide" "Serves wide: as many lanes as the machine profile allows")
          ("cards" "Scored: correct sprint cards per hour at T=1, against inky's Inkling"))
   :columns (("inkling" "Inkling 2 Mini") ("qwen4" "Qwen4-35B-A3B") ("looped" "Looped-Qwen4-35B-A3B") ("deepseek" "DeepSeek V4.1 Flash"))
   :cells (("load" "inkling" "f-ink-load") ("load" "qwen4" "f-qw-load") ("load" "looped" "f-lq-load") ("load" "deepseek" "f-ds-load")
           ("lane" "inkling" "f-ink-lane") ("lane" "qwen4" "f-qw-lane") ("lane" "looped" "f-lq-lane") ("lane" "deepseek" "f-ds-lane")
           ("wide" "inkling" "f-ink-wide") ("wide" "qwen4" "f-qw-wide") ("wide" "looped" "f-lq-wide") ("wide" "deepseek" "f-ds-wide")
           ("cards" "inkling" "f-ink-cards") ("cards" "qwen4" "f-qw-cards") ("cards" "looped" "f-lq-cards") ("cards" "deepseek" "f-ds-cards")))
  (:id "f-ink-load" :type :task :title "Inkling loads, matches inky" :state :todo)
  (:id "f-ink-lane" :type :task :title "Inkling one lane" :state :todo)
  (:id "f-ink-wide" :type :task :title "Inkling wide" :state :todo)
  (:id "f-ink-cards" :type :task :title "Inkling scored" :state :todo)
  (:id "f-qw-load" :type :task :title "Qwen4 loads, matches reference" :state :todo
   :note "Reference: the Apache-2.0 weights; the MIT llama.cpp implementation is a readable reference. Gated DeltaNet, QSA sparse attention, hyper-connections, n-gram table, MTP layer (docs/research/qwen4-feasibility.md).")
  (:id "f-qw-lane" :type :task :title "Qwen4 one lane" :state :todo)
  (:id "f-qw-wide" :type :task :title "Qwen4 wide" :state :todo)
  (:id "f-qw-cards" :type :task :title "Qwen4 scored" :state :todo)
  (:id "f-lq-load" :type :task :title "Looped-Qwen4 loads, matches its MLX bundle" :state :todo
   :note "Built on the Qwen4 family plus the generic loop structure. MIT licence.")
  (:id "f-lq-lane" :type :task :title "Looped-Qwen4 one lane" :state :todo)
  (:id "f-lq-wide" :type :task :title "Looped-Qwen4 wide" :state :todo)
  (:id "f-lq-cards" :type :task :title "Looped-Qwen4 scored" :state :todo)
  (:id "f-ds-load" :type :task :title "DeepSeek Flash loads, matches seeker" :state :todo
   :note "Ported from seeker (Apache-2.0: keep its LICENSE and NOTICE). Streams experts from SSD on 128 GB; resident on 512 GB.")
  (:id "f-ds-lane" :type :task :title "DeepSeek Flash one lane" :state :todo)
  (:id "f-ds-wide" :type :task :title "DeepSeek Flash wide" :state :todo)
  (:id "f-ds-cards" :type :task :title "DeepSeek Flash scored" :state :todo)

  ; ---------------------------------------------------------------- the machines
  (:id "machines" :type :roadmap :title "Machines"
   :said "Our goal is 128G of memory and up. Nothing below. (Glenn Fiedler, 2026-12-05)"
   :rows (("profile" "A measured machine profile: memory, bandwidth, GPU cores, tensor units")
          ("best" "The best model for correct cards per hour on this machine, chosen by a scored run"))
   :columns (("mbp" "MacBook Pro M5 Max, 128 GB") ("ultra" "Mac Studio M5 Ultra, 512 GB"))
   :cells (("profile" "mbp" "m-mbp-profile") ("profile" "ultra" "m-ultra-profile")
           ("best" "mbp" "m-mbp-best") ("best" "ultra" "m-ultra-best")))
  (:id "m-mbp-profile" :type :task :title "MacBook Pro profile" :state :todo)
  (:id "m-ultra-profile" :type :task :title "M5 Ultra profile" :state :todo
   :scope "Eventually, when the machine exists: a second specific target tuned as hard as the MacBook, never a portability goal."
   :note "When the machine arrives.")
  (:id "m-mbp-best" :type :task :title "Best model on the MacBook" :state :todo)
  (:id "m-ultra-best" :type :task :title "Best model on the M5 Ultra" :state :todo
   :note "512 GB opens the large MoEs the survey set aside at 128 GB (GLM-5.3-Flash, MiMo-V2.6-Flash and others) at quality quants; resurvey them for this machine.")

  ; ---------------------------------------------------------------- later
  (:id "later" :type :roadmap :title "Later"
   :rows (("ultra-survey" "Survey the models that fit only in 512 GB at quality quants" :later t)
          ("fold" "inky folds into tachikoma as its Inkling family" :later t))
   :columns (("done" "done"))
   :cells (("ultra-survey" "done" "t-ultra-survey") ("fold" "done" "t-fold")))
  (:id "t-ultra-survey" :type :task :title "512 GB model survey" :state :todo)
  (:id "t-fold" :type :task :title "inky folds into tachikoma" :state :todo
   :note "The timing is Glenn's.")))
