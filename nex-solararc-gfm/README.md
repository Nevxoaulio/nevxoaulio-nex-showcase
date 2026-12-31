# NEX-SolarArc-GFM — Edge-AI DC Arc-Fault & Grid-Forming VSG SiC Control Core

## 1. Executive Hook
**NEX-SolarArc-GFM** is a **dual-function Silicon Carbide (SiC) inverter control core** integrating (1) an **Edge-AI DC Arc-Fault Circuit Interrupter (AFCI)** engine targeting **UL 1699B** and **IEC 63027:2023** (30–100 kHz broadband energy extraction, quantized INT8 inference, `10-of-16` persistence voting, manual lockout), (2) a **Grid-Forming (GFM) Virtual Synchronous Generator (VSG)** controller engineered for **IEEE Std 2800-2022** ride-through and negative-sequence current compliance (`S0`–`S4` state machine, adaptive virtual impedance, circular current saturation bounded at `1.25 pu`), (3) a **hardware-latched SiC Trip-Zone Matrix (`TZ1`–`TZ5`)** independent of CPU software, and (4) an **India CEA Cyber Security Regulations, 2026** telemetry/audit boundary bridging to `pqc_rot_top`. It ships with **Verilator 5.032 clean RTL** (`sic_tripzone_matrix.sv`, 5/5 hardware interlock assertions passing), **100.0% accuracy** on the calibrated synthetic AFCI benchmark (`TP=16 TN=48 FP=0 FN=0`), verified **IEEE 2800-2022 ride-through simulations** (`HIL-GFM-01..03`), and **SHA-256 tagged local SOE/OTA rollback verification** (`HIL-SEC-01`).

## 2. The Problem It Solves
- **High-Bandwidth DC Series Arc Discrimination:** PV strings up to 1,500 V DC suffer chaotic broadband plasma arcing masked by SiC PWM ripple, irradiance transients, and MPPT steps. Coupling a 30–100 kHz anti-aliasing bandpass AFE (`TIDA-010955` lineage) with a deterministic `1,024`-sample Hann-windowed FFT, INT8 NPU inference, and `10-of-16` persistence voting catches series arcs without nuisance tripping, while an independent non-AI `CMPSS` comparator backs up bolted faults.
- **Weak-Grid Stability & SiC Overcurrent Limits:** Grid-following PLL inverters lose synchronism during deep faults and weak-grid transitions, whereas SiC MOSFETs lack the thermal overcurrent margin of synchronous machines. A discrete VSG swing-equation core paired with dual-frame sequence decoupling (`dq+`/`dq-`), adaptive virtual impedance, circular current saturation (`≤1.25 pu`), and a Critical Clearing Time (`S3_CCT_DAMP`) supervisor maintains voltage-source stability through IEEE 2800-2022 LVRT/HVRT envelopes.
- **Deterministic Hardware Interlocks & DER Cybersecurity:** CPU-dependent fault clearing violates SiC short-circuit withstand margins, and connected DERs face stricter OT audit mandates under India's CEA 2026 regulations (commencing April 1, 2027). Combinational `TZ1`–`TZ5` latches isolate DESAT, shoot-through, OVP, CMPSS overcurrent, and AFCI trips directly in hardware, while dual-bank signed OTA rollback and a local SHA-256 ring buffer protect firmware and disturbance evidence.

## 3. Target Industries & Real-World Applications
- **Utility-Scale Solar & BESS Inverters (Primary):** Transmission-connected IBRs (≥50 MW statutory CEA 2026 threshold) requiring IEEE Std 2800-2022 fault ride-through, negative-sequence injection (`[90°, 150°]`), and CSIRT-Power audit-ready SOE/FRT disturbance logs.
- **Commercial & Industrial (C&I) Rooftop SiC Inverters:** Sealed, high-ambient-temperature enclosures (-40 °C to +150 °C junction benchmark on `F28P550SJ9PNA`) demanding integrated UL 1699B / IEC 63027:2023 DC arc protection and compact magnetics.
- **Islanded Microgrids & Prosumer DGR Gateways:** Grid-forming inverters supporting black-start/weak-grid transitions (`SCR 5 → 1.5`) with encrypted telemetry hooks and signed OTA AI-model updates.

## 4. Strategic & Ecosystem Impact
- **Dual-Benchmark Silicon Portability:** Primary compute partitioning maps cleanly onto the **TI TMS320F28P550SJ** (`F28P550SJ9PNA`: 150 MHz C28x + CLA + TinyEngine NPU + CLB + 5× 12-bit 3.9 MSPS ADCs), with an evaluated high-compute alternative path on **ST STM32H7P** (Cortex-M7 + 85 GOPS Neural-ART NPU).
- **Composable Root-of-Trust Integration:** Extends the on-die AES/Secure Boot boundary with an isolated SPI/FSI bridge to the companion `pqc_rot_top` macro for asymmetric TLS/DTLS attestation and post-quantum-ready firmware signing.
- **Audit-First Compliance Hygiene:** Explicitly separates verified simulation benchmarks from unfrozen regulatory/datasheet hold points (`ul1699b_iec63027_frozen`, `sic_mosfet_timing_frozen`, `cea2026_full_gazette_verified`), preventing premature register freeze prior to physical lab signoff.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Edge-AI AFCI Pipeline (`sw/afci_dsp/` & `scripts/`):**
  - `gen_afci_dataset.py`: Generates 64 synthetic 200 kHz waveforms (`1,024` samples/frame) across `normal`, `mppt_step`, `motor_start`, and `series_arc` classes with 25 kHz SiC switching ripple.
  - `afci_pipeline.py`: Hann-windowed DFT power estimator across 30–100 kHz bins, log-energy INT8 quantizer (calibrated threshold `108`, 38-count margin above `mppt_step`), and `10-of-16` sliding persistence counter with manual lockout.
- **GFM/VSG Control Core (`sw/gfm_vsg/`):**
  - `gfm_vsg_sim.py`: Discrete 10 kHz swing equation with DC-bus headroom scaling, dual-frame `Iq1`/`Iq2` reference generation, two-stage current limiting (adaptive virtual impedance + circular saturation capped at `1.25 pu`), and `S0`–`S4` CCT damping state machine.
- **Hardware SiC Trip-Zone Matrix (`rtl/` & `tb/`):**
  - `sic_tripzone_matrix.sv`: Combinational gate block + CPU-independent latches for `TZ1` (DESAT `nFLT`), `TZ2` (shoot-through mutual exclusion), `TZ3` (DC-bus OVP), `TZ4` (non-AI `CMPSS` backup comparator + DC contactor shunt-trip), and `TZ5` (Edge-AI AFCI manual lockout + annunciator LED).
- **CEA 2026 Security & SOE Boundary (`sw/sec_cea/`):**
  - `cea_soe_buffer.py`: Dual-bank LFU signed OTA verifier (rejecting tampered images), `pqc_rot_top` SPI/FSI attestation stub, and SHA-256 tagged local SOE ring buffer (`16`-record capacity).

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Synthesizable SystemVerilog hardware interlock matrix (`sic_tripzone_matrix.sv`) & Verilator C++ testbench
- Calibrated Edge-AI AFCI DSP/FFT + INT8 quantization pipeline (`afci_pipeline.py`, `afci_config.h`) & synthetic waveform generator
- Grid-Forming VSG & IEEE 2800-2022 ride-through simulation suite (`gfm_vsg_sim.py`)
- CEA 2026 local SOE ring buffer, signed OTA verifier & `pqc_rot_top` attestation stub (`cea_soe_buffer.py`)
- Unfrozen standards/timing parameter manifests (`standards_params.json`, `sic_timing_unfrozen.h`) & automated HIL signoff runner (`run_hil_matrix.sh`)

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Verified):**
  - Stages 0–5 executed cleanly: calibrated AFCI pipeline (`100.0%` synthetic accuracy), GFM/VSG `HIL-GFM-01..03` ride-through pass (`max|I| = 1.250 pu`), Verilator 5.032 `TZ1`–`TZ5` lint & 5/5 simulation assertions pass, and `HIL-SEC-01` OTA rollback + local SOE logging pass.
- **Next Milestones:**
  - Ingest purchased **UL 1699B** and **IEC 63027:2023** standard texts and replace placeholder clearing-time tables (Gate 1).
  - Load vendor **SiC MOSFET** datasheet (`t_scwt`, `t_d(on/off)`, `L_stray`) and freeze PWM dead-time and DESAT blanking registers (Gate 4).
  - Profile on-target `.TI.ramfunc` SRAM/Flash usage on `TMDSCNCD28P55X` + `TIDA-010955` (`TIEVM-ARC-AFE`) with physical DC arc-rig datasets (Gate 2).
  - Complete legal review of full **India CEA Cyber Security Regulations, 2026** gazette PDF for prosumer DGR and local data-hosting clauses (Gate 5).

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool / Script | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| Stage 1 | Standards & Synthetic Dataset | `gen_afci_dataset.py` | **PASSED** (64 waveforms × 1,024 samples @ 200 kHz across 4 classes) | Data Generated |
| Stage 2 | Edge-AI AFCI (`10-of-16` Lockout) | `afci_pipeline.py` | **PASSED** (`TP=16 TN=48 FP=0 FN=0`, **100.0%**, INT8 thr `108`, 142.1 ms) | Bench Verified |
| Stage 3 | GFM/VSG IEEE 2800 (`HIL-GFM-01..03`) | `gfm_vsg_sim.py` | **PASSED** (LVRT/SLG/HVRT all recovered to `S0_NORMAL_GFM`; `max\|I\|=1.250 pu`) | Sim Verified |
| Stage 4 | SiC Trip-Zone Matrix (`TZ1`–`TZ5`) | Verilator 5.032 | **PASSED** (`-Wall` lint clean; 5/5 assertions: PWM, DESAT, CMPSS, ST, AFCI) | RTL Verified |
| Stage 5 | CEA 2026 OTA & SOE (`HIL-SEC-01`) | `cea_soe_buffer.py` | **PASSED** (valid OTA accepted, tampered rejected, 3/16 SOE SHA-256 tagged) | Sec Verified |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **UL 1699B / IEC 63027:2023 Hold Point:** Verbatim numeric trip-time and spectral-band limits are **not frozen** (`ul1699b_iec63027_frozen: false`). Historical/secondary reference clearing times (`0.8–2.0 s`) are used solely for architectural sizing pending purchased standard ingestion.
- **SiC MOSFET Timing Hold Point:** PWM dead-time (`300 ns` placeholder) and DESAT leading-edge blanking (`200 ns` reference class) remain **unfrozen** (`sic_mosfet_timing_frozen: false`) until vendor SiC datasheet ingestion.
- **CEA 2026 Gazette Scope:** General commencement is **April 1, 2027** (`≥50 MW` statutory). Verbatim prosumer DGR E2E encryption and India local data-hosting clauses require full gazette review (`cea2026_full_gazette_verified: false`).
- **Synthetic Dataset Provenance:** Stage 2 evaluation uses synthetic 200 kHz waveforms rather than physical lab arc-rig captures; field deployment requires retraining on `TIDA-010955`-class hardware captures to mitigate lab-to-field accuracy drop.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal testbenches, commercial foundry PDKs, and licensed third-party assets are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
