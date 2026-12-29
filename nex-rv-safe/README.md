# NEX-RV-Safe Engine 1 — Functional Safety SoC Macro (`rv_safe_soc_top`)

SkyWater 130nm (`sky130`) RISC-V functional safety island combining Dual-Core Lockstep (`rv_safe_dcls_top`), Triple Modular Redundancy voting (`rv_safe_tmr_voter`), a windowed watchdog timer (`rv_safe_windowed_wdt`), an error aggregator (`rv_safe_err_agg`), and an APB3 CSR wrapper (`rv_safe_apb_csr`).

## Release Progression
- **`rv-safe-v2.1.0`** — Physical implementation & foundry-grade signoff (`620 × 620 µm` die, `15.0 ns` / 66.67 MHz clock, OpenLane 2.3.10)
- **`rv-safe-v2.2.0`** — APB3 SoC functional verification via Verilator 5.032 (`tb/tb_rv_safe_soc_top.sv`), frozen with verified W1C fault-clear recovery

## Signoff Summary (`v2.1.0` — `RUN_2026-12-28_21-00-21`)
| Metric | Result |
|---|---|
| **Magic DRC** | PASS (0 errors) |
| **KLayout DRC** | PASS (0 errors) |
| **Netgen LVS** | PASS (Circuits match uniquely) |
| **Antenna Check** | PASS (0 pin / 0 net violations) |
| **Setup Timing** | PASS (0 violations across all 9 corners) |
| **Hold Timing** | PASS (0 violations across all 9 corners) |
| **Formal (v1.3.0)** | 4/4 SymbiYosys proofs + Yosys EQY `Q.E.D.` (177/177 outputs) |

> Remaining `Max Slew` (8 corners) and `Max Cap` (4 corners) warnings stem from high-fanout nets (`dcls_en` at 264 pins and the async reset tree) and are non-blocking for macro signoff.

## APB3 Functional Verification (`v2.2.0` — Verilator 5.032)
| Register / Signal | Observed Value | Verification Result |
|---|---|---|
| `IP_ID` (`0x1C`) | `0x52565331` (`"RVS1"`) | APB3 read path and identity CSR match |
| `RAW_FAULT` (`0x20`) | `0x00000040` | Live TMR single-bit fault propagated to CSR space |
| `ERR_STATUS` (`0x04`) | `0x00000302` | Sticky aggregation latched; `irq_o=1`, `fatal_o=1` |
| `ERR_STATUS` after W1C (`0x08`) | `0x00000000` | Cleared cleanly once live TMR fault deasserted |

Simulation completed cleanly in `0.001 s` (`$finish at 705ns`).
