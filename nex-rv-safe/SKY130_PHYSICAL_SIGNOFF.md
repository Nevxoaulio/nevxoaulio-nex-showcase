# NEX-RV-Safe Engine 1 — SKY130 Physical Design Summary (Sanitized)

*Open-PDK RTL-to-GDSII hardening performed using OpenLane 2 (`v2.3.10`), Yosys (`0.52`), OpenROAD, Magic (`8.3.489`), Netgen, and KLayout (`0.30.0`) on `sky130A` / `sky130_fd_sc_hd` (`TT 25 °C / 1.80 V`). All metrics are open-PDK physical-design results; no silicon-proven or third-party certification claim is made.*

## Pre-Placement Synthesis Area (`sky130_fd_sc_hd__tt_025C_1v80.lib`)

| Block | Cell Area (µm²) | Sequential Area (µm²) | Sequential Share | Notes |
| :--- | :---: | :---: | :---: | :--- |
| `rv_safe_err_agg` | `310.30` | `200.19` | `64.52%` | 27 cells, 8 × `dfrtp_1` |
| `rv_safe_windowed_wdt` | `2,522.42` | `850.82` | `33.73%` | Windowed watchdog |
| `rv_safe_tmr_voter` | `3,711.06` | `0.00` | `0.00%` | Pure combinational majority voter |
| `rv_safe_dcls_top` | `5,407.69` | `3,228.10` | `59.69%` | 383 cells, 129 × `dfrtp_1` |
| **Control/Safety Logic Subtotal (4 blocks)** | **`11,951.46`** (~0.012 mm²) | **`4,279.10`** | `35.80%` | Entire safety wrapper overhead |
| `rv_safe_ecc_sram_ctrl` (black-box SRAM) | **`8,146.56`** | **`1,676.61`** | `20.58%` | SECDED (72,64) ECC + ctrl around `256×72` SRAM macro |
| `rv_safe_ecc_sram` (reg-based array) | `646,876.66` | `555,167.45` | `85.82%` | Reference FF-array baseline |

## Hardened Macros (Routed SKY130 `.gds` — OpenLane 2)

| Macro | Die / Sizing | DRC | LVS (Netgen) | Antenna | Setup / Hold (9 Corners) |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `rv_safe_dcls_top.gds` | `240 × 240 µm` (260 IO pins) | **PASS** | **PASS** | **PASS** | Clean |
| `rv_safe_tmr_voter.gds` | `260 × 260 µm` (comb. voter, custom SDC) | **PASS** | **PASS** | **PASS** | Clean |
| `rv_safe_windowed_wdt.gds` | Relative sizing (100 MHz target) | **PASS** | **PASS** | **PASS** | Clean |
| `rv_safe_err_agg.gds` | Relative sizing (100 MHz target) | **PASS** | **PASS** | **PASS** | Clean |
| `rv_safe_top.gds` (unified island, `v1.2.0`) | `600 × 600 µm` (642 IO pins, 12.0 ns SDC) | **PASS** | **PASS** | **PASS** | **0 Setup / 0 Hold** |

*Note: On the flat `rv_safe_top` wrapper, residual max-slew/max-cap warnings are driven by the high-fanout top-level reset net (`net1`, 260 pins); switching to a hierarchical macro assembly eliminates those warnings cleanly.*
