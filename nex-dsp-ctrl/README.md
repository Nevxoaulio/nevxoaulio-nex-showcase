# NEX-DSP-Ctrl (Engine 3)

Deterministic real-time DSP and motor-control IP suite hardened on `SKY130` (`sky130_fd_sc_hd`), tagged `dsp-ctrl-v1.0.0`.

## Physical Signoff Summary (`SKY130`)
- **Gate 5 (RTL-to-GDSII):** 7/7 blocks hardened to `.gds`, `.lef`, `.lib` with **7/7 DRC PASS and 7/7 LVS PASS**.
- **Gate 6 (Timing Closure):** Custom SDC (`base_dsp_ctrl.sdc`) applied. **7/7 Hold PASS**; **5/7 blocks** closed with positive `ss_100C_1v60` setup slack.
- See [`SKY130_PHYSICAL_SIGNOFF.md`](./SKY130_PHYSICAL_SIGNOFF.md) for sanitized per-block metrics.

*Note: Proprietary RTL, GDSII, and PDK files are excluded from this public showcase repository.*
