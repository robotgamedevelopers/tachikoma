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
  (:id "t-survey" :type :task :title "Model survey" :state :done
   :evidence ("docs/research/tachikoma-model-survey.md"))
  (:id "t-exp1" :type :task :title "llama.cpp serving Qwen4 on sprint cards" :state :todo)
  (:id "t-seeker" :type :task :title "DeepSeek Flash on a 128 GB M5 via Chad's seeker" :state :todo
   :said "in particular for tachikoma, Chad has his own version of DeepSeek Flash for 128G M5 hardware here: https://github.com/chadlyb/seeker And he is happy to share with us. Please add this to the roadmap. (Glenn Fiedler, 2026-12-04)"
   :links ("https://github.com/chadlyb/seeker")
   :what "seeker runs DeepSeek V4.1 Flash (the 1017 weights) on a 128 GB M5 Max by keeping the dense part resident and streaming routed experts from the internal SSD into a 90 to 95 GiB expert cache, from a lossless-FP4-expert build of 398 GiB on disk. It has two engines behind one OpenAI-compatible server (dsserve): dsnative, Chad's own engine (about 11,300 lines of C, Objective-C and Metal), and the DeepInfer-Mac reference runtime (Python on MLX) with his speed patches. Its README at ff42a9f reports, for dsnative on the M5 Max: 19.5 tok/s decode in a real agent session (21.4 with a second-drive mirror), 96 tok/s prefill, a recorded agent session in 386 s against 673 s for the reference runtime, and 17 of 20 on SWE-20."
   :why "A second model family beyond Inkling, sized for the 128 GB M5 MacBook. DeepSeek 4.2 Flash did well on our card trials: 68 passed, 2 failed, 3 timed out. seeker targets V4.1 Flash, so the card numbers are for a different revision."
   :next ("Check free disk on the M5 MacBook first: the build is about 400 GiB"
          "Run seeker as-is on the M5 MacBook and measure decode tok/s and correct sprint cards per hour against inky"
          "Then decide whether tachikoma ports it or wraps it")
   :licence "Apache-2.0, since seeker commit ff42a9f01ece (license under Apache-2.0), which added LICENSE and NOTICE. Chad: It's based on an apache 2.0 base, so I'm just keeping it apache. ... Most of the new stuff is tests and some tweaks to the quants... so honestly the value is probably mostly the (few days of) research. Apache-2.0 code may come into tachikoma (AGPL-3.0): keep seeker's LICENSE and NOTICE with any code taken, and credit Chad Barb (seeker) and Haorui Li (DeepInfer-Mac). deploy.sh copies part of DeepInfer-Mac that is not in the seeker repo; take that from DeepInfer-Mac itself under its own licence.")
  (:id "later" :type :roadmap :title "Later"
   :rows (("seam" "Model-family engine seam" :later t))
   :columns (("done" "done"))
   :cells (("seam" "done" "t-seam")))
  (:id "t-seam" :type :task :title "Model-family engine seam" :state :todo)))
