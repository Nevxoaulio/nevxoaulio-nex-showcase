# Gate 6 Signoff Notes — `dsp_ctrl_top` (`sky130A`)

- **Frozen Baseline:** `gate6_slew_v23/final` (routed cleanly; `metrics.json`, `v23_slew_pins.txt`, `v23_slew_diode_pins.txt`, and `v23_slew_logic_pins.txt` archived in `gate6_slew_v23_freeze/`).
- **TritonRoute `endFR()` Isolation (`gate6_slew_v24_check`):** Re-running GRT/DRT from `gate6_slew_v23`'s detailed-routing ODB completed without `Signal 11`, confirming the `gate6_slew_v24` segfault in `odb::dbAccessPoint::destroy()` / `updateDbAccessPoints()` came from mutating routed instances in-place (`odb::dbInst_destroy`), not from a tool-level regression on the `v23` database.
- **Max-Slew Disposition (`max_ss_100C_1v60`, 52 cleaned unique pins):**
  - **13 `ANT_V*` diode pins:** Pre-DRT ECO artifacts (including `-2.47 ns` and `-2.05 ns` spikes); defer removal to a pre-routing / post-placement pass rather than post-DRT ODB mutation.
  - **11 macro-bus pins:** `u_metrology_q15_q31/i2_acc_o` (7 bits; 6 with `> 1.1 ns` slew) and `u_foc_svpwm_core/id_meas_o` (4 bits; borderline `0.757–0.840 ns`).
  - **28 residual logic/wire pins:** 26 single `wire*` nets, 1 `u_fir_polyphase` pin, and 1 `input288` pin (after removing the `-0.973190` parser line).
- **Antenna Disposition (12 pins, unchanged in `v24_check`):**
  - **Primary targets (4):** `net2131` (`2.44x`, `met2`), `net1195` (`2.00x`, `met1`), `net1118` (`1.58x`, `met1`), `net107` (`1.39x`, `met1`).
  - **Borderline `met1` (8):** `1.05x–1.26x`; evaluate against `sky130A` signoff waiver criteria or address in a dedicated pre-DRT ECO cycle.
- **Next Gate Owner Action:** Run a single pre-DRT cleanup + targeted driver-sizing pass on `u_metrology_q15_q31/i2_acc_o` and the 4 `> 1.3x` antenna nets only if zero-violation signoff is required before downstream integration.
