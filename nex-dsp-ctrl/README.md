# NEX-DSP-Ctrl — Precision Motor Control & Real-Time DSP Subsystem

![Status](https://img.shields.io/badge/Status-Gate_5_&_6_SKY130_Signoff-brightgreen)
![DRC/LVS](https://img.shields.io/badge/Macro_Signoff-7%2F7_DRC%2FLVS_PASS-brightgreen)
![Active_Block](https://img.shields.io/badge/foc__svpwm__core-Antenna%2FSlew_Closure-yellow)
![PDK](https://img.shields.io/badge/PDK-SKY130A_(OpenLane_2)-blue)
![Next Milestone](https://img.shields.io/badge/Next_Milestone-Arty_A7_Benchtop_Demo-blue)

---

## 1. Executive Hook

**NEX-DSP-Ctrl** is a deterministic, hardware-accelerated digital signal processing and motor-control silicon subsystem built around **Field-Oriented Control with Space Vector PWM (`foc_svpwm_core`)** and **polyphase FIR filtering (`fir_polyphase`)**. Designed for high-efficiency electric vehicle (EV) traction inverters, industrial servo drives, and precision motion controllers, it eliminates software interrupt jitter and offloads high-frequency current-loop math into a physically closed, foundry-portable RTL macro suite.

---

## 2. The Problem It Solves

Teams designing real-time power electronics and motion-control silicon face three compounding bottlenecks:

- **Deterministic Control-Loop Latency:** General-purpose MCUs running FOC + SVPWM in firmware suffer from ISR jitter, cache misses, and PWM update skew at high switching frequencies (20–100 kHz+ for SiC/GaN inverters), degrading torque ripple and thermal efficiency.
- **High-Order Filtering Overhead:** Real-time polyphase FIR filtering and current/resolver feedback conditioning saturate CPU cycles when co-located with safety monitoring, comms, and diagnostics.
- **Physical Closure & Safety Audit Overhead:** Moving motor-control RTL from bare behavioral simulation to clean, DRC/LVS-verified silicon layouts with deterministic fault-safe shutdown requires significant physical-design and formal-verification effort.

**NEX-DSP-Ctrl** solves this with a pre-hardened, modular DSP/control macro library signed off on **SKY130A** via **OpenLane 2**, structured for direct integration into automotive, industrial, and aerospace SoCs or FPGA benchtop evaluation.

---

## 3. Target Industries & Real-World Applications

- **Automotive, EV & Autonomous Mobility (Sector B):** SiC/GaN traction inverter control (`NEX-SiC-Ctrl`), BLDC/PMSM servo actuators, e-axle drives, and steer-by-wire/brake-by-wire subsystems.
- **Smart Energy, Smart Grids & Industrial Automation (Sector C):** Variable frequency drives (VFDs), CNC/robotics multi-axis servo controllers, grid-tied inverter filtering, and precision instrumentation.
- **Defense & Aerospace (Sector A):** High-reliability actuator control, gimbal stabilization, and deterministic real-time DSP filtering chains.

---

## 4. Strategic & Ecosystem Impact

- **Open-PDK Physical Validation:** Implemented and verified with open-source EDA (**OpenLane 2 / OpenROAD / Magic / Netgen / Yosys / Verilator**) on **SKY130A**, reducing prototyping cost while maintaining clean portability to commercial BCD, FinFET, or FD-SOI nodes.
- **Drop-In Companion for RISC-V & Custom SoCs:** Clean synchronous interfaces allow seamless pairing with safety-critical control processors and dedicated protection FSMs (hardware desaturation, shoot-through lockout, and resolver SPI interfaces).
- **Zero Vendor Lock-In:** Technology-independent SystemVerilog/Verilog RTL with reproducible verification and physical-implementation recipes.

---

## 5. System Integration Snapshot (Architecture & Interfaces)

- **Core Blocks:**
  - `foc_svpwm_core`: Hardware Field-Oriented Control (Clarke/Park transforms, PI current regulators, inverse Park, and Space Vector PWM generation).
  - `fir_polyphase`: Parameterized polyphase FIR filter engine for high-throughput decimation/interpolation and feedback conditioning.
- **Control & Protection Expansion (`NEX-SiC-Ctrl` Companion Path):** Pairs around the frozen `foc_svpwm_core` interface with an ADI AD2S1210-class Resolver-to-Digital Converter (RDC) SPI controller, formal-proven hardware desaturation/shoot-through protection FSM, and IEEE 1801 UPF power-intent checks.
- **Target Evaluation Platform:** Digilent Arty A7-100T FPGA benchtop BLDC/PMSM motor-control demo package.

---

## 6. Deliverables Checklist (Available Under NDA / License)

*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*

- [ ] Synthesizable RTL (`foc_svpwm_core`, `fir_polyphase`, and control wrappers)
- [ ] OpenLane 2 hardening configs, SDC timing constraints, and floorplan scripts (commercial-flow portable)
- [ ] Signoff views (`.gds`, `.lef`, `.def`, `.odb`, `.lib`, `.sdf`, `.spef`, netlists)
- [ ] Self-checking simulation testbenches & formal-verification harnesses
- [ ] Integration guide, register-map documentation, and timing/interface specs
- [ ] Optional Digilent Arty A7-100T FPGA evaluation bitstream & demo package

---

## 7. Roadmap & Readiness

- **Completed Milestones:**
  - Gate 5 & Gate 6 SKY130 signoff (`feat/dsp-ctrl/gate5-integration`, PR #20) with **7/7 DRC/LVS PASS** across signed-off DSP/control macros.
  - Gate 5 missing RTL/formal/metrics artifact sync completed on `main` (`65a5969`, PR #21).
- **Active / Next Milestones:**
  - Final physical-design closure on `foc_svpwm_core` (`gate5_36ns_v3` on `sky130A`) resolving remaining post-route antenna violations and `100C_1v60` max slew/fanout warnings.
  - Complete `NEX-SiC-Ctrl` wrapper integration (RDC SPI + formal desat/shoot-through FSM + UPF 4.0 safe-state checks) and live Arty A7-100T benchtop motor demo.

---

## 8. Verification & Silicon Proof

> **Metric Provenance:** Results below reflect **Physical Implementation & Signoff on `sky130A` (OpenLane 2 / OpenROAD / Magic / Netgen)** as tracked on `nevxoaulio-nex-platform`.

### Signoff Summary

| Verification Gate | Status | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- |
| **Gate 5 & 6 Macro Suite (PR #20)** | **PASSED** | **7/7 DRC/LVS PASS** on `sky130A` | Signoff Measured |
| **Gate 5 RTL / Formal / Metrics Sync (PR #21)** | **PASSED** | Merged to `main` (`65a5969`) | Verified |
| **`foc_svpwm_core` Detailed Route (`gate5_36ns_v3`)** | **IN PROGRESS** | Post-route closure: **38 net / 45 pin antenna violations** remaining | In-Progress PNR |
| **`foc_svpwm_core` Corner Slew / Fanout (`100C_1v60`)** | **WARNING** | Max slew & max fanout violations under active optimization | In-Progress PNR |
| **Silicon / Tape-Out** | **PENDING** | Pre-MPW; not silicon-proven | Pending |

### Known Limitations & Engineering Honesty Notes

- `foc_svpwm_core` (`gate5_36ns_v3`) is still closing its final post-route antenna (38 net / 45 pin) and `100C_1v60` max slew/fanout checks; those numbers are reported transparently until the clean 0-violation run is frozen.
- Commercial tape-out requires final foundry-specific signoff (commercial STA, DRC/LVS, CDC/UPF dynamic checks) on the target process node.

---

## 9. IP & Security Notice

This public README contains sanitized architectural descriptions, physical signoff status, and verification summaries only. **Proprietary RTL source code, internal bus wrappers, commercial foundry PDKs, and licensed third-party assets are strictly excluded.**

*For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact the NEX engineering team.*
