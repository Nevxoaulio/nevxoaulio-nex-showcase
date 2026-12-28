# AMS-AFE: StrongARM Comparator (`v12`) Signoff Summary

- **Target PDK / Flow:** `sky130A`, Magic DRC (`drc(full)`), Netgen LVS, `ngspice` PEX probe
- **Layout & LVS:** `strongarm_comp_flat_v12` frozen at **17 DRC** (`28` `met2.2`, `29` `met1.2`, `3` `via.2`, `3` `met1.1` on `48`-unit base-cell pitch; down from `123`), **`Circuits match uniquely.`** (`11/11` devices, `10/10` nets)
- **Platform Branch & Commits:** `feat/pqc-rot-gate8-top-integration` (`d5eca62` bundle freeze, `7247a74` docs update)
- **Bundle:** `signoff_v12_gds/strongarm_comp_flat_v12.gds` (`91,588` bytes), PEX netlist, LVS outputs, and verified Tcl routing script
- **PVT Caveat:** Probe-level `ngspice` PEX runs (`+5 mV` threshold; `vdiff_max` ~`14.3–15.0 mV`, `t_res_p` ~`0.507 ns`, `t_res_n` out of interval); full rail-to-rail `±0.9 V` regeneration and any `v13` (`≥ 60 u` pitch) rebuild are deferred
