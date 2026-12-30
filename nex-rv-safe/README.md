# NEX-RV-Safe Engine 1 — Functional Safety SoC Macro (`rv_safe_soc_top`)

![Status](https://img.shields.io/badge/Status-GDSII_Signed--Off_(SKY130A)-brightgreen)
![DRC](https://img.shields.io/badge/Magic_%2B_KLayout_DRC-0_Errors-brightgreen)
![LVS](https://img.shields.io/badge/Netgen_LVS-Unique_Match-brightgreen)
![Antenna](https://img.shields.io/badge/Antenna-0_Violations-brightgreen)
![Timing](https://img.shields.io/badge/STA_9_Corners-0_Setup_/_0_Hold-brightgreen)
![Verification](https://img.shields.io/badge/Formal_%2B_APB3_Sim-PASSED-brightgreen)
![Next Milestone](https://img.shields.io/badge/Next_Milestone-NEX--AutoSafe_/_MPW-blue)

---

## 1. Executive Hook

**NEX-RV-Safe Engine 1** (`rv_safe_soc_top`) is a silicon-hardened, open-ISA functional safety island macro designed to monitor, detect, vote on, and safely escalate hardware faults in safety-critical RISC-V SoCs. Combining **Dual-Core Lockstep (DCLS)**, **Triple Modular Redundancy (TMR) voting**, a **windowed watchdog timer (WDT)**, **sticky error aggregation**, and a standard **APB3 CSR interface**, it provides the foundational safety-island IP core for **ISO 26262 (ASIL-D)** automotive systems, **DO-254** avionics, and **IEC 61508** industrial controllers—already signed off through **Magic DRC, KLayout DRC, Netgen LVS, Antenna, 9-corner STA, formal proofs, and APB3 simulation** on SKY130A.

---

## 2. The Problem It Solves

Engineering teams building safety-critical silicon face three major schedule and certification bottlenecks:

- **Silent Data Corruption & Transient Faults:** Radiation, voltage droop, aging, and EMI can flip bits inside processors and control loops without crashing the system—unacceptable in EV traction, steer/brake-by-wire, avionics, or grid protection.
- **High Cost of Retrofitting Safety:** Bolting lockstep comparators, triple-redundant voters, and deterministic fault-escalation trees onto an existing SoC late in the cycle creates severe timing closure and verification risk.
- **Lack of Transparent, Auditable Safety IP:** Tier-1 OEMs and defense buyers increasingly require clean, formally proven safety mechanisms with traceable RTL-to-GDSII signoff rather than opaque black-box blobs.

**NEX-RV-Safe Engine 1** delivers a compact, drop-in, pre-hardened safety island (`620 × 620 µm` on SKY130A) that decouples functional safety monitoring from the host application processor.

---

## 3. Target Industries & Real-World Applications

- **Automotive, EV & Autonomous Mobility (Sector B — Primary):** Foundational safety-island IP for **`NEX-AutoSafe`**, targeting domain controllers, EV inverter/BMS supervisors, ADAS compute nodes, and zonal SDV architectures aligned with **ISO 26262**.
- **Defense, Aerospace & Strategic Microelectronics (Sector A — Secondary):** Radiation-resilient voting and lockstep fault detection for flight-control computers, actuator voters, and mission-critical payloads aligned with **DO-254**.
- **Smart Energy & Industrial Automation (Sector C — Tertiary):** Deterministic hardware fault escalation and watchdog supervision for grid protection relays, safety PLCs, robotics, and motor drives aligned with **IEC 61508**.

---

## 4. Strategic & Ecosystem Impact

- **Foundation of `NEX-AutoSafe` (Sector B Crown Jewel):** Rather than building an automotive safety island from scratch, `rv_safe_soc_top` serves as the frozen, silicon-hardened safety core ready to be paired with **Shakti C-Class**, **ECC SRAM**, and **NEX-PQC-RoT** (for AIS-189/190 signed OTA and HSM identity).
- **Open-PDK Tape-Out Validation:** Physically closed end-to-end using open-source EDA (**OpenLane 2.3.10 / OpenROAD / Magic / KLayout / Netgen**) on **SKY130A**, proving zero-error manufacturability while remaining fully portable to commercial foundry PDKs (BCD / FinFET / FD-SOI).
- **Firmware-Ready Out of the Box:** Ships with an APB3 register interface (`0x1000` aperture), live raw-fault visibility (`RAW_FAULT` at `0x20`), sticky status/W1C recovery, and both **C** and **`#![no_std]` Rust** driver support.

---

## 5. System Integration Snapshot (Architecture & Interfaces)

- **Core Sub-Blocks:**
  - `rv_safe_dcls_top` — Dual-Core Lockstep (DCLS) comparator and fault-injection interface (`dcls_inject_err_mask_i`).
  - `rv_safe_tmr_voter` — Triple Modular Redundancy (TMR) 64-bit majority voter with per-lane error flags (`tmr_err_a/b/c_o`).
  - `rv_safe_windowed_wdt` — Programmable windowed watchdog timer with key-protected kick (`0x5A5A_A5A5`).
  - `rv_safe_err_agg` — Sticky fault aggregator driving dual escalation outputs (`irq_o` and `fatal_o`).
  - `rv_safe_apb_csr` — Standard APB3 register slave (`0x1000` address aperture) with W1C clearing and hardware ID (`IP_ID = 0x52565331` / `"RVS1"`).
- **Physical Footprint (SKY130A):** Top-level macro **`620 × 620 µm` (0.384 mm²)** on `sky130_fd_sc_hd`.
- **Clocking & Timing:** Synchronous single-clock domain targeting **`15.0 ns` (66.67 MHz)** on SKY130A with **0 Setup / 0 Hold violations across all 9 corners**.

---

## 6. Deliverables Checklist (Available Under NDA / License)

*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*

- [ ] Synthesizable SystemVerilog RTL (`rv_safe_soc_top` + all safety sub-blocks)
- [ ] OpenLane 2 hardening recipes, SDC constraints, and floorplan configs
- [ ] Multi-corner signoff views (`.gds`, `.nl.v`, `.lef`, `.def`, `.odb`, `.lib`, `.sdf`, `.spef`)
- [ ] SymbiYosys formal verification scripts & Yosys EQY equivalence proofs
- [ ] Verilator APB3 SoC functional verification testbench (`tb_rv_safe_soc_top.sv`)
- [ ] C and `#![no_std]` Rust register-access drivers & integration guide

---

## 7. Roadmap & Readiness

- **Current Milestone (Completed & Frozen):**
  - **`rv-safe-v2.1.0`** — Physical implementation & foundry-grade signoff (`RUN_2026-12-28_21-00-21`).
  - **`rv-safe-v2.2.0`** — APB3 SoC functional verification & verified W1C fault-clear recovery (`tb_rv_safe_soc_top.sv`).
- **Next Milestones (Chip-Level / `NEX-AutoSafe` Integration):**
  - Integrate into a top-level padframe/MPW harness with seal ring, die ID, real pad `VSRC_LOC_FILES`, and `mpw_precheck` for shuttle submission.
  - Optional post-route gate-level simulation (GLS) and buffering of high-fanout nets (`dcls_en`, async reset tree) for zero transition warnings.
  - Layer `NEX-AutoSafe` system collateral on top: Shakti C-Class + ECC SRAM wrapper, `NEX-PQC-RoT` HSM hookup, gate-level fault-injection campaign, and ISO 26262 FMEDA (SPFM/LFM/PMHF) + ASPICE 4.0 HWE.1–HWE.4 pack.

---

## 8. Verification & Silicon Proof

> **Metric Provenance:** Results below are **Physical Signoff (Post-PNR, OpenLane 2.3.10 on `sky130A`)**, **Formal Proofs (SymbiYosys + Yosys EQY)**, and **RTL Functional Simulation (Verilator 5.032)**.

### Physical Signoff Summary — `rv_safe_soc_top` (`rv-safe-v2.1.0` / `RUN_2026-12-28_21-00-21`)

| Verification Gate | Status | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- |
| **Magic DRC** | **PASSED** | **0 errors** across `620 × 620 µm` die | Signoff Measured |
| **KLayout DRC** | **PASSED** | **0 errors** across `620 × 620 µm` die | Signoff Measured |
| **Netgen LVS** | **PASSED** | **Circuits match uniquely** (`lvs.netgen.rpt`) | Signoff Measured |
| **Antenna Check** | **PASSED** | **0 net / 0 pin violations** | Signoff Measured |
| **Setup Timing** | **PASSED** | **0 violations across all 9 corners** (`15.0 ns`) | Signoff Measured |
| **Hold Timing** | **PASSED** | **0 violations across all 9 corners** | Signoff Measured |
| **Formal Proofs (`v1.3.0`)** | **PASSED** | **4/4 SymbiYosys proofs** + **Yosys EQY `Q.E.D.`** (177/177 outputs) | Formal Verified |
| **Max Slew / Max Cap** | **WARNING** | Slew (8 corners) / Cap (4 corners) on high-fanout nets (`dcls_en`, 264 pins; async reset tree) — non-blocking for macro signoff | Signoff Measured |

### APB3 SoC Functional Verification (`rv-safe-v2.2.0` — Verilator 5.032)

| Register / Signal | Observed Value | Verification Result |
| :--- | :--- | :--- |
| **`IP_ID` (`0x1C`)** | `0x52565331` (`"RVS1"`) | APB3 read path and hardware identity CSR match |
| **`RAW_FAULT` (`0x20`)** | `0x00000040` | Live TMR single-bit fault propagated cleanly into CSR space |
| **`ERR_STATUS` (`0x04`)** | `0x00000302` | Sticky aggregation latched; `irq_o=1`, `fatal_o=1` |
| **`ERR_STATUS` after W1C (`0x08`)** | `0x00000000` | Sticky faults cleared cleanly once live TMR stimulus deasserted |

Simulation completed cleanly in **`0.001 s`** (`$finish at 705ns`).

### Known Limitations & Engineering Honesty Notes

- `rv_safe_soc_top` is a **standalone hardened IP macro**, not a bare-die tapeout package. MPW foundry submission requires top-level padframe/harness integration, ESD/power pads, seal ring, and `mpw_precheck`.
- `VSRC_LOC_FILES` was omitted in the standalone macro run due to an OpenROAD `[PSM-0075]` format mismatch; default power-grid IR drop analysis ran cleanly and should be re-run with real pad coordinates during full-chip integration.
- Claiming full ISO 26262 ASIL-D certification requires chip-level FMEDA, gate-level fault-injection campaigns, and accredited third-party safety assessment on the target foundry node.

---

## 9. IP & Security Notice

This public README contains sanitized architectural descriptions, physical signoff metrics, and verification summaries only. **Proprietary RTL source code, internal bus wrappers, commercial foundry PDKs, and licensed third-party assets are strictly excluded.**

*For licensing, evaluation access, or custom ASIC integration inquiries, contact the NEX engineering team.*
