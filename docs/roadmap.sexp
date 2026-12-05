; docs/roadmap.sexp: the data the tables in ROADMAP.md are generated from (nova-roadmap render).
(:schema 1
 :root "goal"
 :page (:roadmaps ("v010" "foundation" "inkling-native" "seam" "families" "machines" "later"))
 :nodes
 ((:id "goal" :type :work-set :children ("v010" "foundation" "inkling-native" "seam" "families" "machines" "later")
   :said ("The goal is to get the best local models we can run wide (where appropriate) on our M5 macbook pro, and eventually, M5 ultra studio m5 m 512GB (Glenn Fiedler, 2026-12-05)"
          "We target this. Our goal is 128G of memory and up. Nothing below. We don't care. (Glenn Fiedler, 2026-12-05)"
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
  (:id "t-looped" :type :task :title "Looped-Qwen4-35B-A3B research" :state :doing
   :links ("https://blog.tiltastech.com/projects/looped-qwen4-35b-recurrent-depth/")
   :what "Which layers loop and how many times, any controller or halting, per-visit adapters, how KV behaves across passes, the MoE and attention shape; weights and KV per lane at each quant; lanes x context that fit 128 GB and 512 GB; bandwidth-bound decode estimates. MIT licence, ships an MLX bundle."
   :why "A looped model like Inkling, on the Qwen4 backbone that the survey ranked first; what inky learned about loops (LoopCD, LoRA-per-visit, the controller) should carry over."
   :next ("docs/research/looped-qwen4.md"))
  (:id "t-seeker" :type :task :title "DeepSeek Flash on a 128 GB M5 via Chad's seeker" :state :doing
   :said "in particular for tachikoma, Chad has his own version of DeepSeek Flash for 128G M5 hardware here: https://github.com/chadlyb/seeker And he is happy to share with us. Please add this to the roadmap. (Glenn Fiedler, 2026-12-04)"
   :links ("https://github.com/chadlyb/seeker")
   :what "seeker runs DeepSeek V4.1 Flash (the 1017 weights) on a 128 GB M5 Max by keeping the dense part resident and streaming routed experts from the internal SSD into a 90 to 95 GiB expert cache, from a lossless-FP4-expert build of 398 GiB on disk. It has two engines behind one OpenAI-compatible server (dsserve): dsnative, Chad's own engine (about 11,300 lines of C, Objective-C and Metal), and the DeepInfer-Mac reference runtime (Python on MLX) with his speed patches. Its README at ff42a9f reports, for dsnative on the M5 Max: 19.5 tok/s decode in a real agent session (21.4 with a second-drive mirror), 96 tok/s prefill, a recorded agent session in 386 s against 673 s for the reference runtime, and 17 of 20 on SWE-20."
   :why "A second model family beyond Inkling, sized for the 128 GB M5 MacBook, and resident without streaming on a 512 GB M5 Ultra. DeepSeek 4.2 Flash did well on our card trials: 68 passed, 2 failed, 3 timed out. seeker targets V4.1 Flash, so the card numbers are for a different revision."
   :next ("docs/research/seeker.md: the kernels, the expert cache and SSD streaming, what limits width"
          "Run seeker as-is on the M5 MacBook as the reference: decode tok/s and correct sprint cards per hour (check free disk first: the build is about 400 GiB)"
          "Port its techniques into tachikoma's Rust engine (seam: expert streaming)")
   :licence "Apache-2.0, since seeker commit ff42a9f01ece (license under Apache-2.0), which added LICENSE and NOTICE. Chad: It's based on an apache 2.0 base, so I'm just keeping it apache. ... Most of the new stuff is tests and some tweaks to the quants... so honestly the value is probably mostly the (few days of) research. Apache-2.0 code may come into tachikoma (AGPL-3.0): keep seeker's LICENSE and NOTICE with any code taken, and credit Chad Barb (seeker) and Haorui Li (DeepInfer-Mac). deploy.sh copies part of DeepInfer-Mac that is not in the seeker repo; take that from DeepInfer-Mac itself under its own licence.")
  (:id "t-reuse" :type :task :title "Map of inky's Rust engine for tachikoma" :state :doing
   :what "From inky main (inky-engine, Rust and hand-fused Metal): the loop machinery, the lane and KV pools, the scheduler, prefill chunking, per-machine tunings, the Metal kernels and quant choices, the replay and bench tools, the TLA+ specs; each marked generic or Inkling-specific, and what a model-family seam changes."
   :next ("docs/research/inky-reuse.md"))
  (:id "t-exp1" :type :task :title "Looped-Qwen4 against stock Qwen4 on sprint cards" :state :doing
   :what "The first real measurement. Both arms at temperature 1, same serving stack and quant class, same lanes, cards, sampling and harness limits; passed, failed and timed out reported apart. Until tachikoma serves Qwen4 the arms run on an existing runtime (MLX for the looped bundle), named as such. Inky's 8.00 correct cards/h at 24 lanes is the bar beside them."
   :next ("docs/research/measurement-plan.md: the runbook"
          "Weights staged on the Studio's disk, then copied to the MacBook when it is free; AC power checked across the run"))

  ; ---------------------------------------------------------------- the foundation: inky's Rust engine
  (:id "foundation" :type :roadmap :title "Foundation: inky's Rust engine"
   :rows (("base" "tachikoma starts from inky-engine's Rust and Metal source, with inky's history and licence notices kept")
          ("ci" "Per-PR CI: unit and smoke tests, about a minute; GPU, functional and TLA+ checks nightly")
          ("inkling" "Serves Inkling 2 Mini bit-identical to inky in exact mode")
          ("tla" "inky's TLA+ models of the lane pool, KV pool and scheduler carried over, trace-checked in CI")
          ("score" "Inkling scored on sprint cards at inky's correct cards per hour, on the M5 MacBook"))
   :columns (("done" "done"))
   :cells (("base" "done" "t-base") ("ci" "done" "t-ci") ("inkling" "done" "t-inkling")
           ("tla" "done" "t-tla") ("score" "done" "t-score")))
  (:id "t-base" :type :task :title "tachikoma from inky-engine" :state :todo
   :note "inky stays the Inkling engine and keeps shipping v3.0.x; tachikoma takes its source as the base. Licence: inky is GPL-3.0-or-later, tachikoma AGPL-3.0; GPL-3.0 section 13 allows the combination; notices kept.")
  (:id "t-ci" :type :task :title "tachikoma per-PR CI" :state :todo)
  (:id "t-inkling" :type :task :title "Inkling 2 Mini bit-identical to inky" :state :todo)
  (:id "t-tla" :type :task :title "TLA+ models carried and trace-checked" :state :todo)
  (:id "t-score" :type :task :title "Inkling at inky's correct cards per hour" :state :todo)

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
   :links ("https://github.com/robotgamedevelopers/inky/blob/main/docs/research/inkling-precision.md"
           "https://github.com/robotgamedevelopers/inky/tree/rowan/native-experts-measure")
   :note "From inky t-v4-native-experts. Measured on inky's branch rowan/native-experts-measure (never merged): KL against the shipped-precision reference under 0.001 (v3's requantized experts 0.2-0.58), 0.47 GiB smaller. Needs four specialised decode kernels (NV4 and MX8, gate/up and down); the stopgap generic path is 5% slower at 24 lanes; the expected win with proper kernels is about 4-5% (8% fewer expert bytes). Prefill already has native kernels. Supersedes inky's t-later-native-experts.")
  (:id "t-tc-attn-dec" :type :task :title "Tensor-core decode attention on by default" :state :todo
   :links ("https://github.com/robotgamedevelopers/inky/pull/268")
   :note "From inky t-v4-tc-attn-dec. +15% tok/s on the M5 Max. Not bit-identical, so inky v3.0.x keeps it opt-in (INK_TC_ATTN_DEC, since v3.0.2); on by default here.")
  (:id "t-kv-cache" :type :task :title "A better KV cache for Inkling" :state :todo
   :note "From inky t-v4-kv-cache. Past about 512 tokens the 8-bit KV cache is the main source of drift (KL about 0.4, the same as v3's expert error, and the two do not add up; rowan/native-experts-measure, ref-kv8 vs ref-exact), so any gain in passed cards must come from it. Options: higher precision where it matters, or a better quantization scheme. The cost is memory (lanes or context); keep it only if correct cards per hour pays. Ties to the seam's KV formats row.")
  (:id "t-inkling-native-scored" :type :task :title "Inkling native precision judged by one scored run" :state :todo
   :note "From inky t-v4-scored-run. Build it as one target; one scored run on correct cards per hour decides; a quick KL check per piece on the way in; no permutation sweeps; pieces are tested individually only if the scored run loses.")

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
          ("profile" "Serving settings derived from the measured machine: lanes, KV pool, context per lane, prefill chunking, kernel choice"))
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
  (:id "t-profile" :type :task :title "Per-machine serving profiles" :state :todo)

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
