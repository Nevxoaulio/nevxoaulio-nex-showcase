# NEX-RV-Safe Engine 1 — Gate 7 SoC Signoff Summary (`rv-safe-v2.0.0`)

- **Top Module:** `rv_safe_soc_top` (`rv_safe_apb_csr` + `rv_safe_top`)
- **PDK:** SkyWater 130nm (`sky130`)
- **Die Area:** `620 × 620 µm`
- **Clock Period:** `15.0 ns` (66.67 MHz)
- **Run ID:** `RUN_2026-12-28_20-08-26` (OpenLane 2.3.10)

## Signoff Results
| Metric | Result |
|---|---|
| **Magic DRC** | PASS (0 errors) |
| **Netgen LVS** | PASS (Circuits match uniquely) |
| **Antenna Check** | PASS (0 pin / 0 net violations) |
| **Setup Timing** | PASS (0 violations across all 9 corners) |
| **Hold Timing** | PASS (0 violations across all 9 corners) |
| **Formal (v1.3.0)** | 4/4 SymbiYosys proofs + Yosys EQY `Q.E.D.` (177/177 outputs) |
| **Bus Wrapper (v1.5.0)** | APB3 CSR (`0x1000` aperture, `0x20` `RAW_FAULT`), C & `#![no_std]` Rust drivers |

## Notes
- Remaining `Max Slew` (6 corners) and `Max Cap` (3 slow corners) warnings are driven by the unbuffered async reset tree (`net244`, 386 pins) and are non-blocking for macro signoff.
