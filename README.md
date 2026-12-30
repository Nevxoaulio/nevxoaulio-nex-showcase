# Nevxoaulio NEX Platform — Public Technical Showcase

This repository publishes **sanitized, reproducible proof artifacts** for the Nevxoaulio **NEX Platform** — architecture summaries, simulation vs. full-RC extraction deltas, formal/fault-injection histograms, TVLA side-channel plots, and whitepapers.

> **Disclosure:** Proprietary RTL, customer-specific wrappers, commercial foundry PDKs, and C-DAC ChipIN-licensed assets are **strictly excluded** from this public repository and maintained privately.

---

## Reusable Core IP Status

| Engine | Focus | Status | Public Artifacts |
| :--- | :--- | :--- | :--- |
| **NEX-RV-Safe** | Configurable DCLS / TMR + ECC + WDT + OpenSBI/Linux | `SKY130 Signed Off (rv-safe-v1.1.0)` | [README](./nex-rv-safe/README.md) · `SKY130 Signoff` |
| **NEX-PQC-RoT** | ML-DSA-87 / ML-KEM-1024 / AES-256 / DICE / TVLA | `GDSII Signed-Off (pqc-rot-top-v6-lvs-signoff)` | [README](./nex-pqc-rot/README.md) · `0 DRC / Unique LVS / 0 Antenna` |
| **NEX-DSP-Ctrl** | Streaming FFT/FIR + FOC/SVPWM/MPPT + Safe-Trip FSM | `Gate 5 & 6 Signoff (dsp-ctrl-v1.0.0)` | [README](./nex-dsp-ctrl/README.md) · `7/7 DRC/LVS PASS` *(foc antenna/slew in closure)* |
| **NEX-AMS-AFE** | Open-PDK (`Sky130` / `IHP SG13G2`) Bandgap + LDO + StrongARM + Delta-Sigma | `v1.1.0 Baseline + StrongARM v12 Frozen` | [README](./nex-ams-afe/README.md) · `Unique LVS (11/11), 17 DRC waived` |

*All published benchmarks explicitly distinguish **Target Spec**, **Simulated (Open PDK)**, **FPGA Measured**, and **Silicon Measured**.*

---

## Open-Source Sandbox

See `shakti-c-class-verified` (`BSD-3-Clause`, IIT Madras SHAKTI C-Class baseline; independent work, not endorsed by IIT Madras).

---

## Contact

- **Founders & Partnerships:** hariom@nevxoaulio.com | info@nevxoaulio.com | https://www.nevxoaulio.com/
- **Location:** Tumakuru, Karnataka, India (Beyond Bengaluru)
