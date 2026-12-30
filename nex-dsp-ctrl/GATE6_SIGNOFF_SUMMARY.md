# NEX-DSP-Ctrl — Gate 6 SKY130 Timing Closure Summary

- **Branch:** `feat/dsp-ctrl/gate5-integration` (showcase sync: `main` @ `1d48a93`)
- **PDK:** `sky130A` (`sky130_fd_sc_hd`)
- **Toolchain:** OpenLane `v2.3.10` (OpenROAD, Magic, KLayout, Netgen)
- **Constraints:** `ip/dsp-ctrl/openlane/sdc/base_dsp_ctrl.sdc` (20% I/O delay budget, 0.25 ns clock uncertainty, 0.75 ns max transition)
- **Status:** **7/7 core blocks physically hardened — DRC PASS, LVS PASS, 0 Hold Violations**; top-level `dsp_ctrl_top` **FROZEN** at `gate6_slew_v23` (`gate6_slew_v23_freeze/`)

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
| `dsp_ctrl_top` (`gate6_slew_v23`) | — | Triage frozen | — | See `metrics.json` | Clean route / triage | **FROZEN (Pending Waiver/ECO)** |

## Signoff Caveats & v1.1 Path
- **`fft1024_stream`:** Minor `-0.493 ns` setup shortfall at `34.0 ns` (~29.4 MHz); bumping to `36.0 ns` (~27.8 MHz) clears setup slack across all corners.
- **`foc_svpwm_core`:** Unpipelined single-cycle Clarke/Park/PI/SVPWM critical path characterizes at ~`137.65 ns` (`ss_100C_1v60`, ~`7.26 MHz`). Dynamic power in `metrics.json` (`3,486,074`) is an OpenSTA overflow artifact caused by heavy slew/cap violations on large nets; leakage power is normal (`2.24e-07 W`). Adding 2 pipeline stages in `v1.1` will recover the `25–40 MHz` target.
- **Top-Level `dsp_ctrl_top` (`gate6_slew_v23`):** Retains **12 post-DRT antenna pins** (`net2131` `2.44x` on `met2`, `net1195` `2.00x`, `net1118` `1.58x`, `net107` `1.39x`, plus 8 `met1` pins at `1.05x–1.26x`) and **52 cleaned `max_ss_100C_1v60` slew pins** (13 legacy `ANT_V*` diode artifacts, 11 macro-bus pins across `metrology_q15_q31/i2_acc_o` and `foc_svpwm_core/id_meas_o`, 28 residual logic/wire pins).
- **Routing / ECO Caveat:** In-place `dbInst_destroy` on a post-DRT ODB leaves dangling access-point references that trigger `Signal 11` in TritonRoute's `endFR()` (`gate6_slew_v24_check` confirmed the `v23` routed ODB is clean); any diode pruning must be done pre-routing.
- **Residual Antennas (Macro-Level):** `0` on `fir_polyphase` (cleared in `gate5_36ns_v4` with `GRT_ANTENNA_MARGIN: 60`, `GRT_ANTENNA_ITERS: 30`); `1` pin/net warning on `foc_svpwm_core`; `2` on `fft1024_stream`.

*Note: Sanitized signoff summary only. No proprietary PDK files, GDSII binaries, or raw logs are committed.*
