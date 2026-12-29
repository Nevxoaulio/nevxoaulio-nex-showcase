# NEX-AMS-AFE — Precision Analog & Mixed-Signal Front-End Macro (SKY130A)

![Status](https://img.shields.io/badge/Status-v1.1.0_Baseline_+_StrongARM_v12_Frozen-brightgreen)
![LVS](https://img.shields.io/badge/StrongARM_v12_LVS-Unique_Match_(11%2F11)-brightgreen)
![DRC](https://img.shields.io/badge/StrongARM_v12_DRC-17_Waived_(48u_Pitch)-yellow)
![PDK](https://img.shields.io/badge/PDK-SKY130A_(Magic_/_Netgen_/_ngspice)-blue)
![Next Milestone](https://img.shields.io/badge/Next_Milestone-v13_0--DRC_&_Full_R%2BC_PEX-blue)

---

## 1. Executive Hook

**NEX-AMS-AFE** is an open-PDK **analog and mixed-signal front-end (AMS-AFE) subsystem** on **SkyWater 130nm (`sky130A`)**, integrating precision voltage/thermal references (**Bandgap, PTAT, 1.50 V LDO**), high-speed sensing/conversion building blocks (**StrongARM dynamic comparator, TG CDAC sampling switch, 2-Stage Miller OTA PGA**), and high-resolution delta-sigma readout (**`DSM1` / `DSM2 + sinc3`**). It provides a transparent, corner-verified foundation for precision sensing, low-voltage telemetry, and mixed-signal SoC integration—with physical layout, Netgen LVS, and probe-level PEX workflows proven end to end.

---

## 2. The Problem It Solves

Teams integrating analog/mixed-signal sensing into custom SoCs face three recurring bottlenecks:

- **Hidden Schematic-to-Silicon Gaps:** Many open-source analog blocks publish ideal schematic waveforms without reporting `tt`/`ff`/`ss` corner spreads, non-ideal `kT/C` + finite-`A0` degradation, or real DRC/LVS/PEX signoff trade-offs.
- **Reference & Supply Sensitivity:** Precision ADC readout requires stable voltage references, low-dropout regulation, and thermal trip anchors across `-40 °C` to `+125 °C` without burning excessive quiescent current.
- **Long Mixed-Signal Signoff Loops:** Moving analog sub-blocks from schematic to matched layout, clean Netgen LVS, Magic R+C extraction, and repeatable `ngspice` corner verification requires disciplined scripting and strict waiver tracking.

**NEX-AMS-AFE** solves this with reproducible `ngspice` corner baselines across Gates 1–3 and a frozen, LVS-clean physical signoff bundle for the **StrongARM comparator (`v12`)**, keeping every waiver and deferred gate explicitly documented.

---

## 3. Target Industries & Real-World Applications

- **Defense, Aerospace & Strategic Microelectronics (Primary — Sector A):** Low-voltage sensor conditioning, precision thermal monitoring (`150 °C` trip anchor), and mixed-signal pathfinder IP for sovereign SoCs and space/avionics telemetry.
- **Automotive, EV & Autonomous Mobility (Secondary — Sector B):** Low-voltage sensing macros for BMS/powertrain telemetry and actuator/sensor conditioning *(explicitly scoped as low-voltage CMOS sensing, not high-voltage BCD stack monitoring)*.
- **Smart Energy & Industrial Automation (Secondary — Sector C):** Precision `4–16 kSPS` instrumentation readout, temperature protection, and industrial edge sensing.

---

## 4. Strategic & Ecosystem Impact

- **100% Open-Source Analog EDA Flow:** Built and verified with **Magic**, **Netgen**, **Xschem**, and **`ngspice`** on **`sky130A`**, removing proprietary PDK/tool lock-in for early prototyping and academic/startup collaboration.
- **Transparent Engineering Provenance:** Separates schematic/behavioral metrics, probe-level PEX runs, and deferred full R+C signoff—no overstated silicon claims.
- **MPW Pathfinder Ready:** Structured for straightforward evaluation on open-source multi-project wafer (MPW) shuttles (such as **ChipFoundry chipIgnite** or **wafer.space**) once remaining blocks reach `0 DRC / LVS clean / full R+C PVT`.

---

## 5. System Architecture Snapshot

- **Gate 1 — References, Power & Thermal:**
  - **Bandgap Reference (`VREF`):** `1.2558 V` (`tt`), `25.40 ppm/°C` (`-40` to `+125 °C`), `0.694 mV/V` line regulation (`1.62–1.98 V` @ `27 °C`).
  - **PTAT Thermal Sensor:** `dVBE = 77.75 mV` (`tt`) at `150 °C` trip anchor.
  - **LDO (`1.50 V`, `0–10 mA`, `w=800u, l=0.5u, nf=80`):** `162.89 mV` (`tt`) dropout at `10 mA`; `0.756 mV` (`tt`) load regulation.
- **Gate 2 — Dynamic Sensing & Amplification:**
  - **StrongARM Dynamic Comparator (`strongarm_comp_flat_v12`):** Frozen GDSII bundle (`91,588` bytes), unique Netgen LVS (`11/11` devices, `10/10` nets), schematic delay `308.0 ps` (`tt`) @ `1 mV` overdrive.
  - **TG CDAC Sampling Switch:** Settling error `< 1e-12 mV` (`2.048 pF`, `50 ns`) across `tt`/`ff`/`ss`.
  - **2-Stage Miller OTA PGA:** `A0 = 75.98 dB`, `GBW = 18.93 MHz` (`CL = 2.048 pF`), `PM = 111.6°` (`tt`).
- **Gate 3 — Delta-Sigma Readout:**
  - **`DSM1 + sinc3`:** `84.63 dB` / `13.77 bits` (`OSR = 1024`, `4 kSPS`, quantization-only).
  - **`DSM2 + sinc3` (Non-Ideal, `A0 = 75.98 dB`, `Cs = 2.048 pF` `kT/C` @ `27 °C`):** `100.33 dB` / `16.37 bits` (`OSR = 256`, `16 kSPS`); `112.13 dB` / `18.33 bits` (`OSR = 1024`, `4 kSPS`).

---

## 6. Deliverables Checklist (Available Under NDA / License)

*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*

- [ ] Xschem schematics, `ngspice` corner/PVT testbenches, and behavioral `DSM2 + sinc3` models
- [ ] Frozen `strongarm_comp_flat_v12` physical bundle (`.mag`, `.gds`, `.spice` PEX netlist, LVS outputs, verified Tcl routing script)
- [ ] Corner characterization logs (`tt` / `ff` / `ss`, `-40 °C` to `+125 °C`)
- [ ] Integration guide and interface/pin documentation
- [ ] Planned: `v13` `0`-DRC rebuild, full-chip layout + Magic R+C extraction, and `N = 200` Monte Carlo mismatch pack

---

## 7. Verification & Signoff Matrix

> **Metric Provenance:** All Gate 1–3 numbers below are **Schematic / Behavioral** unless explicitly marked **Physical Layout / PEX Probe**. Nothing in this macro is silicon-proven yet.

| Sub-Block | Key Metric | Schematic / Behavioral (`tt`) | Corner Spread (`ff` – `ss`) | Post-Layout / PEX | Silicon |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Gate 1: Bandgap Reference** | `VREF` @ `27 °C` | `1.2558 V` | `1.2516 - 1.2594 V` | Pending | Pending |
| **Gate 1: Bandgap Reference** | Tempco (`-40` to `+125 °C`) | `25.40 ppm/°C` | `24.99` (`ff`) / `35.38` (`ss`) | Pending | Pending |
| **Gate 1: Bandgap Reference** | Line Reg (`1.62–1.98 V` @ `27 °C`) | `0.694 mV/V` | `0.689` (`ff`) / `0.694` (`ss`) | Pending | Pending |
| **Gate 1: PTAT Thermal Sensor** | `dVBE` @ `150 °C` trip anchor | `77.75 mV` | `77.66 - 77.76 mV` | Pending | Pending |
| **Gate 1: LDO (`1.50 V`, `0–10 mA`)** | Dropout @ `10 mA` / Load Reg | `162.89 mV` / `0.756 mV` | `146.92–182.13 mV` / `0.738–0.772 mV` | Pending | Pending |
| **Gate 2: StrongARM Comparator** | Decision delay @ `1 mV` ovd | `308.0 ps` | `209.6` (`ff`) / `489.4` (`ss`) | **`v12` frozen (`41ae926`, PR #24):** LVS unique (`11/11`, `10/10`); **`17` DRC waived** (`48u` pitch); PEX probe `+5 mV` cross (`vdiff_max` ~`14.3–15.0 mV`, `t_res_p` ~`0.507 ns`, `t_res_n` OOR) | Pending |
| **Gate 2: TG CDAC Switch** | Settling error (`2.048 pF`, `50 ns`) | `< 1e-12 mV` | Passed `tt` / `ff` / `ss` | Pending | Pending |
| **Gate 2: 2-Stage Miller OTA** | `A0` / `GBW` / `PM` (`CL=2.048 pF`) | `75.98 dB` / `18.93 MHz` / `111.6°` | `75.72–75.22 dB` / `20.98–16.56 MHz` / `112.1°–110.8°` | Pending | Pending |
| **Gate 3: `DSM1 + sinc3`** | SNDR / ENOB (`OSR=1024`, `4 kSPS`) | `84.63 dB` / `13.77 bits` | Quantization-only | Pending | Pending |
| **Gate 3: `DSM2 + sinc3` (Non-Ideal)** | SNDR / ENOB (`OSR=256`, `16 kSPS`) | `100.33 dB` / `16.37 bits` | `+0.33 dB` vs. `100 dB` ref | Pending | Pending |
| **Gate 3: `DSM2 + sinc3` (Non-Ideal)** | SNDR / ENOB (`OSR=1024`, `4 kSPS`) | `112.13 dB` / `18.33 bits` | `+12.13 dB` vs. `100 dB` ref | Pending | Pending |

### Known Limitations & Next Steps to 100% Tape-Out Readiness

- **`strongarm_comp` `v12` Waiver:** Carries **17 DRC violations** (`met2.2`, `met1.2`, `via.2`, `met1.1`) capped by the `48`-unit base-cell pitch. A **`v13` (`≥ 60u` pitch) rebuild** is required for `0 DRC`.
- **PEX Scope:** Current StrongARM PEX is a probe-level `+5 mV` crossing check (`t_res_n` out of interval). Full rail-to-rail `±0.9 V` PVT closure and `N = 200` Monte Carlo mismatch runs remain pending.
- **Remaining Sub-Blocks:** Bandgap, PTAT, LDO, TG CDAC, and Miller OTA still require common-centroid/guard-ring physical layout, `0`-DRC/LVS signoff, and Magic full R+C extraction (`cthresh 0`, `rthresh 0`).

---

## 8. IP & Security Notice

This public README contains sanitized architectural descriptions, simulation/corner baselines, and physical signoff summaries only. **Proprietary layouts, internal testbenches, commercial PDKs, and licensed third-party assets are strictly excluded.**

*For licensing, evaluation access, or custom mixed-signal integration inquiries, contact the NEX engineering team.*
