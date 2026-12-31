# NEX-Digital-BMS — Dual-Mode EKF SoC Estimator, Safety Contactor FSM & isoSPI/CAN-FD Companion (`digital_bms_top`)

## 1. Executive Hook
**NEX-Digital-BMS** (`digital_bms_top`) is a deterministic, ASPICE 4.0 (HWE.1–HWE.4) and ISO 26262 Part 5 aligned **Digital Battery Management System (BMS) Safety Companion** targeting **SKY130A (`sky130_fd_sc_hd`)** ASIC implementation and EV/ESS validation. Integrating a **dual-mode Coulomb Counting + 1-state fixed-point ECM EKF SoC estimator**, a formally proven **cell-fault and contactor protection FSM**, a **bidirectional isoSPI host controller** (up to 31 stacked HV AFEs with 15-bit PEC `0x4599`), an **ISO 11898-1:2015/2024 CAN-FD controller**, **wireless-BMS anti-replay framing**, an **immutable BPAN/Battery Aadhaar register block**, and a **CDC-safe Sector A 12-bit SAR ADC wrapper** behind a unified **APB3 slave (`0x4000_0000`)**, it ships with **Verilator 5.032 `-Wall` clean RTL**, **SymbiYosys formal proofs (`rc=0`)**, **bit-accurate EKF verification (`0.027%` max SoC diff)**, and **complete Stage 1–6 verification and documentation artifacts**.

## 2. The Problem It Solves
- **Bounded-Error SoC Estimation in Fixed-Point Hardware:** Offloading continuous Coulomb Counting and EKF OCV correction into deterministic hardware with a single shared MAC FSM keeps pack SoC estimates tightly bounded (`1.18%` golden RMSE, `18` Q16 LSBs RTL-vs-golden) without relying on floating-point MCU loops.
- **Deterministic Contactor Safety & Fault Isolation:** Critical EV pack faults (OV, UV, OCC, OCD, SC, OT, UT, imbalance, open-wire, WDT, clock-loss, ECC/parity) must drive all contactors (`prechg_en`, `main_pos_en`, `main_neg_en`) to a safe-open state (`0`) proven mathematically rather than by simulation alone.
- **Regulatory & Lifecycle Readiness:** Global OEM/Tier-1 programs and Indian MoRTH/AIS mandates (**AIS-189**, **AIS-190**, and **BPAN** starting April 2028; final format per **AIS-227**) demand immutable battery identity registers, anti-rollback firmware versioning, wireless anti-replay security hooks, and clear hardware traceability.

## 3. Target Industries & Real-World Applications
- **Electric Vehicles & Commercial EVs (Primary):** 400 V / 800 V traction battery packs, smart junction boxes, and master BMS safety companion ICs.
- **Stationary Energy Storage Systems (BESS):** Grid-scale lithium-ion rack monitoring with bidirectional isoSPI redundancy and immutable lifecycle audit logging.
- **2-Wheeler / 3-Wheeler & Light EVs:** Compact BMS safety controllers with built-in BPAN/Battery Aadhaar identity registers and anti-rollback firmware governance.

## 4. Strategic & Ecosystem Impact
- **Unified Multi-Domain Safety Companion:** Consolidates estimation, protection, isolated HV AFE comms, vehicle bus, wireless security, and regulatory identity into a single APB3-mapped SystemVerilog subsystem (`digital_bms_top`).
- **Formally Verified Contactor FSM:** `bms_safety_fsm` is proven safe-state default, mutually exclusive (`prechg_en` vs `main_pos_en`), and deadlock-free under SymbiYosys (`bmc`, `prove`, `cover` via Yices, `rc=0`).
- **Standards-Aligned Engineering Package:** Complete `docs/` suite (`DATASHEET.md`, `REGISTER_MAP.md`, `ASPICE_TRACEABILITY.md`) mapped cleanly across `BMS-REQ-001` through `BMS-REQ-008`.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Core Sub-Blocks:**
  - `bms_coulomb_ekf_top.sv` — Continuous signed Coulomb Counting + iterative 1-state fixed-point ECM EKF with 16-entry OCV-vs-SoC LUT, linear interpolation, single shared MAC FSM, and pack health/thermal registers (`v_cell_min`, `v_cell_max`, `delta_v_imbal`, cycle/energy counters).
  - `bms_safety_fsm.sv` — Deterministic protection FSM enforcing OV, UV, OCC, OCD, SC, OT, UT, imbalance, open-wire, WDT, clock-loss, and parity/ECC faults; all contactor outputs default to `0` (safe open).
  - `bms_isospi_host.sv` — Bidirectional LTC6820/ADBMS1818-compatible isoSPI daisy-chain controller (up to 31 devices), 15-bit PEC CRC (`0x4599`, init `0x0010`), broken-wire timeout detection, and Port B reverse switchover hook.
  - `bms_canfd_ctrl.sv` — ISO 11898-1:2015/2024 CAN-FD controller with Auto/Fixed TDC & SSP registers, hardware RX ID mask filtering, 2-slot TX priority mailbox (`MB0` DTC > `MB1` telemetry), and loopback hook.
  - `bms_wbms_security.sv` — Per-node monotonic nonce anti-replay checks with key-slot isolated external HSM/SE authentication interface.
  - `bms_bpan_regs.sv` — 168-bit (21-char) OTP-lockable BPAN ID register, 256-bit metadata hash, monotonic AIS-190 anti-rollback firmware version, lifecycle counters, and rolling audit digest.
  - `bms_sar_adc_wrapper.sv` — CDC-safe Sector A 12-bit SAR ADC wrapper (toggle + 3-FF sync), 8-channel round-robin mux sequencer, offset calibration, digital window comparator, and 16-entry synchronous FIFO.
  - `digital_bms_top.sv` — Top-level APB3 slave (`0x4000_0000` base, single-cycle `pready = 1`, `pslverr = 0`) with unified active-low interrupt aggregators (`irq_safety_n`, `irq_comms_n`).
- **Clocking & Reset:** Dual asynchronous domains — `clk_sys` (`80 MHz`, `12.5 ns`, `rst_sys_n`) and `clk_adc` (`10 MHz`, `100.0 ns`, `rst_adc_n`) — crossed via toggle-handshake + 3-stage flip-flop synchronizer.
- **Target PDK & PnR Config (`pnr/`):** OpenLane 2 configuration (`config.json`) targeting `sky130A` (`sky130_fd_sc_hd`) with async clock-group SDC constraints (`digital_bms_top.sdc`).

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are maintained privately and licensed separately under NDA:*
- Synthesizable SystemVerilog RTL (`rtl/*.sv` — 7 IP blocks + `digital_bms_top.sv`)
- Bit-accurate Python/NumPy golden EKF model (`model/ekf_golden_model.py`) and generated vectors (`sim/ekf_vectors.hex`)
- SymbiYosys formal harness and proof script (`formal/bms_safety_fsm_formal.sv`, `formal/bms_safety_fsm.sby`)
- Standalone & top-level self-checking testbenches (`sim/tb_ekf_golden.sv`, `sim/tb_isospi_fault.sv`, `sim/tb_canfd_loopback.sv`, `sim/tb_digital_bms_top.sv`, `sim/tb_apb_top.sv`, `sim/sar_adc_sector_a_behav.sv`)
- OpenLane 2 SKY130A config, SDC constraints, and CDC/RDC pre-check script (`pnr/config.json`, `pnr/digital_bms_top.sdc`, `scripts/check_cdc_basic.py`)
- Documentation package (`docs/DATASHEET.md`, `docs/REGISTER_MAP.md`, `docs/ASPICE_TRACEABILITY.md`)

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Pushed on `main` — Private `7de373e` / Showcase `95cfada`):**
  - **Stages 1–6 Complete & PASS** — All RTL lint/elab, Python golden EKF, bit-accurate EKF RTL check, SymbiYosys formal proofs, isoSPI/CAN-FD/APB3 unit & integration testbenches, OpenLane 2 config/SDC, structural CDC pre-checks, and ASPICE docs finalized.
- **Next Milestones:**
  - Execute full OpenLane 2 `sky130A` RTL-to-GDS physical implementation (placement, CTS, routing, Magic DRC, Netgen LVS).
  - Run commercial CDC/RDC signoff (Synopsys SpyGlass CDC/RDC or Siemens Questa CDC/RDC) prior to silicon tape-out.
  - Finalize commercial CAN-FD licensing path (Bosch protocol license vs. external SPI CAN-FD controller) prior to production release.

## 8. Verification & Proof Summary

| Stage | Verification Gate | Status | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| Stage 1 | Core RTL Lint & Elaboration | **PASSED** | Verilator 5.032 `--lint-only -Wall` + Yosys native elab clean across all 9 modules | Lint Clean |
| Stage 2 | EKF Golden Model (`ekf_golden_model.py`) | **PASSED** | Dynamic discharge/regen pulse profile: `RMSE = 1.18%`, `MaxAbs = 0.0942` | Model Verified |
| Stage 2 | Formal Safety Proofs (`bms_safety_fsm`) | **PASSED** | SymbiYosys `bmc`, `prove`, `cover` via Yices — **PASS (`rc=0`)**, invariants (a)–(d) | Formal Proven |
| Stage 3 | Bit-Accurate EKF RTL (`tb_ekf_golden.sv`) | **PASSED** | 60-step vector match vs Python golden: `max_lsb_diff = 18` Q16 (`0.027%` SoC) | Sim Measured |
| Stage 3 | isoSPI Fault Injection (`tb_isospi_fault.sv`) | **PASSED** | Valid PEC (`0x4599`), bit-flip PEC error detection, broken-wire timeout | Sim Measured |
| Stage 3 | CAN-FD Loopback (`tb_canfd_loopback.sv`) | **PASSED** | MB0 DTC priority, internal loopback, RX ID mask filter | Sim Measured |
| Stage 4 | APB3 Top-Level Integration (`tb_apb_top.sv`) | **PASSED** | `ID_VER` (`0xB050_0100`), EKF seed, Safety FSM `RUN`, ADC FIFO capture | Sim Measured |
| Stage 5 | SKY130A PnR & CDC Pre-Check | **PASSED** | `pnr/config.json` valid JSON; `scripts/check_cdc_basic.py` **5/5 PASS** | Pre-Check Clean |
| Stage 6 | Documentation & ASPICE 4.0 RTM | **PASSED** | `DATASHEET.md`, `REGISTER_MAP.md`, `ASPICE_TRACEABILITY.md` (`BMS-REQ-001`–`008`) | Doc Frozen |

### Known Limitations & Engineering Honesty Notes
- **Sector A 12-bit SAR ADC Boundary:** The integrated SAR ADC wrapper targets **low-voltage sensing only** (NTC thermistors, auxiliary rails, scaled current shunts). High-voltage series cell-stack measurement **must** be performed by external HV AFE ICs connected via `isoSPI`.
- **CAN-FD Protocol Licensing Disclosure:** Commercial silicon or programmed FPGA deployment of ISO 11898-1 CAN-FD protocol controllers may require a protocol license from **Robert Bosch GmbH**.
- **Pre-Certification & CDC/RDC Signoff Boundary:** Static structural CDC/RDC pre-checks pass locally, but commercial CDC/RDC signoff (Synopsys SpyGlass or Siemens Questa) remains a mandatory tape-out gate. This IP is aligned to ASPICE 4.0 / ISO 26262 / MoRTH templates and is **not yet silicon-certified**.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, formal harnesses, OpenLane configs, and testbenches are strictly excluded and maintained in a private repository.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
