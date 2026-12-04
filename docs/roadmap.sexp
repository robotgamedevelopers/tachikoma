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
          ("exp1" "First experiment: stock llama.cpp serving Qwen4, scored on sprint cards against inky's 8.00 correct cards/h"))
   :columns (("done" "done"))
   :cells (("feasibility" "done" "t-feasibility") ("survey" "done" "t-survey") ("exp1" "done" "t-exp1")))
  (:id "t-feasibility" :type :task :title "Qwen4 feasibility study" :state :done
   :evidence ("docs/research/qwen4-feasibility.md"))
  (:id "t-survey" :type :task :title "Model survey" :state :doing)
  (:id "t-exp1" :type :task :title "llama.cpp serving Qwen4 on sprint cards" :state :todo)
  (:id "later" :type :roadmap :title "Later"
   :rows (("seam" "Model-family engine seam" :later t))
   :columns (("done" "done"))
   :cells (("seam" "done" "t-seam")))
  (:id "t-seam" :type :task :title "Model-family engine seam" :state :todo)))
