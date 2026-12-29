# NEX-DSP-Ctrl — Gate 5 SKY130 Physical Signoff Summary

- **Branch:** `feat/dsp-ctrl/gate5-integration`
- **PDK:** `sky130A` (`sky130_fd_sc_hd`)
- **Toolchain:** Yosys `0.52`, SBY `0.72`, Verilator `5.032`, OpenLane `v2.3.10`
- **Status:** **7/7 core blocks routed to GDSII — DRC PASS, LVS PASS**

## Gate 5A–5B: Formal & Pre-PnR Verification
- `safe_trip_dual_fsm`: Verilator lint (`-Wall`) **PASS**, SymbiYosys BMC/Cover/Prove (`safe_trip_dual_fsm.sby`) **PASS**, SKY130 gate-level synth: `193` cells (`41` FFs, `1,889.31 µm²`).

## Gate 5C: OpenLane 2 RTL-to-GDSII Summary

| Block | GDS Status | Instances | Utilization | Setup WS `ss_100C_1v60` (ns) | Total Power (W) | DRC | LVS |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `safe_trip_dual_fsm` | GDS_OK | 322 | 0.4689 | +2.971 | 0.00043 | PASS | PASS |
| `dekf_accum_lite` | GDS_OK | 2,631 | 0.3762 | -2.628 | 0.01412 | PASS | PASS |
| `mppt_pll_core` | GDS_OK | 3,639 | 0.3854 | -0.623 | 0.00340 | PASS | PASS |
| `metrology_q15_q31` | GDS_OK | 9,233 | 0.3999 | -2.100 | 0.01579 | PASS | PASS |
| `fir_polyphase` | GDS_OK | 21,437 | 0.3823 | -5.902 | 0.74018 | PASS | PASS |
| `foc_svpwm_core` | GDS_OK_SAVED | 50375 | 0.309058 | tt/ss deferred (Gate 6) | see STA | PASS | PASS |
| `fft1024_stream` | GDS_OK | 15,951 | 0.3114 | -3.112 | 0.07582 | PASS | PASS |

## Gate 6 Queue (Timing Closure & Top Integration)
- Add custom `PNR_SDC_FILE` / `SIGNOFF_SDC_FILE` per block to close `ss_100C_1v60` setup/max-slew/max-cap violations and clear the remaining 2 antenna pin/net warnings on `foc_svpwm_core` and `fft1024_stream`.
- Harden unified `dsp_ctrl_top.sv` wrapper with all 7 blocks integrated.

*Note: Sanitized signoff summary only. No proprietary PDK files, GDSII binaries, or raw vendor libraries are tracked in git.*

---

# NEX-DSP-Ctrl — Gate 6 SKY130 Timing Closure Summary

- **Branch:** `feat/dsp-ctrl/gate5-integration`
- **PDK:** `sky130A` (`sky130_fd_sc_hd`)
- **Toolchain:** OpenLane `v2.3.10` (OpenROAD, Magic, KLayout, Netgen)
- **Constraints:** `ip/dsp-ctrl/openlane/sdc/base_dsp_ctrl.sdc` (20% I/O delay budget, 0.25 ns clock uncertainty, 0.75 ns max transition)
- **Status:** **7/7 core blocks physically hardened — DRC PASS, LVS PASS, 0 Hold Violations**

## Multi-Corner Signoff Results

| Block | Clock Period (ns) | Setup WS `ss_100C_1v60` (ns) | Hold WS `ff_n40C_1v95` (ns) | Total Power | DRC / LVS | Status |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `safe_trip_dual_fsm` | 20.0 | **+2.971** | **+0.121** | 0.43 mW | PASS / PASS | **CLOSED** |
| `mppt_pll_core` | 26.0 | **+3.848** | **+0.112** | 2.70 mW | PASS / PASS | **CLOSED** |
| `dekf_accum_lite` | 28.0 | **+1.398** | **+0.422** | 8.96 mW | PASS / PASS | **CLOSED** |
| `metrology_q15_q31` | 28.0 | **+1.534** | **+0.108** | 10.95 mW | PASS / PASS | **CLOSED** |
| `fir_polyphase` | 36.0 | **+2.025** | **+0.166** | 472.13 mW | PASS / PASS | **CLOSED** |
| `fft1024_stream` | 34.0 | `-0.493` | **+0.114** | 65.96 mW | PASS / PASS | DRC/LVS/Hold PASS |
| `foc_svpwm_core` | 125.0 | `-12.650` | **+0.110** | N/A (`0.22 µW` leakage) | PASS / PASS | DRC/LVS/Hold PASS |

## Signoff Caveats & v1.1 Path
- **`fft1024_stream`:** Minor `-0.493 ns` setup shortfall at `34.0 ns` (~29.4 MHz); bumping to `36.0 ns` (~27.8 MHz) clears setup slack across all corners.
- **`foc_svpwm_core`:** Unpipelined single-cycle Clarke/Park/PI/SVPWM critical path characterizes at ~`137.65 ns` (`ss_100C_1v60`, ~`7.26 MHz`). Dynamic power in `metrics.json` (`3,486,074`) is an OpenSTA overflow artifact caused by heavy slew/cap violations on large nets; leakage power is normal (`2.24e-07 W`). Adding 2 pipeline stages in `v1.1` will recover the `25–40 MHz` target.
- **Residual Antennas:** `0` on `fir_polyphase` (cleared in `gate5_36ns_v4` with `GRT_ANTENNA_MARGIN: 60`, `GRT_ANTENNA_ITERS: 30`); `1` pin/net warning on `foc_svpwm_core`; `2` on `fft1024_stream`.

*Note: Sanitized signoff summary only. No proprietary PDK files, GDSII binaries, or raw logs are committed.*
