# Nevxoaulio NEX Platform — Public Technical Showcase

This repository publishes **sanitized, reproducible proof artifacts** for the Nevxoaulio **NEX Platform** — architecture summaries, simulation vs. full-RC extraction deltas, formal/fault-injection histograms, TVLA side-channel plots, and whitepapers.

> **Disclosure:** Proprietary RTL, customer-specific wrappers, commercial foundry PDKs, and C-DAC ChipIN-licensed assets are **strictly excluded** from this public repository and maintained privately.

## Reusable Core IP Status

| Engine | Focus | Status | Public Artifacts |
| --- | --- | --- | --- |
| **NEX-RV-Safe** | Configurable DCLS / TMR + ECC + WDT + OpenSBI/Linux | `Planned / In Progress` | Architecture brief (TBD) |
| **NEX-PQC-RoT** | ML-DSA-87 / ML-KEM-1024 / AES-256 / DICE / TVLA | `Planned` | Benchmark & threat model (TBD) |
| **NEX-DSP-Ctrl** | Streaming FFT/FIR + FOC/SVPWM/MPPT + Safe-Trip FSM | `Planned` | Fixed-point budget & formal summary (TBD) |
| **NEX-AMS-AFE** | Open-PDK (`Sky130` / `IHP SG13G2`) Bandgap + SAR + Delta-Sigma | `Planned` | Schematic vs. Full-RC corner table (TBD) |

*All published benchmarks explicitly distinguish **Target Spec**, **Simulated (Open PDK)**, **FPGA Measured**, and **Silicon Measured**.*

## Open-Source Sandbox
See [`shakti-c-class-verified`](https://github.com/Nevxoaulio/shakti-c-class-verified) (`BSD-3-Clause`, IIT Madras SHAKTI C-Class baseline; independent work, not endorsed by IIT Madras).

## Contact
- **Founders & Partnerships:** hariom@nevxoaulio.com | info@nevxoaulio.com | https://www.nevxoaulio.com/
- **Location:** Tumakuru, Karnataka, India (Beyond Bengaluru)
