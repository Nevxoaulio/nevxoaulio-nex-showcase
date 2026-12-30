# Project #4: Radar / EW / SDR Flagship (`ip/radar-jesd-dsp`)

Dual-mode JESD204B (8B/10B) / JESD204C (64B/66B) Subclass-1 receiver, streaming DSP chain (DDC + 1024-pt R2²SDF FFT + matched-filter FIR pulse compressor), 4-domain IEEE 1801 UPF 3.1 power-intent overlay, and SystemC / TLM-2.0 co-verification harness.

## Verified Gate Summary

| Gate | Deliverable | Status | Key Evidence |
| :--- | :--- | :--- | :--- |
| Gate 0 | Link-parameter & Hogenauer CIC validator | PASS | 6/6 converter profiles validated (ADRV9026 16.22 Gbps, ADC12xJ1600 9.9–13.2 Gbps, 8B/10B 7.5 Gbps) |
| Gate 1 | Dual-mode JESD204B/C RX RTL | PASS | Verilator 5.032 `-Wall` clean (`x^58 + x^39 + 1` descrambler, CRC-12 `0x987`, RBD elastic buffer) |
| Gate 2 | Streaming DSP chain + FP64 golden check | PASS | Verilator `-Wall` clean; CW 94.93 dB, multi-tone 91.70 dB, LFM chirp 95.25 dB SQNR, 13.48 dB PSLR |
| Gate 3 | Top-level integration + Subclass-1 latency | PASS | 20/20 randomized-skew trials deterministic (`first_valid=26` in both 64B/66B & 8B/10B); CRC-12 fault detected |
| Gate 4 | External 4-domain IEEE 1801 UPF 3.1 + auditor | PASS | `PD_AON`, `PD_JESD_RX`, `PD_FFT_DDC`, `PD_FIR`; 0 unisolated domains, 0 missing retention rules |
| Gate 5 | SystemC 3.0.2 / TLM-2.0 co-verification | PASS | Verilator `--sc --trace` + `b_transport` CSR check (`LINK_CLK_FREQ=245760 kHz`) + LFM chirp run |
| Gate 6 | Arty A7-100T standalone DSP synthesis | READY | `synth/arty_a7/build_dsp_arty_a7.tcl` (run via Vivado batch mode) |

## Explicit Scope Boundaries

- **SerDes PHY:** 12.5–17.16 Gbps JESD204C lane rates exceed Artix-7 GTP limits (6.6 Gbps max). The link layer is isolated behind a PCS/PMA adapter boundary driven by a simulation channel model; `synth/arty_a7/build_dsp_arty_a7.tcl` synthesizes only the standalone DSP slice.
- **UPF Signoff:** `scripts/upf_audit.py` performs static structural and crossing auditing only. Commercial dynamic power-switch simulation (power-off X-injection and restore verification) requires Synopsys VC LP / VCS NLP or Cadence Conformal LP / Joules.
