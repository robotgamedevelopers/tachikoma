# Looped-Qwen4-35B-A3B: findings for tachikoma

A research note on Looped-Qwen4-35B-A3B (a looped build of Qwen4-35B-A3B): which layers loop, how state behaves across passes, and what fits in memory. Dated 2026-12-05, from public pages only; no weights were downloaded.
Estimates are paper arithmetic, not M5 measurements. Everything marked **estimate** is arithmetic on published shapes.
All quality numbers are the author's own and self-reported. Nobody has replicated them.

## Sources read

- Blog post (Jason Titus, 2026-12-04): https://blog.tiltastech.com/projects/looped-qwen4-35b-recurrent-depth/
- Looped model card: https://huggingface.co/sliderforthewin/Looped-Qwen4-35B-A3B (MIT)
- MLX sidecar meta: `mlx/default_t3/loop_adapter_mlx.json` in that repo, read verbatim
- Base config: https://huggingface.co/Qwen/Qwen4-35B-A3B/raw/main/config.json, read verbatim (cited below as `cfg.text_config.*`)
- Base card: https://huggingface.co/Qwen/Qwen4-35B-A3B
- sushi spec: https://github.com/jasontitus/loopedqwen-next/blob/main/docs/SUSHI_QWEN4_35B.md
- Engine playbook: https://github.com/jasontitus/loopedqwen/blob/main/docs/QWEN4_ENGINE_OPTIMIZATIONS.md
- vLLM model code: `jasontitus/loopedqwen/vllm_looped_qwen38/vllm_looped_qwen38/modeling_looped_qwen4_exp.py`
- MLX quant list: https://huggingface.co/models?other=base_model:quantized:Qwen/Qwen4-35B-A3B
- M5 Max bandwidth: Apple newsroom (https://www.apple.com/newsroom/2026/03/apple-debuts-m5-pro-and-m5-max-to-supercharge-the-most-demanding-pro-workflows/), Apple support spec (https://support.apple.com/126319), Notebookcheck review (https://www.notebookcheck.net/M5-Max-with-inconsistent-performance-and-throttling-issues-Apple-MacBook-Pro-14-Review.1246064.0.html)

Caveat on method: prose pages were read through a summariser, so they are paraphrase. The two JSON files were read verbatim. Code facts come from quotes of `modeling_looped_qwen4_exp.py`. The vLLM base classes and the MLX/sushi loader source were not read.

## 1. Loop structure

**Important: this is not a separately trained model.** The base Qwen4-35B-A3B is frozen. The "looped model" is a 22.8–24.5 MB BF16 sidecar of bridge modules loaded on top of the stock base weights. You need the base weights in any format the runtime accepts, plus the sidecar.

| Item | Value | Source |
|---|---|---|
| Total layers | 40 | `cfg.text_config.num_hidden_layers` |
| Prelude (runs once) | L0–11, including the PLE n-gram lookup at L2 | `loop_adapter_mlx.json core_start: 12`; `cfg.ple_layer_ids: [2]` |
| Core (loops) | L12–27, 16 layers = 4 macro-blocks of 3 GDN + 1 QSA | `json core_start 12, core_end 28`; `cfg.layer_types` |
| Coda (runs once) | L28–39 | inferred from `core_end: 28`; model card |
| Passes T | fixed at serve time; trained T=3 (`max_trained_passes: 3`); T=2 bundle also shipped | `json num_passes: 3`; card |
| Effective depth | 40 + 2×16 = **72 layer-visits at T=3**, 56 at T=2 | playbook "56L/72L"; code builds 2×16 shells |
| Controller / halting | **None.** No adaptive exit. T is a constant. | blog, card, code |
| Entry bridge | `HCWorkspaceEntry`, rank 128, `s_hat_mode: rms_match`. Blends the core exit (L27) back into the L12 input for passes ≥ 1. | card; `json s_hat_mode` |
| Cross-pass mixers | `HCCrossPassMixer` at L15, 19, 23, 27 (the QSA layers), rank 128, `mixer_source: core_exit`. v4 math: `(1+tanh(δκ))·x + tanh(γ)·rms_match(acc)` | `json mixer_layers`; sushi spec |
| `delta_rms_match` | true in `mlx/`; absent in `sushi/` bundles (sushi needs about a 25-line patch for v4 parity) | json; sushi spec |
| Per-pass adapters | Layer LoRAs in core and coda are all zero and stripped (342 pairs). `gate_lora_rank: 16` gives a per-pass **router-gate LoRA** in the code (`_plan_qwen4_layer_loras` wraps `mlp.gate` on each pass shell). `coda_lora_layers: 0`. Whether the shipped router LoRAs are nonzero is not stated. The mlx bundle has 54 tensors, sushi t3 has 22. | json; card; code |
| LoopCD-Hidden | Optional contrast on the final core state against pass 0, `omega` 0.15. Default is off (`loop_cd_omega: 0.0`). | json; card |
| Positions | The same `positions` are used for every pass. There is no per-pass offset. | code |
| Weights across passes | Extra passes are separate module "shells" that share weight tensors with the base layer by reference. Routed experts are shared too. | code |
| **KV / recurrent state across passes** | **Per pass.** Each shell has its own `self_attn`, `linear_attn` and `indexer` under a distinct prefix (`loop_pass_b.layers.N`). The code docstring says they own "their own KV / raw_key / compressed_key cache prefixes". The playbook's 12 KB/token (T=1) vs 20 KB/token (T=3) FP8 KV figure matches 10→18 QSA layer-visits exactly. Assumption: GDN conv/SSM state is also per pass. The prefix design implies it, and the recurrence is only correct that way, but I could not read the vLLM base class to confirm. | code; playbook |

### Base architecture (Qwen4-35B-A3B)

| Item | Value | Field |
|---|---|---|
| Hidden | 2048, with 4-stream HyperConnection residual (`hc_count 4`, low-rank 256) | `hidden_size`, `hc_count`, `hc_lowrank` |
| Layer mix | 30 Gated DeltaNet (linear) + 10 full "Qwen Sparse Attention" (QSA), every 4th layer | `layer_types`, `full_attention_interval: 4` |
| QSA | 16 Q heads, **2 KV heads**, head_dim 256, partial RoPE 0.25 (64 dims), mRoPE, theta 1e7, sigmoid output gate | `num_attention_heads`, `num_key_value_heads`, `head_dim`, `partial_rotary_factor`, `output_gate_type` |
| QSA indexer | 4 heads, 1 KV head, dim 128, compress 4, **budget 2048 tokens** attended per query | `indexer_*` |
| GDN | 16 QK heads, 32 V heads, head dims 128, conv kernel 4, SSM state **fp32** | `linear_*`, `mamba_ssm_dtype` |
| MoE | 256 experts, **top-8 routed + 1 shared**, expert FFN 512, shared FFN 512 | `num_experts`, `num_experts_per_tok`, `moe_intermediate_size`, `shared_expert_intermediate_size` |
| Params | 35B + **20B n-gram (PLE) table** + 2B MTP = 57B on disk, ~3B active | base card; `ngram_vocab_size_base 1e7 × ple_embed_dim 2048 = 20.5B` |
| Vocab | 248,320 | `vocab_size` |
| Context | 1,048,576 | `max_position_embeddings` |
| MTP | 1 hybrid layer (speculative draft head) | `mtp` |
| Vision | 27-layer ViT is in the checkpoint; `-text` MLX quants drop it | `vision_config` |

**Quantizations available.** Base weights are bf16. Hugging Face lists about 30 MLX quants: mlx-community 3/4/5/6/8-bit, `oQ{3..8}e-mtp`, `-text` variants, MXFP4/MXFP8, and Unsloth 4-bit. vLLM uses `Qwen4-35B-A3B-FP8`. The sidecar itself is BF16 only. **sushi accepts only its own STQ or BF16 packs. It rejects affine EXL3 and MXFP4** (sushi spec, `qwen4_cooler.zig:19-24`). The "MLX bundle" is a 24.5 MB `loop_adapter_mlx.safetensors` plus an 800-byte JSON. It is not a quantized model; the card's "209 MB MLX quantized artifact" is unexplained.

## 2. M5 memory estimate

### Weights

Total is 57B params, counting MTP and the PLE table. MLX affine quants are taken as bits + 0.5 bits per weight (group 64 with fp16 scale and bias). The 24.5 MB sidecar is ignored.

| Quant | Calculation | Weights |
|---|---|---|
| bf16 | 57 × 2 | **114 GB** (does not fit the MacBook with any KV) |
| 8-bit | 57 × 8.5/8 | **60.6 GB** |
| 6-bit | 57 × 6.5/8 | **46.3 GB** |
| 4-bit | 57 × 4.5/8 | **32.1 GB** |

The 20.5B-param PLE table is 36% of the bytes, but it is a gather of a few rows per token (<160 KB per step, playbook). It costs capacity, not bandwidth, so it is a good candidate for aggressive quantization.

### Per-lane state (estimate)

- **KV per token.** There are 10 QSA layers at T=1 and 10 + 2×4 = **18 at T=3**. Looping adds KV per pass. Each QSA layer stores K+V = 2 × 2 heads × 256 = 1024 elements, which is 2 KB in fp16 or 1 KB in fp8. The author measured 12 KB/token (T=1) and 20 KB/token (T=3) in fp8 including indexer keys. I use double that for fp16: **24 KB at T=1 and 40 KB at T=3**.
- **GDN recurrent state per lane** (fixed, independent of context). One layer is 32 heads × 128 × 128 × 4 B (fp32) = 2 MB. At T=1, 30 layers come to **63 MB**. At T=3, 30 + 2×12 = 54 layer-states come to **113 MB**. Conv state is negligible.

| Per lane, T=3 | 16K | 32K | 64K |
|---|---|---|---|
| fp16 KV + GDN | 0.66 + 0.11 = **0.77 GB** | 1.31 + 0.11 = **1.42 GB** | 2.62 + 0.11 = **2.73 GB** |
| fp8 KV + GDN | 0.33 + 0.11 = **0.44 GB** | **0.77 GB** | **1.42 GB** |
| T=1 fp16 (for comparison) | 0.46 GB | 0.85 GB | 1.64 GB |

### Lanes that fit (estimate, T=3)

Lanes = (usable − weights − 4 GB workspace) / per-lane. Usable is about 100 GB on the MacBook and about 450 GB on the Ultra.

| Machine / weights | KV | 16K | 32K | 64K |
|---|---|---|---|---|
| MacBook, 4-bit (32 GB) | fp16 | 83 | 45 | 23 |
| MacBook, 4-bit | fp8 | 145 | 83 | 45 |
| MacBook, 6-bit (46 GB) | fp16 | 64 | 35 | 18 |
| MacBook, 8-bit (61 GB) | fp16 | 45 | 24 | 12 |
| MacBook, 8-bit | fp8 | 79 | 45 | 24 |
| Ultra, bf16 (114 GB) | fp16 | 431 | 234 | 122 |
| Ultra, 8-bit | fp16 | 495 | 269 | 140 |

Memory is not the binding limit for this model. Bandwidth is (section 3).

## 3. M5 speed estimate

**Bandwidth.** The M5 Max with a 40-core GPU, the only 128 GB configuration, has **614 GB/s** (Apple newsroom and support spec; Notebookcheck confirms LPDDR5X-9600). The **M5 Ultra is projected at about 1,228 GB/s**, assuming it is two Max dies like M3 Ultra (819 = 2 × 409.6). Apple has not published this number.

**Active params per token (estimate, from config shapes):**

| Component | Size |
|---|---|
| Routed expert | 3 × 2048 × 512 = 3.15M; 8 routed + 1 shared = 28.3M per layer |
| GDN layer attention | about 33.6M |
| QSA layer attention | about 28.6M |
| LM head | 0.51B |
| HC | about 0.17B total |
| **T=1 total** | 1.13B MoE + 1.29B attention + 0.51 + 0.17 ≈ **3.1B** (matches "A3B") |
| Core pass (L12–27) | 0.45B MoE + 0.52B attention + 0.07B HC ≈ 1.04B |
| **T=3 total** | 3.1 + 2 × 1.04 ≈ **5.2B (×1.67)** |

Extra passes re-read the same core weights. About 0.3–0.6 GB per pass will not stay in the system-level cache. They may also route to different experts, because each pass has its own router LoRA.

**Assumptions** for the per-step byte model in the table:

- 4-bit weights at 0.5625 B/param.
- Distinct experts per layer-visit at batch B: D(B) = 256·(1 − (248/256)^B), so D = 8, 57, 102, 163, 222 at B = 1, 8, 16, 32, 64.
- Dense parts (attention, shared expert, HC, LM head) are read once per step: 1.18 GB at T=1, 1.90 GB at T=3.
- Routed experts: D × 70.8 MB at T=1 (40 visits), D × 127 MB at T=3 (72 visits).
- Per lane: GDN state is read and written in fp32 (126 MB at T=1, 226 MB at T=3).
- Per lane: sparse KV reads at 32K are 2048 budget tokens plus indexer keys over the whole context, about 62 MB at T=1 and 112 MB at T=3.
- Compute, launch overhead and prefill are not modelled. "Ceiling" is 100% of bandwidth. The practical figure assumes about 60%, a typical share for Apple MoE decode.

| Lanes B | T=1 GB/step | T=1 ceiling tok/s | T=3 GB/step | T=3 ceiling tok/s | T=3 practical (~60%) | T=3 Ultra (projection) |
|---|---|---|---|---|---|---|
| 1 | 1.94 | 317 | 3.26 | 188 | ~115 | ~230 |
| 8 | 6.74 | 729 | 11.9 | 412 | ~250 | ~500 |
| 16 | 11.4 | 861 | 20.3 | 484 | ~290 | ~580 |
| 32 | 18.7 | 1,048 | 33.5 | 587 | ~350 | ~700 |
| 64 | 28.9 | 1,359 | 51.8 | 758 | ~450 | ~900 |

Single-lane decode at 8-bit (T=3): about 5.5 GB/step, 111 tok/s ceiling, ~67 practical. At 6-bit (T=3): about 4.2 GB/step, 145 ceiling, ~87 practical.

**Reading the table.**

- **T=3 delivers about 0.56× the T=1 aggregate at every width.** The author's H100 numbers show the same direction: T=2 at 1,676 tok/s, T=3 at 1,121 tok/s. No T=1 figure is published.
- At B ≥ 32, the per-lane fp32 GDN state traffic (226 MB per lane per step at T=3) is about a third of all bytes. Storing that state in bf16 would be the largest single wide-decode win, but it needs a quality check first.
- Prefill also pays the 1.67× multiplier, because every prompt token runs the loop.

## 4. Published quality

These are author-run, on small slices, with "stop-only symmetric grading". T=1 is the stock base with the same harness. Source: model card and blog, full scorecard at `jasontitus/loopedqwen/runs/qwen4_35b_v41/SCORECARD_QWEN4_35B.md`.

| Suite (n) | Stock T=1 | Looped T=3 | T=3 + LoopCD |
|---|---|---|---|
| LiveCodeBench v6 (60) | 48.33 | **66.67** | 65.00 |
| LCB Hard (33) | 18.18 | 30.30 | 33.33 |
| HumanEval+ direct (164) | 77.44 | 78.05 | 78.05 |
| HumanEvalFix think (164) | 98.17 | 98.17 | 98.17 |
| BFCL tool calling (120) | 90.00 | 93.33 | 92.50 |
| Agentic State Planner (80) | 97.50 | 98.75 | 100.00 |
| AIME 2024 / 2025 (30 each) | 86.67 / 86.67 | 93.33 / 90.00 | 90.00 / 90.00 |
| Macro (681 problems) | 75.37 | 81.08 | 80.88 |

- **No SWE-bench or DeepSWE numbers exist for the looped model.**
- The base card lists DeepSWE **61.8** and Terminal-Bench 4.1 **21.2**. These were community-run and are for stock only.
- Gains are large on hard algorithmic coding and nil on easy coding (HumanEval+ +0.6 pp).
- The AIME 2025 gain is a single problem.

## 5. What a llama.cpp/Metal engine must implement

**A. The base arch.** These are prerequisites for any Qwen4 support, looped or not:

- Gated DeltaNet with fp32 state.
- QSA sparse attention, with an indexer selecting 2048 tokens and compressed keys at ratio 4.
- 4-stream HyperConnection residual with low-rank mixers.
- 3-gram PLE table at L2 (10M-row hashed n-gram embedding).
- Interleaved mRoPE with partial rotary.
- Sigmoid output gate.
- MTP head.

**B. Loop-specific:**

1. **Cache slots per (layer, pass).** That means 18 KV slots and 54 GDN slots at T=3, not 10 and 30. Remap the cache index as `layer + pass·16` for core layers.
2. Reuse weights by reference across passes (no copies). Pass the same positions every pass.
3. **`HCWorkspaceEntry`** before each pass ≥ 1 at L12. It is rank-128, uses `rms_match` to blend `s_hat`, and adds the v4 `delta_rms_match` rescale with a `tanh` gate.
4. **`HCCrossPassMixer`** before L15/19/23/27 on passes ≥ 1: `(1+tanh δκ)·x + tanh γ · rms_match(acc)`, sourced from the previous pass's core exit. HC pending state must be flushed at `core_start` and at each mixer layer.
5. **Per-pass router-gate LoRA** (rank 16) on `mlp.gate`, if the shipped tensors are nonzero. Expert sets then differ per pass.
6. Optional **LoopCD-Hidden** (omega 0.15, ref = pass 0, per-stream RMS match). The formula is in `loop_guards.outlier_guarded_loopcd_hidden`, which was not read. It is gated on thinking spans.
7. **Batching across lanes inside each pass.** Passes are sequential within a token, so the loop cannot be parallelised over passes, only over lanes.
8. Sidecar format choice. The `mlx/` bundle has the full v4 contract (raw plus `*_tanh` keys). The `sushi/` bundles pre-fold the tanh terms and omit `delta_rms_match`, so they are not bit-exact to v4.
9. sushi (beamivalice/sushi, Zig) already runs `qwen4_moe` loop mode on Apple Silicon. It is the reference to diff against for Metal kernels.

## Decisions

- **Treat this as a T knob on the stock Qwen4-35B-A3B, not as a new model.** One set of base weights can serve T=1 lanes and T=3 lanes side by side. The cost is cache slots for the extra passes.
- **Recommended first M5 arm:** 4-bit base (32 GB) with fp8 KV and T=2 and T=3 against T=1, at 32 lanes and 32K context. Score it on correct tasks per hour. The estimates predict about 0.56× throughput for T=3 against up to +18 pp on hard coding and +0.6 pp on easy coding. On easier tasks it could be a net loss, and only a scored run decides it.
