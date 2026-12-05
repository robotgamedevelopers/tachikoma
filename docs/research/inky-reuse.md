# What tachikoma takes from inky

A map of inky's Rust engine, marking what tachikoma can reuse as is and what needs a per-model-family seam. Dated 2026-12-05. Read from a fresh clone of inky `main` at `e33d99b` (inky-engine **v3.0.2**, Rust + Metal, GPL-3.0-or-later; about 105K lines in `src/`). inky is **not** a llama.cpp fork. It reads GGUF files itself (`src/gguf.rs`), and llama.cpp appears only as a reference (`tools/ref_logits.cpp`). Line counts are from `wc -l`. This note does not repeat `tachikoma/docs/research/qwen4-feasibility.md` §5, which lists the new Qwen4 kernels (GDN, QSA, hyper-connections, n-gram table, MTP); it covers inky's side.

Tags: **G** = generic, take as is. **S** = generic but needs a per-family hook at the seam. **I** = Inkling-specific; it stays inside the Inkling family module.

## 1. Loop machinery

| Piece | Where | Tag | Notes |
|---|---|---|---|
| Loop structure | `src/engine.rs:20-37` (14,337 lines) | **I, hard-coded** | `pub const` compile-time constants: `E=2304, NH=24, NKV=8, HD=128, NEXP=128, TOPK=8, FF=1152, N_PHYS=24, LOOP_START=6, LOOP_END=18 (exclusive, so layers 6..17), N_PASS=3`, and `N_SLOT = N_PHYS + (N_PASS-1)*(LOOP_END-LOOP_START) = 48` cache slots. Nothing is read from config. |
| Loop check at load | `src/engine/model.rs:365-372` (`prepare_model`) | I | Requires `general.architecture == "inkling2_loop"`. The GGUF's `loop.start/end/count` must *equal* the constants. The GGUF already carries them, so the seam can read them instead. |
| Pass walk | `engine.rs` about lines 6834, 9313/9338 and 12670; slot map `slot_of` at about 3150 | I | The prelude → N_PASS × core → coda walk is written out three times (decode, prefill, mixed). It must become one walk driven by a `LoopSpec {start, end, passes}`. |
| Cache geometry from the loop | `src/blocks.rs` (5,706): `WINDOW_PASSES=40`, `FULL_PASSES=8` (asserted equal to `N_SLOT`), `BLOCK=6` | I | Inkling's sliding window plus a full-attention layer every 6th. |
| Loop controller | `LoopW` in `src/engine/model.rs:93` (`msg_query`, down/gain/forget for q, k, v, ffn; `CTRL_RANK=64`); kernels `k_ctrl_apply`, `k_ctrl_apply_b`, `k_ctrl_gf` in `src/kernels.metal` | I (shape), S (idea) | A rank-64 cross-pass controller per looped layer. It is the nearest analogue to Looped-Qwen4's rank-128 `HCWorkspaceEntry` and `HCCrossPassMixers` (L15/19/23/27). The idea carries over; the tensors and kernels do not. |
| LoopCD | `set_loopcd_omega` at `engine.rs:4588`; per-lane ω from config at `src/serve.rs:78`; weak-pass logits `lg_weak` (`reserve_loopcd_weak`); kernel `k_loopcd_blend` (about `engine.rs:8604`); tests in `src/loopcd_tests.rs` | **S** | Per-lane ω in 0..4. It is model-agnostic except that it assumes `N_PASS`. Note that inky blends **logits** of a weak pass, while sushi and Looped-Qwen4 use "LoopCD-Hidden", an extrapolation on the **hidden state** at the final pass. Both belong behind one `LoopCd` trait. |
| LoRA-per-visit | `src/lora.rs` (775), `src/lora.metal` (92); `lora_apply(.., ip, ..)` at `engine.rs:6695` | S | **Does not exist.** The LoRA is keyed by the physical layer `ip`, so all three visits share one adapter. Per-visit LoRA needs the slot (visit) as the key. Looped-Qwen4 v1.0 has **zero** layer LoRAs, so it does not need this yet. The tensor-name map is Inkling's q/k/v/o. |

**Verdict:** the loop is entirely hard-coded to Inkling. The seam needs a `LoopSpec` read from the model (`start`, `end`, `passes`, mixer layers, controller kind) plus a per-slot key for LoRA and controller weights. Further looped models cannot be added today without removing those hard-codes.

## 2. Wide serving: take nearly all of it

| Piece | Where | Tag |
|---|---|---|
| HTTP (OpenAI `/v1/chat/completions`, Anthropic `/v1/messages` and `count_tokens`, `/v1/models`, `/health`, `/metrics`) | `src/serve.rs` (31,318; routes at about 6585) | S: `Specials` (serve.rs:175) holds Inkling's role and channel token ids |
| Anthropic translation | `src/serve/messages.rs` (248) | G |
| Prompt template, tool-call parse, think cap | `src/serve/prompt.rs` (288), `src/serve/reply.rs` (811), `src/serve/think_cap.rs` (210) | I: per-family template and parser. Qwen4 uses im_start, a `tool` role and XML tool calls. |
| Lane pool, scheduler, admission, fairness, 429 back-pressure | `src/scheduler.rs` (3,190: `Scheduler`, `LaneSlot`, `ServeStepPlanner`, prefill share 60%), `src/scheduler/verify.rs` (665), `src/fairness.rs` (794), `src/cache_scheduler.rs` (3,116), `src/step.rs`, `src/timing.rs`, `src/live.rs`, `src/checkpoint.rs` | **G** |
| TLA+ models of pool, scheduler and cache, plus trace gates | `specs/`, `scripts/check-*-traces.sh` | G (spec), S (the configs encode the 3- and 4-pass geometry) |
| KV block pool and stitching | `src/blocks.rs` (64-token blocks, Window and Full pools, `KVB_FP16/KVB_KV8/KVB_KV4`), `src/serve/block_cache.rs` (13,208), `src/blockbook.rs`, `src/poolgate.rs` (2,491) | S: the pool logic is generic, the geometry is per-family. The WHT-KV4 path asserts `HD==128`; Qwen4's QSA has `HD=256`. |
| Prefix tree and SSD spill | `src/prefix.rs` (1,909), `src/spill.rs` (1,591), `src/spill/store.rs`, `src/spill/writer.rs` | **G** (the payload changes: Qwen4 start points carry about 64 MB of GDN state, against 3.66 MiB for Inkling) |
| `.ikv` cartridges | `src/ikv.rs` (2,636) | I (relies on the zero-RoPE full layers) |
| Recurrent per-slot state | `NCH`, `CS_STRIDE` (conv rows) | I: becomes a per-family state block, the fp32 GDN state for Qwen4 |
| Prefill chunking | `INK_CHUNK` (32 to 4096, `prefill_chunk_for` in `src/engine/model.rs`); `src/engine/sparse_prefill.rs` (586) | G |
| Per-machine profiles | `tunings/{m5-max-128gb,m5-pro-64gb,m3-ultra-192gb,m3-ultra-512gb}.tuning`, `src/tuning.rs` (177; `wired_limit_mb`, `lane_margin_gib`, `default_lanes`), `src/memd.rs` (1,719, wired limit) | **G**. Add an M5 Ultra 512 GB profile; drop the 64 GB one for tachikoma, since nothing below 128 GB is a target. |
| Tokenizer | `src/tokenizer.rs` (973), byte-level BPE from the GGUF, o200k pre-tokenizer | S: Qwen needs its own pre-tokenizer regex |
| Tool grammar | `src/json_grammar.rs` (3,583), a JSON pushdown mask | G (Qwen4 emits XML calls, so it needs an XML twin) |
| Sampler | `src/sampler.rs` (1,740): softcap → top-k → temp → top-p | G/S: the softcap is Inkling's |
| Speculative verify and drafters | `src/verify.rs` (733), `src/dspark.rs` (702; dflash and `inkserve.mtp` `mtp.0..2.*`), `src/prompt_lookup.rs` (835, off by default) | S: the natural home for Qwen4's MTP layer. GDN rollback is new. |
| Records | `src/record.rs` (2,548, schema v2 per `docs/RECORD-FORMAT.md`), `src/session.rs` (1,150) | G |

## 3. Metal kernels and quantisation

- **Kernel files:** `src/kernels.metal` (4,538), `src/prefill.metal` (4,879), `src/lora.metal`, `src/bench_kernels.metal` (503); the wrapper is `src/metal.rs` (458, G). Fast-path gates are in `src/engine/fast_paths.rs` (1,515) and `src/engine/switches.rs` (261).
  - **G:** `k_gemm*`, `k_mv*`, `k_topk*`, `k_argmax*`, `k_gumbel`, `k_embed*`, copy and zero. The MoE GEMM tiling (`k_moe_*`) is S: retile it for Qwen's 256 experts, top-8 and intermediate size 512.
  - **I:** `k_attn*` and `k_attn_tc_*` (relative bias, sinks, sliding window), `k_kvprep*` (conv), `k_mix*`/`k_postconv*`/`k_state_*` (attention-residual mixing), `k_ctrl_*`, and the sparse-sketch kernels (`k_score_full_sketch_*`, `k_attn_sparse_dec`).
- **Quantisation policy:** there is no runtime quant choice.
  - `src/engine/model.rs` `qw(...)` whitelists the tensor types per role: embedding Q4_K or Q8_0; head (`output.weight`) Q6_K, Q8_0, Q4_K and others; attention Q4_K or Q8_0; experts NV4, MX8 and others.
  - The 8-bit attention and embedding plus the Q6_K head (Chad Barb's layout, chosen for quality over speed) are chosen **offline** by `tools/inkconvert/main.go` (645) with its `-q8-tensors` and `-q6-tensors` regexes, using `q6k.go` and `quant.go`. That tool is I in its tensor names but its approach is S; it becomes a per-family recipe.
  - **KV8** is a runtime flag (`--kv8` / `--kv4` / `--exact`, `src/main.rs:883-986`) and is G as a concept.
- **GGUF loader:** `src/gguf.rs` (970), a zero-copy mmap reader, G. The ggml-org and Unsloth Qwen4 GGUFs could load through it; the n-gram table ships as a second GGUF split.

## 4. Replay and bench tooling (all G unless marked)

- `tools/replay` (Go: `replay.go` 969, `linked.go`, `knee.go`, `memory.go`, `cmd/cardproxy`): lane sweeps and the knee, linked replay, and per-run recording gateways.
- `tools/load` and `tools/xsim`.
- `tools/quality` (`runner.go`, `verify.go`; cards in `tests/quality/cards.jsonl`): quality replay.
- `tools/bestofn`, `tools/reusereport`, `tools/runnertrust`.
- `tests/fleet_gate.sh` and `tests/fleetcheck`: the live multi-turn card gate in bwrap.
- `tools/ref_logits.cpp`: S, the llama.cpp reference-logits harness.
- Docs: `docs/LANE-SWEEP.md`, `LINKED-REPLAY.md`, `QUALITY-REPLAY.md`, `FLEET-SPRINT.md`, `RECORD-FORMAT.md`, `TRACE-FORMAT.md`.
- The scored cards-per-hour run itself is not in inky. It is a separate sprint-bench plus an OpenCode harness.

## What the model-family seam must change, in order

1. **`ModelSpec` and `LoopSpec` in place of `engine.rs:20-37`.** Read them from the GGUF. Give layer kinds per layer (Inkling: SWA/full attention + MoE; Qwen4: GDN | QSA + MoE + 4-stream hyper-connections) and the loop range, pass count, controller kind and mixer layers. Merge the three pass walks into one.
2. **Weights:** `PreparedModel::prepare_model` (`src/engine/model.rs` about lines 360-480) becomes per-family loaders (`Layer` and `LoopW` variants). Qwen4 adds MTP (through `dspark.rs`) and an mmapped CPU-side n-gram table.
3. **Cache layout:** the `blocks.rs` geometry constants, `slot_kind`, and `NCH`/`CS_STRIDE` (to a per-family recurrent-state block; for Qwen4, the fp32 GDN state plus an indexer block cache); `ikv.rs`; and new TLA+ instances in `specs/`.
4. **Kernels:** keep GEMM, MV, MoE-GEMM and sampling. Add GDN, QSA, hyper-connections and the Looped-Qwen mixers (OP1 `HCWorkspaceEntry` and OP2 `HCCrossPassMixer` with `delta_rms_match`; sushi's `src/tensor/loop_ops.zig` is the reference, MIT/Apache).
5. **Text:** pre-tokenizer in `tokenizer.rs`; `Specials`, `serve/prompt.rs`, `serve/reply.rs` (XML tool calls) and `think_cap.rs` per family; softcap optional in `sampler.rs`.
6. **LoRA and LoopCD:** key adapters by visit slot, not physical layer; let LoopCD be logit-blend (inky) or hidden-state (LoopCD-Hidden), parameterised by pass count.

Licences: inky is GPL-3.0-or-later, so it can come into AGPL-3.0 tachikoma under §13. sushi (MIT + Apache-2.0) and the Looped-Qwen4 adapter (MIT) can come in too, with their notices kept.
