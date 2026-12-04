; docs/roadmap.sexp: the data the tables in ROADMAP.md are generated from (nova-roadmap render).
(:schema 1
 :root "goal"
 :page (:roadmaps ("v010" "later"))
 :nodes
 ((:id "goal" :type :work-set :children ("v010" "later"))
  (:id "v010" :type :roadmap :title "v0.1.0 research"
   :said "And beyond inkling models, we have tachikoma v0.1.0, we can start research on qwen and anything else we want to run there. (Glenn Fiedler, 2026-12-04)"
   :rows (("feasibility" "Qwen4-35B-A3B feasibility study")
          ("survey" "Model survey")
          ("exp1" "First experiment: stock llama.cpp serving Qwen4, scored on sprint cards against inky's 8.00 correct cards/h")
          ("seeker" "DeepSeek Flash on a 128 GB M5 via Chad's seeker"))
   :columns (("done" "done"))
   :cells (("feasibility" "done" "t-feasibility") ("survey" "done" "t-survey") ("exp1" "done" "t-exp1")
           ("seeker" "done" "t-seeker")))
  (:id "t-feasibility" :type :task :title "Qwen4 feasibility study" :state :done
   :evidence ("docs/research/qwen4-feasibility.md"))
  (:id "t-survey" :type :task :title "Model survey" :state :doing)
  (:id "t-exp1" :type :task :title "llama.cpp serving Qwen4 on sprint cards" :state :todo)
  (:id "t-seeker" :type :task :title "DeepSeek Flash on a 128 GB M5 via Chad's seeker" :state :todo
   :said "in particular for tachikoma, Chad has his own version of DeepSeek Flash for 128G M5 hardware here: https://github.com/chadlyb/seeker And he is happy to share with us. Please add this to the roadmap. (Glenn Fiedler, 2026-12-04)"
   :links ("https://github.com/chadlyb/seeker")
   :what "seeker runs DeepSeek V4.1 Flash (the 1017 weights) on a 128 GB M5 Max by keeping the dense part resident and streaming routed experts from the internal SSD into a large LRU cache. It is Python on MLX (Metal GPU), built on the Apache-2.0 DeepInfer-Mac runtime, with a lossless-FP4-expert build of 398 GiB on disk; its README reports 8 to 11 tok/s decode, 9.9 tok/s at a 90 GiB cache, about 2 minutes to first token at 32K, and 17 of 20 on SWE-20."
   :why "A second model family beyond Inkling, sized for the 128 GB M5 MacBook. DeepSeek 4.2 Flash did well on our card trials: 68 passed, 2 failed, 3 timed out. seeker targets V4.1 Flash, so the card numbers are for a different revision."
   :next ("Run seeker as-is on the M5 MacBook and measure decode tok/s and correct sprint cards per hour against inky"
          "Then decide whether tachikoma ports it or wraps it")
   :licence "seeker has no licence file (its NOTICE credits DeepInfer-Mac, Apache-2.0). Chad is happy to share, but before any seeker code is copied into tachikoma (AGPL-3.0) we need a licence from him that is AGPL-compatible: MIT, BSD, Apache-2.0, GPL-3.0 or AGPL-3.0. Glenn or Rowan to ask Chad; until then, research and measurement only.")
  (:id "later" :type :roadmap :title "Later"
   :rows (("seam" "Model-family engine seam" :later t))
   :columns (("done" "done"))
   :cells (("seam" "done" "t-seam")))
  (:id "t-seam" :type :task :title "Model-family engine seam" :state :todo)))
