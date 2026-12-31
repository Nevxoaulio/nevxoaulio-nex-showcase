# NEX-Avionics-Bus — Dual-Redundant MIL-STD-1553B, ARINC-429 & TMR Actuator Voter (`avionics_bus_top`)

## 1. Executive Hook
**NEX-Avionics-Bus** (`avionics_bus_top`) is a deterministic, DO-254-aligned **avionics data-bus and fault-tolerant actuator-voting subsystem** designed for **Digilent Arty A7-100T (`XC7A100TCSG324-1`)** FPGA validation and ASIC reuse. Integrating a dual-redundant **MIL-STD-1553B** controller (Bus Controller, 31 Remote Terminals, passive Bus Monitor with power-on BIST and fail-safe FSM), a **4× TX / 4× RX ARINC-429** controller (`logic [32:1]`, 12.5/100 kbps, 64×32 FIFOs, label/SDI filtering), a **1553B↔429 GPCU bridge**, and a formally proven **TMR actuator voter**, it ships with a complete **Gate 0–6 DO-254 artifact pack**, **Verilator 5.032 `-Wall` clean RTL**, **SymbiYosys + Z3 formal proofs (`rc=0`)**, and **100% bidirectional RTM traceability (19/19 REQs, 0 orphans)**.

## 2. The Problem It Solves
- **Deterministic Avionics Bus Redundancy:** Dual-bus MIL-STD-1553B failover, Manchester II encoding/decoding, and live bus-loading telemetry must remain predictable under single-bus faults without silent message drops or deadlocks.
- **Fault-Tolerant Actuation Control:** Safety-critical control surfaces require monotonic fault isolation (`TRI_HEALTHY -> DUAL_DEGRADED -> SAFE_FAIL`) backed by formal proofs rather than simulation alone.
- **Audit-Ready DO-254 Traceability:** Aerospace and defense buyers (FAA AC 20-152A, CEMILAC/DGAQA IMTAR-21 Subpart C6) demand automated bidirectional requirements-to-RTL-to-evidence traceability across every verification gate.

## 3. Target Industries & Real-World Applications
- **Defense, Aerospace & UAV Flight Control (Primary):** Mission computers, flight-control computers (FCCs), redundant actuator interfaces, and legacy-to-modern bus bridges.
- **Rotorcraft & eVTOL Avionics:** Deterministic triplex actuator voting and dual-redundant bus monitoring.
- **Hardware-in-the-Loop (HIL) & Benchtop Test Rigs:** Rapid Arty A7-100T internal-loopback validation rigs with fault-injection switches and UART telemetry.

## 4. Strategic & Ecosystem Impact
- **Unified Multi-Bus Bridge:** Connects MIL-STD-1553B and ARINC-429 domains in a single parameterized, lint-clean SystemVerilog subsystem (`avionics_gpcu_bridge`).
- **Formally Verified Safety Core:** The TMR actuator voter (`tmr_actuator_voter`) is proven deadlock-free and safe-state invariant using an external SystemVerilog Assertions (`bind`) file (`formal/tmr_voter_sva.sv`) under SymbiYosys v0.72 + Z3 4.13.3.
- **DO-254 / IMTAR-21 Artifact Readiness:** Structured PHAC-to-HAS documentation (`01` through `08`) with automated CI traceability checking (`scripts/check_rtm.py`).

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Core Sub-Blocks:**
  - `mil1553b_pkg` / `mil1553b_bus_codec` / `mil1553b_core` — Dual-redundant Bus A/B MIL-STD-1553B controller (BC + 31 RT + passive BM), Manchester II codec, auto-failover, power-on BIST, fail-safe FSM, SA 30 wraparound, live bus-loading %.
  - `arinc429_tx_chan` / `arinc429_rx_chan` / `arinc429_top` — 4× TX / 4× RX ARINC-429 controller with 1-indexed `logic [32:1]` slicing, 12.5/100 kbps rates, 64×32 FIFOs, glitch filter, label/SDI filtering, and parity/gap/symbol error counters.
  - `avionics_gpcu_bridge` — Optional MIL-STD-1553B ↔ ARINC-429 subaddress-to-label mapper.
  - `tmr_actuator_voter` — Bit-exact majority (discrete) + MVS with tolerance/persistence (analog/BNR), sticky fault latches, and monotonic `TRI_HEALTHY -> DUAL_DEGRADED -> SAFE_FAIL` FSM.
  - `avionics_bus_top` — Top-level integration wrapper targeting Digilent Arty A7-100T (`XC7A100TCSG324-1`).
- **Clocking & Reset:** Single 24 MHz oversampling bus domain for MIL-STD-1553B and ARINC-429 with 2-FF input synchronizers on serial RX rails and active-low reset (`rst_n`).
- **Target Board I/O (`arty_a7_100t.xdc`):** `clk_100mhz` (E3), `rst_n` (C2), fault-injection switches `sw[3:0]` (A8/C11/C10/A10), status LEDs `led[3:0]` (H5/J5/T9/T10), and 115200 8N1 USB-UART (`D10`/`A9`).

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Synthesizable SystemVerilog RTL (`mil1553b/*`, `arinc429/*`, `bridge/*`, `tmr_voter/*`, `top/*`)
- TMR actuator voter C++ regression & coverage annotation (`tb/tb_tmr_voter.cpp`, `docs/do254/cov_annot/`)
- External SVA `bind` formal harness & SymbiYosys config (`formal/tmr_voter_sva.sv`, `formal/tmr_voter.sby`)
- Digilent Arty A7-100T Vivado batch build & XDC constraints (`fpga/scripts/build_arty_a7.tcl`, `fpga/constraints/arty_a7_100t.xdc`)
- Bidirectional RTM checker (`scripts/check_rtm.py`) and DO-254 artifact pack (`docs/do254/01`–`08`)

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Committed on `main`, commit `b803572`):**
  - **Gates 0–3 & 6 PASS** — Frozen specs, Verilator 5.032 `-Wall` clean RTL, TMR voter C++ regression with coverage, SymbiYosys + Z3 formal proof closure (`rc=0`), and 100% bidirectional RTM traceability (19/19 REQs, 0 orphans).
  - **Gate 4 Scripted** — Vivado batch build (`build_arty_a7.tcl`) and XDC constraints (`arty_a7_100t.xdc`) ready.
- **Next Milestones:**
  - Execute Gate 4 Vivado synthesis/P&R/bitstream generation on a host with Vivado installed.
  - Execute Gate 5 live Tier-1 loopback & fault-injection demo on physical Arty A7-100T hardware.

## 8. Verification & Proof Summary

| Gate | Verification Stage | Status | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| Gate 0 | Spec Freeze & Scaffolding | **PASSED** | `01_PHAC.md`, `02_HDP_HVP_HMP_HCMP.md`, `03_HRD_ICD.md` frozen | Doc Frozen |
| Gate 1 | Core RTL Lint (`avionics_bus_top`) | **PASSED** | Verilator 5.032 `--lint-only -Wall -Wno-DECLFILENAME` (0 errors, 0 warnings) | Lint Clean |
| Gate 2 | TMR Voter C++ Regression & Coverage | **PASSED** | Single-fault masking, persistence latch, `SAFE_FAIL`, authorized clear; `coverage.dat` annotated | Sim Measured |
| Gate 3 | Formal Proof Closure (`tmr_actuator_voter`) | **PASSED** | `sby -f tmr_voter.sby` (`smtbmc z3`, depth 20) — **DONE (PASS, rc=0)** in 1s | Formal Proven |
| Gate 4 | Arty A7-100T Vivado Build | **READY** | `build_arty_a7.tcl` + `arty_a7_100t.xdc` generated; pending local Vivado execution | Script Ready |
| Gate 5 | Live Arty A7-100T Demo | **PENDING** | Pending physical board programming & UART telemetry run | Hardware Pending |
| Gate 6 | DO-254 Artifact Pack & RTM | **PASSED** | `scripts/check_rtm.py` — **19 HRD REQs vs 19 RTM REQs (0 orphans)**; docs `04`–`08` finalized | RTM Verified |

### Known Limitations & Engineering Honesty Notes
- **Pre-Certification Status:** Engineering artifacts are aligned to DO-254, FAA AC 20-152A, and CEMILAC/DGAQA IMTAR-21 Subpart C6 templates only; this IP is **not certified** by any civil or military airworthiness authority.
- **SRAM FPGA SEE/SEU Boundary:** FAA AC 20-152A does not cover SEE/SEU. Flight-grade SRAM FPGA deployment requires pairing this TMR voter logic with BRAM ECC/scrubbing or moving to radiation-hardened silicon.
- **Vivado Execution Boundary:** Gate 4 (`build_arty_a7.tcl`) is scripted and ready but not yet executed in this WSL environment because `vivado` is not on the WSL `$PATH`.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal bus wrappers, commercial foundry PDKs, and licensed third-party assets are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
