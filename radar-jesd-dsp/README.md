# NEX-Radar-JESD-DSP — Dual-Mode JESD204B/C Subclass-1 Receiver & Streaming Radar DSP (`radar_jesd_dsp_top`)

## 1. Executive Hook
**NEX-Radar-JESD-DSP** (`radar_jesd_dsp_top`) is a deterministic, dual-mode **JESD204B (8B/10B) / JESD204C (64B/66B) Subclass-1 receiver and streaming radar/EW/SDR baseband DSP subsystem**. Integrating a multi-lane link-layer RX with `x^58 + x^39 + 1` descrambling, CRC-12 (`0x987`) error detection, and SYSREF-aligned elastic buffers alongside a 32-bit NCO + CIC/half-band DDC, a 1024-point Radix-2² SDF pipelined FFT, and a complex systolic matched-filter FIR pulse compressor, it provides a silicon- and FPGA-ready digital front-end IP core—verified end-to-end across **6 converter link profiles**, **Verilator 5.032 `-Wall` lint**, **FP64 NumPy golden models (>91 dB SQNR)**, **20-trial randomized-skew Subclass-1 latency regression**, **4-domain IEEE 1801 UPF 3.1 static auditing**, and an **Accellera SystemC 3.0.2 / TLM-2.0 co-verification harness**.

## 2. The Problem It Solves
- **Deterministic Multi-Lane Alignment (Subclass-1):** Achieving cycle-exact, repeatable sample latency across high-speed converter lanes under real PCB skew and reset variation is error-prone without a verified LEMC/RBD elastic-buffer release state machine.
- **High-Throughput Mixed-Signal DSP Closure:** Combining high-dynamic-range digital down-conversion (CIC bit-growth management), continuous streaming 1024-point FFTs, and matched-filter pulse compression while maintaining >75 dB SQNR demands tightly pipelined, fixed-point RTL verified against double-precision golden models.
- **Transparent Verification & Power Intent:** Defense, aerospace, and Tier-1 communications buyers require auditable RTL, clean SystemC/TLM-2.0 co-simulation, and explicit power-domain partitioning rather than opaque vendor black boxes.

## 3. Target Industries & Real-World Applications
- **Defense, Aerospace & Electronic Warfare (Sector A — Primary):** Active electronically scanned array (AESA) radar receivers, pulse-compression backends, digital channelizers, and wideband EW/SIGINT front-ends.
- **Software-Defined Radio (SDR) & Satcom Ground Stations:** High-speed ADC/DAC transceiver interfaces targeting ADRV9026 and TI ADC12xJ1600-class converters with deterministic phase coherence.
- **Test & Measurement Instrumentation:** High-dynamic-range spectrum analyzers, arbitrary waveform receivers, and phased-array calibration rigs requiring repeatable Subclass-1 latency.

## 4. Strategic & Ecosystem Impact
- **Dual-Mode Migration Path (204B to 204C):** Supports legacy 8B/10B (JESD204B) and modern 64B/66B (JESD204C) framing in a single parameterized receiver.
- **SystemC / TLM-2.0 Virtual Platform Ready:** Ships with a compiled Verilator `--sc --trace` wrapper and `b_transport` register interface so firmware and system-architecture teams can co-simulate LFM chirp processing ahead of silicon bring-up.
- **Multi-Domain Low-Power Architecture:** Partitioned into 4 independent IEEE 1801 UPF 3.1 power domains (`PD_AON`, `PD_JESD_RX`, `PD_FFT_DDC`, `PD_FIR`) with isolation clamping and state retention.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Core Sub-Blocks:**
  - `jesd204c_descrambler` — Self-synchronizing `x^58 + x^39 + 1` descrambler for JESD204C 64B/66B lane payloads.
  - `jesd204c_crc12` — Polynomial `0x987` CRC-12 checker for link-integrity verification and fault flagging.
  - `jesd204_rx_lane` / `jesd204_rx_top` — Dual-mode multi-lane RX with sync-header lock, SYSREF/LEMC alignment, and deterministic RBD elastic-buffer release (`m_axis_*` + `m_axis_tuser[2]` CRC fault flag).
  - `ddc_core` — 32-bit NCO + Hogenauer CIC decimator with half-band filtering and validated bit-growth sizing.
  - `fft_1024_r22sdf` — 1024-point Radix-2² Single-Path Delay Feedback (SDF) pipelined complex FFT.
  - `matched_filter_fir` — Complex systolic matched-filter FIR pulse compressor for LFM chirp waveforms.
  - `dsp_chain_top` — Integrated streaming DSP wrapper (DDC -> FFT -> FIR).
  - `radar_jesd_dsp_top` — Top-level SoC wrapper integrating `u_jesd_rx` and `u_dsp` with CSR aperture (`LINK_CLK_FREQ = 245760 kHz` at `0xC8`).
- **Clocking & Latency:** Deterministic `first_valid = 26` cycles in both 64B/66B and 8B/10B Subclass-1 modes under randomized inter-lane skew.
- **Power Domains (UPF 3.1):** `PD_AON` (`VDD_AON`), `PD_JESD_RX` (`VDD_JESD`), `PD_FFT_DDC` (`VDD_DSP`), `PD_FIR` (`VDD_FIR`), supporting `FULL_ACTIVE`, `RX_LISTEN_ONLY`, `LOW_POWER_SLEEP`, and `PWR_RESET` states.

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Synthesizable SystemVerilog RTL (`radar_jesd_dsp_top`, JESD204B/C RX, DDC, 1024-pt R2²SDF FFT, matched-filter FIR)
- Link-parameter & Hogenauer CIC bit-growth validator (`scripts/jesd_config_check.py`)
- Double-precision (FP64) NumPy DSP golden reference & SQNR/PSLR verifier (`scripts/dsp_golden_check.py`)
- 20-trial Subclass-1 randomized-skew C++/Verilator regression (`verif/tb_sv/tb_gate3_latency.cpp`)
- External 4-domain IEEE 1801 UPF 3.1 overlay & static crossing auditor (`power/radar_jesd_dsp.upf`, `scripts/upf_audit.py`)
- Accellera SystemC 3.0.2 / TLM-2.0 co-verification harness (`verif/systemc_tlm/sc_tlm_main.cpp`)
- Standalone Arty A7-100T DSP synthesis TCL script (`synth/arty_a7/build_dsp_arty_a7.tcl`)

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Committed on `main`):**
  - **Gates 0–5 PASS** — Full link validation, Verilator `-Wall` clean RTL, >91 dB SQNR FP64 golden correlation, deterministic 20/20 Subclass-1 latency regression, 4-domain UPF static audit, and SystemC 3.0.2 / TLM-2.0 `b_transport` co-verification.
  - **Gate 6 READY** — Standalone Arty A7-100T DSP synthesis script generated (`synth/arty_a7/build_dsp_arty_a7.tcl`).
- **Next Milestones:**
  - Run Vivado batch synthesis on Arty A7-100T for the standalone DSP slice.
  - Pair the link-layer PCS/PMA adapter with UltraScale+ GTH/GTY transceivers (or commercial ASIC SerDes) for 12.5–17.16 Gbps bring-up.
  - Execute dynamic power-switch simulation in commercial NLP tooling.

## 8. Verification & Proof Summary

| Gate | Verification Stage | Status | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| Gate 0 | Link-parameter & Hogenauer CIC validator | **PASSED** | 6/6 converter profiles validated (ADRV9026 16.22 Gbps, ADC12xJ1600 9.9–13.2 Gbps, 8B/10B 7.5 Gbps) | Script Validated |
| Gate 1 | Dual-mode JESD204B/C RX RTL | **PASSED** | Verilator 5.032 `-Wall` clean (`x^58 + x^39 + 1` descrambler, CRC-12 `0x987`, RBD elastic buffer) | Lint Clean |
| Gate 2 | Streaming DSP chain + FP64 golden check | **PASSED** | Verilator `-Wall` clean; **94.93 dB** CW, **91.70 dB** multi-tone, **95.25 dB** LFM chirp SQNR (**13.48 dB** PSLR) vs. 75 dB target | Golden Verified |
| Gate 3 | Top-level integration + Subclass-1 latency | **PASSED** | 20/20 randomized-skew trials deterministic (`first_valid=26` in both 64B/66B & 8B/10B); CRC-12 fault detected = `true` | Sim Measured |
| Gate 4 | External 4-domain IEEE 1801 UPF 3.1 | **PASSED** | `PD_AON`, `PD_JESD_RX`, `PD_FFT_DDC`, `PD_FIR`; 0 unisolated domains, 0 missing retention rules, 4 PST states | Static Audit |
| Gate 5 | SystemC 3.0.2 / TLM-2.0 co-verification | **PASSED** | Verilator `--sc --trace` + `b_transport` CSR check (`LINK_CLK_FREQ=245760 kHz`) + LFM chirp CSV run | Co-Sim Measured |
| Gate 6 | Arty A7-100T standalone DSP synthesis | **READY** | `synth/arty_a7/build_dsp_arty_a7.tcl` generated (excludes 12.5–17.16 Gbps SerDes) | Script Ready |

### Known Limitations & Engineering Honesty Notes
- **SerDes PHY Boundary:** High-speed 12.5–17.16 Gbps JESD204C lane rates exceed Artix-7 GTP transceiver limits (6.6 Gbps max). The link layer is isolated behind a PCS/PMA adapter interface driven by a simulation channel model; `build_dsp_arty_a7.tcl` synthesizes only the standalone DSP slice (`dsp_chain_top`).
- **Static UPF Audit Only:** `scripts/upf_audit.py` performs static structural and domain-crossing validation only. Full dynamic power-switch signoff requires commercial tools such as Synopsys VC LP / VCS NLP or Cadence Conformal LP / Joules.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal bus wrappers, commercial foundry PDKs, and licensed third-party assets are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
