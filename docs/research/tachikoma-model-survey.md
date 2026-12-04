# tachikoma: which open-weight models could beat Inkling 2 Mini on wide agentic coding?

Research only, 2026-12-04. Nothing was built, downloaded (beyond `config.json`, model cards, chat templates and licence files), or run. Every speed and memory figure here is a paper estimate. None of them is an M5 measurement, and the rule "trust only M5 speed" applies to all of them.

Qwen4-35B-A3B is covered in `qwen4-feasibility.md` [Q]. It is not redone here. It appears in the tables only as the reference row.

---

## Decision

1. **The Qwen4 family is tachikoma's first non-Inkling family. It also wins the survey.** One engine family covers:
   - Qwen4-35B-A3B (Apache-2.0);
   - Qwen3.8-Flash-Next (125B-A6B);
   - its terminal fine-tune Tinfield 1;
   - very likely Agnes 2.5 Pro Theta, whose config is the same design under renamed keys.

   The family is Gated DeltaNet + QSA sparse attention + 4-stream hyper-connections + an n-gram table + an MTP layer. Of the models surveyed, only Qwen4-35B-A3B combines a large quality lead over Inkling 2 Mini with a lower per-lane cost. Flash-Next and Tinfield score as well or better on DeepSWE and Terminal-Bench 4.0, but they read about twice as many expert bytes per step and fit only the M5 Max.
2. **The second family is Ling-3.2-air** (MIT; KDA linear attention + gated MLA + MTP).
   - It is the only other model with an architecture made for wide lanes whose licence is clean and whose weights fit.
   - Its quality against Inkling is mixed: well ahead on Terminal-Bench 4.0, behind on DeepSWE.
   - KDA is a channel-gated variant of the delta-rule kernel that the Qwen4 family needs anyway, so supporting it costs little extra.
3. **Third is Flint 1.1** (Apache-2.0, 40B-A2.5B, natively NVFP4).
   - Its per-lane cost is like Inkling's: sliding window plus full GQA.
   - Its published scores are about Inkling's.
   - It is the cheapest model to add, because inky already has NV4, sliding windows and sinks. It cannot be expected to *beat* Inkling, though, so it is a control and a hedge, not a target.
4. **No engine work on dense full-attention models** (Nanbeige4.3-33B, Qwen3.8-27B, Laguna M.1) or on MoEs whose backbone needs more than about 90 GB at 4-bit experts.
   - The dense models have the best vendor quality numbers at their size; Nanbeige4.3-33B reports DeepSWE 65.5.
   - But their per-lane KV is 4–8× Inkling's, which kills 24 lanes.
   - The large MoEs (GLM-5.3-Flash, DeepSeek-V4-Flash, MiMo-V2.6-Flash, Inkling-Small, Hy4 flash) fit 128 GB only with 2–3-bit experts, which breaks the quality rule.
   - Nanbeige is still worth one cheap *quality probe* through stock llama.cpp (§7).
5. **Licence flags:**
   - The Qwen3.8-Flash-Next and Tinfield 1 weights are under the **Qwen Community License 1.0, which is not GPL-compatible**. It adds a separate-licence requirement for "AI Work Assistant" (AI coding) and model-as-a-service businesses [L1]. tachikoma can load these weights as user-supplied data, and we can bench them internally. We must not copy Qwen's QCL-licensed reference code into GPL source, and they cannot be tachikoma's shipped default.
   - The same architecture is available under Apache-2.0 through Qwen4-35B-A3B and the MIT-licensed llama.cpp implementation.
   - Hy4 flash (Tencent Hy License, with MaaS terms) is not GPL-compatible either [L2].

---

## 1. The bar: Inkling 2 Mini

From [Q] (TML's page and Qwen's chart). 26.4B total, 3.4B active, looped 24-layer decoder, Apache-2.0, released 2026-11-20 [S1]. inky v3 scores **8.00 correct cards/h at 24 lanes** and sustains 161 output tok/s; its decode-only rate at a 64K mix is about 125 tok/s [Q §3].

| Benchmark | Inkling 2 Mini |
|---|---|
| DeepSWE v1.1 | 48.2 |
| Terminal-Bench 4.0 | 5.6 |
| NL2Repo | 41.8 |
| Terminal-Bench 2.1 | 71.6 |
| SWE-bench Verified (bash only) | 79.2 |

A third-party cross-check, from KRAFTON's Raon-1 mini card [S20], with every model run in KRAFTON's own harness:

| Model | SWE-Verified (mini-SWE-agent) | Terminal-Bench Lite |
|---|---|---|
| Inkling 2 Mini | 74.2 | **77.0** |
| Flint 1.0 | **76.0** | 57.3 |
| Qwen3.8-27B | 74.6 | 67.0 |
| Raon-1 mini | 71.0 | 52.0 |
| Qwen3.6-35B-A3B | 63.2 | 63.3 |

So Inkling 2 Mini is a strong bar on SWE-bench Verified and Terminal-Bench 2.x/Lite. Many new small models fall short of it there.

**Which benchmarks separate the field?** DeepSWE v1.1 and Terminal-Bench 4.0 are the newer, harder ones, and on them Inkling is weak. They are the axis on which a model can plausibly *beat* it. NL2Repo is the closest to our repo-level sprint cards.

**Per-lane cost** [Q §3]: kv8 is 16 KiB per token plus an 80 MiB window per lane, which is **≈1.1 GB read per generated token per lane at 64K**. This is inky's wide-lane bottleneck.

## 2. Scope and method

- **Window.** Open-weight releases from 2026-06 through 2026-12-04. The release index [S0] lists about 160 of them.
- **Filters.**
  1. A model must fit 128 GB unified memory with experts at about 4.5 bpw or better (the quality rule), plus KV for many lanes.
  2. It must report agentic-coding benchmarks.
  3. It must plausibly reach Inkling's level.
- **What I read for each model.** `config.json`, the model card, and for the top candidates the chat template, the licence and the GGUF/MLX listings. All were fetched from Hugging Face on 2026-12-04.
- **Formulas.**
  - Per-lane bytes per token = KV and state *read* per generated token per lane.
  - Memory at 24 lanes = per-lane KV and state × 24, with weights excluded.
  - Expert bytes per step at 24 lanes assume uniform routing: distinct experts = E·(1−(1−k/E)^24).
  - KV is 8-bit unless stated otherwise. Recurrent state is fp32, as each config sets it (`mamba_ssm_dtype float32`).
- **Throughput estimates** use inky's sustained rates from [Q §3]: experts ≈330 GB/s, cache ≈210 GB/s, the rest ≈400 GB/s, and a fixed cost of 40–45 ms per pass for about 40–50 layers.

### Excluded, and why

| Model (release) | Why excluded |
|---|---|
| GLM-5.3-Flash 320B-A18B (08-26), Nex-N2.6 321B-A18B (11-10), DeepSeek-V4-Flash-0731 284B-A13B (07-31), V4.1-Flash 552B + 196B Engram (09-10), MiMo-V2.6-Flash 309B-A15B (09-22), Inkling-Small 276B-A12B (07-30), Inkling 2 Small 594B-A17B (11-12), Hy3 295B-A21B, Solar Open 2 250B-A15B | The backbone at 4.5 bpw is ≥150 GB, so it does not fit 128 GB without 2–3-bit experts [S0]. DeepSeek-V4-Flash (DeepSWE 54.4 [S3]) and GLM-5.3-Flash (DeepSWE 63 [S6]) would otherwise be interesting. |
| Hy4 flash 220B (155.5B backbone + 63.5B Engram), 11.3B active (11-17) | About 87 GB at 4.5 bpw before KV. No agentic-coding numbers in the card text (they are only in a chart) [S27]. Tencent Hy License has MaaS terms [L2]. |
| Agnes 2.5 Pro Theta 187.8B (11-15) | SWE-bench Pro 64.1 [S21]. Its config is the Qwen3.8-Flash-Next design (512×640 experts, 4 streams with bottleneck 320, a QSA-style selector with budget 2048 and stride 4, a 20M-capacity trigram "lexicon"; 52 layers = 13 × [3 recurrent + 1 indexed]). Its Apache-2.0 tag on a QCL-family architecture is unexplained. It ships only custom Transformers code, with no llama.cpp or MLX support. **Watch it.** If the Qwen4 family is built, it comes for free. |
| Laguna S 2.1 118B-A8B (07-21), Laguna XS 2.1 33B-A3B (07-02), Laguna M.1 225B-A23B dense-attention | Below the bar. S 2.1 has DeepSWE 40.4 and TB 2.1 70.2 [S14]; XS 2.1 has TB 2.0 37.5 [S15]. OpenMDW-1.1 is permissive. |
| Nemotron 3.5 Super VL 120B-A12B (10-15), Lightning 30B-A3B (08-11), Bolt 74B-A9B (10-15) | Below the bar. In NVIDIA's own offline runs Super has DeepSWE 24.65 and TB 4 1 [S16]. Lightning has SWE-V 51.6 and TB 2.1 24.6 [S17]. |
| Qwen3.8-27B dense hybrid (08-05) | About Inkling's quality: DeepSWE 42.2, TB 4.0 5.6–6.3, NL2Repo 42.3 [S4][S5]. Its per-lane KV is twice Inkling's (32 KiB per token at 8-bit plus 151 MB of GDN state), so it is worse on cards/h. It is still covered for free by the Qwen4-family seam (GDN + gated full attention). |
| Nex-N2.5-mini 35B-A3B (09-08) | DeepSWE 36.1, TB 2.1 73.4, SWE-Pro 43.8 [S18]. A Qwen3.6 fine-tune. |
| KAT-Coder-V2.5-Dev 35B-A3B (07-23) | SWE-V 69.4, TB 2.1 41.0 [S19]. A Qwen3.6 fine-tune. |
| Raon-1 mini 28.8B-A4.3B (11-24) | SWE-V 71.0 and TB-Lite 52.0, against Inkling's 74.2 and 77.0 in the same harness [S20]. The architecture is interesting: RDA (decoupled-gate KDA) + MLA + mHC, about 8 KiB of KV per token. |
| Xing4.0-29B-A4B (09-16) | SWE-V 75.0, TB 2.1 57.5 [S22]. MLA + mHC + MTP. |
| North Mini Code 30B-A3B (06-09), K2-Horizon MoVA 36B-A4B / 32B / 7B (09-01), Kolibri 1.1 75B-A3.4B (11-20), MiniCPM5-15B-A2.5B (11-18), LongCat-Flash-Lite-Sparse 69B-A3B (08-01), Mellum2.1-12B-A2.5B (09-20), Muse Glimmer 30B (08), LFM2.5-24B-A2B (10-12) | All below the bar on their own cards. TB 2.1 / TB 2.0 scores are 36–62, and none reports DeepSWE ≥ 48 [S23–S26][S28–S30]. LFM2.5 has a custom licence. |
| Gemma 4, Qwen3.6, Devstral 2 | Released before June 2026. |

## 3. Candidate detail

### 3.1 Benchmarks (vendor-reported unless noted)

| Model | DeepSWE v1.1 | TB 4.0 | NL2Repo | SWE-Pro | TB 2.1 | SWE-V | Source and caveats |
|---|---|---|---|---|---|---|---|
| Inkling 2 Mini (bar) | 48.2 | 5.6 | 41.8 | — | 71.6 | 79.2 | [Q] |
| Qwen4-35B-A3B (ref) | 61.8 | 21.2 | 51.7 | — | — | — | [Q]. Qwen chart, unstated effort. |
| **Tinfield 1** (177B, Flash-Next fine-tune) | **62.0** | **33.0** | — | — | — | — | [S6]. mini-swe-agent, k=5, BF16. The quantised builds are not evaluated. |
| **Qwen3.8-Flash-Next** 125B-A6B | 58.7 | 29.0 (AA) / 25.3 (Ling table) | 48.1 | 62.5 | — | — | [S3][S6][S7]. Best of Claude Code and mini-SWE-agent harnesses. |
| **Ling-3.2-air** 124B-A5.5B | 42.5 | 27.0 | — | 58.3 | — | — | [S7][S8]. The model card has the table as an image; values come from a transcription. |
| **Flint 1.1** 40B-A2.5B | — | — | — | — ("SWE-bench Pro v2" 91.5, a different benchmark) | 64.5 | 76.6 | [S9]. Terminus 2 / mini-swe-agent, mean of 5. Flint 1.0 in KRAFTON's harness: SWE-V 76.0, TB-Lite 57.3 [S20]. |
| **Nanbeige4.3-33B** dense | **65.5** | 23.8 | 53.0 | 60.3 | **80.9** | — | [S10]. "Highest thinking effort" and `preserve_thinking`. Its own run of Qwen3.8-27B gives 42.5, matching Qwen's 42.2, which is some evidence the harness is fair. |
| Qwen3.8-27B dense | 42.2 | 5.6–6.3 | 42.3 (Qwen) / 48.3 (Nanbeige) | 61.7 | 73.0 | 74.6 (KRAFTON) | [S4][S7][S10][S20] |

**Caveats that apply to every row:**
- All are vendor runs at maximum or unstated effort, in BF16. inky runs at effort `low` on a local quant.
- Harnesses differ (Claude Code, mini-swe-agent, Terminus 2).
- Terminal-Bench 4.0 scores are not comparable with 2.x scores.
- No model's quantised pass rate has been measured on sprint cards.

### 3.2 Architecture, format and support

| | Qwen3.8-Flash-Next / Tinfield 1 | Ling-3.2-air | Flint 1.1 | Nanbeige4.3-33B |
|---|---|---|---|---|
| Released (HF) | 2026-08-24 / 2026-09-21 | 2026-11-23 | 2026-12-02 (Flint 1.0: 10-21) | 2026-10-24 |
| Licence | **Qwen Community 1.0: not GPL-compatible** (AI-coding and MaaS businesses need a separate licence; internal use is allowed) [L1] | MIT | Apache-2.0 | Apache-2.0 |
| Total / active | 125B + 51B n-gram + 4B MTP / 6B (Tinfield "177B / 6.6B") | 124B / 5.5B (128B safetensors including vision) | 39.8B / ≈2.5B (2.2B body) | 33.1B dense |
| Layers | 48 = 12 × [3 GDN + 1 QSA], each followed by MoE. 4-stream hyper-connections, low-rank 320 | 42 = 35 KDA + 7 gated MLA (5:1). First 2 dense | 49 = 2 dense + 47 MoE. 35 SWA(513) + 14 full | 52 Llama blocks, all full attention |
| Attention | GDN: 16 QK / 48 V heads × 128, fp32 state. QSA: 24 Q / 2 KV heads × 256, partial RoPE 25%, sigmoid gate. The indexer (4 heads × 128, 1 KV) picks the top 2,048 tokens in 4-token blocks | KDA: 32 heads × 128 (assumed from `num_attention_heads`/`head_dim`; there is no separate field), channel-wise gate, `kda_lower_bound −5`. MLA: kv_lora 512 + rope 64, NoPE 128, 32 heads | GQA 32 Q / 4 KV × 128. QK-RMSNorm, learned sinks. RoPE on SWA layers, NoPE on full layers | GQA 56 Q / 8 KV × 128, RoPE θ 1.2e8, 512K context |
| KV and state per lane | QSA 12.8 KiB/token at 8-bit (24 KiB bf16; Tinfield quotes 24,576 B). GDN + conv state **118 MB** | MLA latent 7.9 KiB/token bf16. KDA state **73 MB** | 14 KiB/token full + 18 MB window | **104 KiB/token at 8-bit** (208 KiB bf16) |
| MoE | 512 experts × 640 wide, top-10 + 1 shared (640). 120.8B in experts | 512 × 768, top-8 + 1 shared, grouped routing (8 groups, top-4), expert bias | 256 × 512, top-6 + shared (1024) | — |
| Shipped precision | BF16 and FP8. GGUF UD-Q4_K_XL 111 GB including the table; table quants in `engram/` [S11]. MLX oQ4-mtp ≈105 GB [S12] | BF16 + FP8 (e4m3, block 128) config. GGUF Q4_K_M 80.4 GB, Q8_0 135.6 GB [S13] | BF16. **NVFP4 trained in** (QAT + on-policy distillation; 22.9 GB; −1.2 pt at 4-bit) [S9] | BF16. GGUF Q4_K_M 20.8 GB, Q6_K_L 30.4 GB, Q8_0 35.2 GB [S31] |
| Drafting | 1 MTP layer (attention + 512-expert MoE, 4B; GGUF Q8_0 4.1 GB) [S11] | 1 MTP layer. llama.cpp `--spec-type draft-mtp` (MTP stored Q4_0) [S13] | None shipped (no MTP or DFlash sidecar) [S32] | None |
| Tokenizer | Qwen 248,320 vocab | 157,184 vocab | 150,144 vocab; a custom pre-tokeniser (llama.cpp #33222 open) | 166,912 vocab |
| Chat and tool format | `<|im_start|>` with `reasoning_effort`; Qwen3-Coder XML `<tool_call><function=…><parameter=…>` (chat_template.jinja) | `<role>SYSTEM</role>…<|role_end|>`; `<tool_call>name<arg_key>…</arg_key><arg_value>…</arg_value></tool_call>`; parser `ling3` [S8][S13] | OpenAI-compatible tool calls; reasoning kept; ≤0.4% tool-call errors across 6 harnesses [S9] | Qwen3-Coder XML (`qwen3_coder` parser) [S10][S31] |
| llama.cpp (Metal) | Yes. qwen4exp; Tinfield needs ≥972d2313; the table is mmapped CPU-side [S6] | Yes. Ling 3.0 VL arch #29151 (merged 2026-09-24), parser #28682; quants built with b12600 [S13][S33] | Yes. #30928 merged 2026-10-21. Tool-grammar PR #32107 open [S33] | Yes (Llama) |
| MLX | oMLX / mlx-community oQ*-mtp builds (from 2026-08-31) [S12]; upstream mlx-lm not verified | mlx-lm Bailing V3 #1711 merged 2026-08-25; MLA-cache fix #2058 open; community 4-bit and mixed builds [S34] | mlx-lm #1998 merged 2026-10-24; mlx-community oQ2–oQ8 builds [S34] | Community MLX builds (2026-10-25); a native mlx-lm Nanbeige PR was closed |
| Fits an M5 Pro (64 GB)? | Only at 2-bit experts (Tinfield Mini/Compact, 61–72 GB, KL 0.29–0.34) [S6]. **No** under the quality rule | No (Q4_K_M is 80 GB) | Yes (23–25 GB) | Weights yes; only a few lanes |

### 3.3 Bytes and memory at width (estimates)

| Per lane | Flash-Next / Tinfield | Ling-3.2-air | Flint 1.1 | Nanbeige4.3-33B | Inkling 2 Mini [Q] | Qwen4-35B-A3B [Q] |
|---|---|---|---|---|---|---|
| Bytes read per token at 64K | **≈0.28 GB** (QSA 25 MB + indexer scan 25 MB + GDN r/w 236 MB) | ≈0.68 GB (MLA latent 0.53 + KDA r/w 0.15) | ≈0.96 GB | **≈7.0 GB** | ≈1.1 GB | ≈0.17 GB |
| Bytes read per token at 128K | ≈0.30 GB | ≈1.20 GB | ≈1.90 GB | ≈14 GB | ≈2.1 GB | ≈0.19 GB |
| Memory per lane at 64K / 128K | 0.97 / 1.83 GB | 0.60 / 1.13 GB | 0.96 / 1.90 GB | 6.98 / 13.96 GB | ≈1.1 / 2.1 GB | 0.74 / 1.44 GB |
| **24 lanes at 64K / 128K** | 23 / 44 GB | 14 / 27 GB | 23 / 46 GB | **168 / 335 GB (does not fit)** | ≈26 / 51 GB | 18 / 35 GB |
| Weights on the GPU at ≈4.5 bpw experts, 8-bit rest | ≈75–80 GB (+ table 27 GB IQ4_NL or 54 GB Q8_0, mmapped or on SSD) | ≈75 GB | 23 GB (NVFP4) | 27 GB (Q6_K) – 35 GB (Q8) | ≈17 GB | ≈22 GB (+ table) |
| Total at 24 × 64K | **≈100 GB plus table page cache: tight** on 128 GB (iogpu wired limit has to be raised) | ≈90 GB | ≈47 GB | Does not fit. About 11 lanes at 64K, or 24 lanes at a 32K mean | ≈45 GB | ≈42 GB |
| Expert bytes per step, 24 lanes | 193/512 distinct per layer, **25.6 GB** | 161/512, **21.4 GB** | 111/256, 9.2 GB | 27–35 GB (all weights, dense) | — | 9.6 GB |
| Decode step, 24 lanes, 64K (est.) | 78 + 10 + 32 + 45 ≈ **165 ms** | 65 + 6 + 77 + 40 ≈ **190 ms** | 28 + 3 + 110 + 40 ≈ **180 ms** | 68 + 366 (11 lanes) + 40 ≈ **475 ms** | ≈190 ms [Q] | ≈80 ms [Q] |
| Aggregate decode tok/s (est.) | ≈145 | ≈125 | ≈130 | ≈25 (11 lanes at 64K) to ≈45 (24 lanes at 32K) | ≈125 | ≈300–450 |
| Batch-1 bytes per token | ≈5.0 GB (1.33 experts + 3.8 dense incl. head) | ≈3.6 GB | ≈1.7 GB | ≈27 GB | ≈5.3 GB | ≈3.0 GB |

Caveats:
- MTP at 24 lanes mostly does not pay for MoE models. Verifying k drafts × 24 lanes touches nearly every expert, and GDN/KDA rollback needs state snapshots [Q §3].
- The Flash-Next n-gram table is cheap per step: 24 × 16 rows. But on a 128 GB Mac its page cache competes with KV. The UD-Q4_K_XL file is 111 GB *with* the table bundled, and the "Local AI Report" calls the 120 GB build too big for a 128 GB Mac at default settings [S5]. So keep the table as a separate SSD-backed mmap.

## 4. Ranking for tachikoma (expected correct cards/h relative to Inkling's 8.00)

The score is a quality proxy × the decode rate at 24 lanes relative to Inkling's ≈125 tok/s.
- The quality proxy is the DeepSWE ratio against 48.2, with TB 4.0 as a tiebreak.
- Lane fit is folded into the rate.
- These multipliers are for ordering candidates, not forecasts. Pass rate at effort `low` on a local quant is the unknown that dominates.

| Rank | Model | Quality × speed | Potential | Notes |
|---|---|---|---|---|
| (ref) | Qwen4-35B-A3B | 1.28 × 2.4–3.6 | **3–4.6×** | [Q]. Fits both Macs. Apache. |
| 1 | **Tinfield 1 / Qwen3.8-Flash-Next** | 1.22–1.29 (TB 4.0: 5–6× Inkling) × ≈1.15 | **≈1.4–1.5×** | M5 Max only and tight. **QCL licence.** Same engine family as Qwen4, so no extra engine cost beyond the bigger MoE tiling. |
| 2 | **Ling-3.2-air** | 0.88 on DeepSWE, ≫1 on TB 4.0 × ≈1.0 | **≈0.9–1.2×** | MIT. M5 Max only. The engine cost is KDA (shares the delta-rule kernel) + MLA. |
| 3 | **Flint 1.1** | ≈0.95–1.0 × ≈1.05 | **≈1.0×** | Apache. Fits mini. Native NVFP4. Its per-lane cost profile is Inkling's. A control and a hedge, not a winner. |
| 4 | Nanbeige4.3-33B | 1.36 × 0.2–0.4 | ≈0.3–0.5× | Best vendor quality at fitting size, but full-attention KV kills width. A quality probe only. |
| 5 | Qwen3.8-27B | 0.88 × ≈0.5 | ≈0.45× | Covered by the Qwen4 seam anyway. |
| 6 | Laguna S 2.1 | 0.84 × ≈0.55 | ≈0.45× | |

**The structural lesson.** The models that can win at 24 lanes all bound the per-lane read per token by something other than context:
- recurrent state (GDN or KDA) for most layers;
- a fixed sparse budget (QSA top-2,048) or a compressed latent (MLA) for the few global layers.

Models with full GQA on even 14 layers (Flint) land at Inkling's per-lane cost. Fully dense attention (Nanbeige, Laguna M.1) is out of the question at width.

## 5. What tachikoma's engine core must support

The model-family seam is a per-family **layer program** (a list of mixer types per layer, like Agnes's `program.steps` or Qwen's `layer_types`), a per-family cache layout, and a per-family tokenizer and template. These are the features that program has to be able to express, in priority order:

1. **Delta-rule linear attention, one kernel family with variants.** Qwen4, Flash-Next, Tinfield, Agnes, Qwen3.8-27B; Ling-3.2-air; Raon. The variants:
   - GDN: a scalar decay per head.
   - KDA: per-channel (diagonal) decay with a lower-bounded "safe" gate.
   - RDA: decoupled erase and write gates.

   The kernels need:
   - chunked-parallel prefill;
   - fp32 state of 32–48 heads × 128²;
   - a short causal conv (kernel 4);
   - state snapshot and restore, for prefix start points and speculative rollback.

   This is the largest new piece. Every top candidate except Flint needs it.
2. **Indexed sparse attention.** QSA in the Qwen4 family uses a 4-token block-mean MQA indexer and top-2,048 tokens. The seam should be general enough for its siblings:
   - Kolibri's indexed attention (top-2,048, pooled 16× with local and sink tokens);
   - Hy4's IndexPool;
   - DeepSeek DSA;
   - LongCat LSA.

   It needs an indexer key cache, a per-query top-k, and a sparse gather kernel at head dim 128–256.
3. **MLA** (Ling-3.2-air gated MLA; Raon, Xing, Hy4). It needs latent KV caching (512 + 64) with absorbed decode attention and a per-layer output gate. MLA latents also cut start-point size.
4. **Hyper-connections / mHC**: a residual of n streams (4) with low-rank (320) mixing. Qwen4 family, Agnes, Raon, Xing, Hy4.
5. **N-gram (Engram) tables.** Hashed bigram and trigram heads, a CPU- or SSD-side mmap gather prefetched at step start, and table precisions (IQ4_NL, Q5_1, Q8_0; no K-quants at width 128). Qwen4 family, Agnes, Hy4, DeepSeek V4.1.
6. **Sliding window + learned sinks + NoPE-on-global layers.** inky has windows today. Flint, Laguna and Kolibri need windows of 512/513, sinks and mixed RoPE/NoPE.
7. **Drafting.**
   - MTP layers that carry their own attention + MoE (Qwen4 family, Ling).
   - External block drafters (DFlash and DSpark: Raon, Laguna, MiniCPM5, Nemotron). inky already has DSpark.
   - Rollback across recurrent state. This is the new part.

   Value is mostly at low lane counts.
8. **Native formats.**
   - NVFP4 (Flint's trained-in weights; inky's NV4 already);
   - MXFP8 (Raon base, Inkling L20–23; inky's MX8 already);
   - FP8 e4m3 with 128×128 block scales (Ling, Kolibri, the Qwen FP8 releases);
   - GGUF K/IQ quants for import.
9. **Wide MoE tiling.** Grouped routing with expert bias and sigmoid-gated shared experts, for 256–512 experts with top-6…10 and widths 512–768. The batch-24 distinct-expert count (110–193 per layer) sets the step.
10. **Tokenizer and template plug-ins.**
    - Templates: Qwen im_start + `reasoning_effort` + `tool` role; Ling `<role>`/`<|role_end|>`; Flint (custom pre-tokeniser).
    - Tool-call parsers and grammars:
      - Qwen3-Coder XML (Qwen family, Nanbeige, Nex, Tinfield);
      - GLM-style `arg_key`/`arg_value` XML (Ling);
      - OpenAI JSON (Flint).

      inky's `json_grammar.rs` covers only the last.

The Qwen4 family alone (items 1, 2, 4, 5, 7 and 9) covers the top candidate and the reference. Ling then costs the KDA variant plus MLA (item 3). Flint costs almost nothing beyond today's inky.

## 6. Watch list (not in the window, or not yet runnable)

- Qwen4 larger siblings: none yet.
- Agnes 2.5 Pro Theta: needs a llama.cpp or MLX port, and its licence provenance needs explaining.
- Hy4 flash: needs published coding numbers and a GPL-clean licence.
- GLM-5.3-Flash and DeepSeek V4 Flash: these become candidates if a 256 GB Mac ever arrives.

## 7. Top 3 and the cheapest first experiment for each

General protocol for every experiment below:
- Stock engine only. Run smoke tests on the 64 GB M5 Pro first (about 10 cards, effort `low`, checking tool calls and template).
- Then one MacBook arm with the AC-power check and no competing processes, using inky v3's 2-hour sprint-bench window and scoring.
- Report **correct cards/h**, with pass rate and output tok/s recorded separately.

### 1. Tinfield 1 (and its base, Qwen3.8-Flash-Next)

- **Engine.** llama.cpp master (≥972d2313, which carries qwen4exp and the Metal sparse FA).
- **Weights.** Unsloth Flash-Next UD-Q4_K_XL backbone, or a Tinfield Q4-class build made with the same recipe at ≥4-bit experts. Tinfield's published Compact and Mini builds use 2-bit gate/up and break the quality rule, so use them only as a labelled side arm.
- **Table.** Separate, IQ4_NL or Q8_0, mmapped CPU-side with `-ot per_layer_token_embd=CPU`.
- **Flags.** `--jinja`, `-ctk q8_0 -ctv q8_0`, and raise the iogpu wired limit.
- **Slots.** 16, then 24, at 128K each, with prompt caching on. Start with Flash-Next base, because it is an official release.
- **What decides it.** Does a pass-rate gain over Inkling survive at effort `low` with Q4 experts? DeepSWE is 58.7–62 against 48.2, and TB 4.0 is 29–33 against 5.6. Also, does 24-lane memory hold with the table page cache?
- **Not on mini** (the backbone exceeds 64 GB at ≥4-bit).
- **Licence.** Internal benching is fine under QCL; shipping it as tachikoma's default is not.

### 2. Ling-3.2-air

- **Engine and weights.** llama.cpp ≥b12600 with bartowski Q4_K_M (80.4 GB; the layout is computed per tensor), or Q4_K_L (86.6 GB) for headroom on quality.
- **Settings.** 24 slots × 128K (KV is only about 1.1 GB per lane at 128K), `--jinja` with the `ling3` parser, no MTP at 24 slots.
- **Second arm.** 4 slots with `--spec-type draft-mtp` to measure MTP's value at low width.
- **What decides it.** Ling is far ahead on TB 4.0 (27 against 5.6) but behind on DeepSWE (42.5 against 48.2). Sprint cards will show which of the two our workload resembles.
- **Machine.** MacBook only (80 GB weights).

### 3. Flint 1.1 (control and hedge)

- **Engine and weights.** llama.cpp master (Flint was merged 2026-10-21) with ggml-org `Flint-v1.1-GGUF` **NVFP4**: the native trained-in weights, with the embedding at Q8_0. Native precision makes this the cleanest quality comparison in the survey. The alternative is mlx-lm (#1998) with mlx-community oQ4e.
- **Settings.** 24 slots × 128K, `--jinja`.
- **Mini.** It fits the 64 GB M5 Pro, so it can run the full arm there first and keep the M5 Max free.
- **Expected result.** About Inkling's cards/h. Its value is as a calibration point: a model with Inkling's per-lane profile and near-equal scores, run through a stock engine, measures how much of inky's 8.00 is engine and how much is model. That number tells us how far stock-engine results for #1 and #2 understate a tachikoma build.

**Optional quality probe (not a tachikoma target): Nanbeige4.3-33B.** Stock llama.cpp, bartowski Q8_0 (35 GB), 4–6 slots at 64K on the 64 GB M5 Pro. Score pass rate only, not cards/h. It is the strongest small model on paper (DeepSWE 65.5, TB 2.1 80.9, NL2Repo 53.0), so its pass rate gives an empirical ceiling for how much pass rate higher benchmark quality buys on our cards. That is the multiplier every ranking above assumes.

---

## Sources (all fetched 2026-12-04 unless dated otherwise)

- [Q] `work/research/qwen4-feasibility.md` (Rowan, 2026-12-04), its sources [1]–[14], and TML's Inkling 2 Mini page https://thinkingmachines.ai/news/inkling-2-mini/
- [S0] Open-weight release index, June–December 2026: https://nlp.com.ai/models/
- [S1] Inkling 2 Mini entry (2026-11-20) in [S0]
- [S3] Qwen3.8-Flash-Next model card and config (HF created 2026-08-24): https://huggingface.co/Qwen/Qwen3.8-Flash-Next, plus `chat_template.jinja`
- [S4] Qwen3.8-27B model card and config (HF created 2026-08-05): https://huggingface.co/Qwen/Qwen3.8-27B
- [S5] Local AI Report #6 (2026-10-08): https://llmconfigurator.com/en/reports/best-local-coding-models-by-hardware
- [S6] Tinfield 1 card (2026-09-21) and the Compact and Mini GGUF cards: https://huggingface.co/badtheorylabs/Tinfield-1 , https://huggingface.co/badtheorylabs/Tinfield-1-Compact-GGUF , https://huggingface.co/badtheorylabs/Tinfield-1-Mini-GGUF
- [S7] Ling-3.2-air benchmark transcription: https://ai-tldr.dev/models/ling-3-2-air/ , and https://www.besthub.dev/articles/ant-open-sources-ling-3-2-air-124b-multimodal-moe-scores-58-on-swe-bench-pro-0f9fec2b36bb
- [S8] Ling-3.2-air model card and config (2026-11-23): https://huggingface.co/inclusionAI/Ling-3.2-air
- [S9] Flint 1.1 card (2026-12-02) and NVFP4 card: https://huggingface.co/RecursiveSI/flint-v1.1 , https://huggingface.co/RecursiveSI/flint-v1.1-nvfp4 ; Flint 1.0 card (2026-10-21): https://huggingface.co/RecursiveSI/flint
- [S10] Nanbeige4.3-33B card and config (2026-10-24): https://huggingface.co/Nanbeige/Nanbeige4.3-33B
- [S11] Unsloth Qwen3.8-Flash-Next GGUF file listing (2026-08-26): https://huggingface.co/unsloth/Qwen3.8-Flash-Next-GGUF ; GLM-5.3-Flash DeepSWE via the Tinfield card's leaderboard table [S6]
- [S12] mlx-community Qwen3.8-Flash-Next oQ*-mtp builds (2026-08-31 and 2026-11-22): https://huggingface.co/mlx-community/Qwen3.8-Flash-Next-oQ4-mtp
- [S13] bartowski Ling-3.2-air GGUF (b12600; MTP; tool format): https://huggingface.co/bartowski/Ling-3.2-air-GGUF
- [S14] Laguna S 2.1 card (benchmarks as of 2026-07-21): https://huggingface.co/poolside/Laguna-S-2.1
- [S15] Laguna XS 2.1 card: https://huggingface.co/poolside/Laguna-XS-2.1 ; Laguna M.1: https://huggingface.co/poolside/Laguna-M.1
- [S16] Nemotron 3.5 Super VL 120B-A12B card (2026-10-15): https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-BF16
- [S17] Nemotron 3.5 Lightning 30B-A3B card (2026-08-11): https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Lightning-30B-A3B-BF16 ; Bolt 74B-A9B: https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Bolt-74B-A9B-BF16
- [S18] Nex-N2.5-mini card (2026-09-08): https://huggingface.co/nex-agi/Nex-N2.5-mini
- [S19] KAT-Coder-V2.5-Dev card (2026-07-23): https://huggingface.co/Kwaipilot/KAT-Coder-V2.5-Dev
- [S20] Raon-1 mini card and `assets/benchmark-results.svg` (2026-11-24; head-to-head with Inkling 2 Mini, Flint, Qwen3.8-27B): https://huggingface.co/KRAFTON/Raon-1-mini
- [S21] Agnes 2.5 Pro Theta card and config (2026-11-15): https://huggingface.co/Agnes-AI/Agnes-2.5-Pro-Theta
- [S22] Xing4.0-29B-A4B card (2026-09-16; support table as of 2026-11-10): https://huggingface.co/XingChen-AGI/Xing4.0-29B-A4B
- [S23] North Mini Code 1.0 card (2026-06-05): https://huggingface.co/CohereLabs/North-Mini-Code-1.0
- [S24] K2-Horizon MoVA-36B-A4B and 32B cards (updated 2026-09-28): https://huggingface.co/IFM/K2-Horizon-MoVA-36B-A4B , https://huggingface.co/IFM/K2-Horizon-32B
- [S25] Kolibri 1.1 card and config (2026-11-20): https://huggingface.co/Aleph-Alpha/Kolibri-1.1 ; Xylolabs GGUF (M5 Max llama-bench, 2026-12-04): https://huggingface.co/Xylolabs/Kolibri-1.1-GGUF
- [S26] MiniCPM5-15B-A2.5B card (2026-11-18): https://huggingface.co/openbmb/MiniCPM5-15B-A2.5B
- [S27] Hy4 flash card (2026-11-17): https://huggingface.co/tencent/Hy4-flash ; MindStudio summary (2026-11-24): https://www.mindstudio.ai/blog/tencent-hy4-flash-benchmark-cost
- [S28] LongCat-Flash-Lite-Sparse card: https://huggingface.co/meituan-longcat/LongCat-Flash-Lite-Sparse
- [S29] Mellum2.1-12B-A2.5B-Thinking card (2026-09-20): https://huggingface.co/JetBrains/Mellum2.1-12B-A2.5B-Thinking ; Muse Glimmer 30B card (Aug 2026): https://huggingface.co/meta-models/Muse-Glimmer-30B
- [S30] LFM2.5-24B-A2B card (2026-10-12): https://huggingface.co/LiquidAI/LFM2.5-24B-A2B
- [S31] bartowski Nanbeige4.3-33B GGUF (b11845): https://huggingface.co/bartowski/Nanbeige_Nanbeige4.3-33B-GGUF
- [S32] ggml-org Flint-v1.1-GGUF (2026-12-02): https://huggingface.co/ggml-org/Flint-v1.1-GGUF ; unsloth flint-v1.1-GGUF file listing
- [S33] llama.cpp PRs (GitHub API): #30928 Flint (merged 2026-10-21), #32107 Flint tool grammar (open), #33222 Flint pre-tokeniser (open), #29151 Ling 3.0 VL (merged 2026-09-24), #28682 Ling 3.0 parser (merged 2026-09-19), #25165 Laguna (merged 2026-07-22), #32891 Kolibri-1.1 (open)
- [S34] mlx-lm PRs (GitHub API): #1998 Flint (merged 2026-10-24), #1711 Bailing V3 / Ling-3.0 (merged 2026-08-25), #2058 bailing_moe_v3 MLA quantised-KV fix (open), #1640 and #1603 Nanbeige (closed, not merged)
- [L1] Qwen Community License 1.0 (clauses 1–2): https://huggingface.co/Qwen/Qwen3.8-Flash-Next/blob/main/LICENSE
- [L2] Tencent Hy License 1.0 (§10 Additional Commercial Terms): https://huggingface.co/tencent/Hy4-flash/blob/main/LICENSE
