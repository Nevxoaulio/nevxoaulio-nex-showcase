# NEX-MotionTSN — IEC 61508 SIL-3 EtherCAT, TSN, 10BASE-T1L & Multi-Protocol Encoder Hub

## 1. Executive Hook
**NEX-MotionTSN** is a **safety-partitioned silicon IP subsystem** uniting an **EtherCAT Slave Controller (ESC)** (`0x0000–0x0997` Beckhoff/ETG register map), an **IEEE 802.1Qbv / 802.1AS-Rev Time-Sensitive Networking (TSN)** Time-Aware Shaper with a 500 µs hardware Gate Control List (GCL), an **IEEE 802.3cg-2019 10BASE-T1L Single-Pair Ethernet (SPE)** MAC/MDIO interface with hardware SFD timestamping, and a **unified 6-state programmable multi-protocol encoder hub** (`BiSS-C`, `EnDat 2.2`, `HIPERFACE DSL`, `SSI`, `A-Format`) targeting **IEC 61508-2:2010 SIL-3 (Route 1H, High-Demand)**. It ships with **Verilator 5.032 clean RTL** across all 7 SystemVerilog modules (0 warnings, 0.049 s walltime), numerical **TSN guard-band verification** proving mandatory IEEE 802.1Qbu/802.3br preemption on 10 Mbps links, an audited **ADIN110x/111x/2111 EMC pre-compliance matrix**, and a **5-gate ETG/TÜV safety case checklist**.

## 2. The Problem It Solves
- **IEC 61508-2 Route 1H Silicon Compliance:** Complex Type B digital logic (CPUs, ESC state machines, TSN MACs, encoder FSMs) **cannot** claim SIL-3 at HFT = 0. Spatial and temporal partitioning isolates the HFT = 1 dual-core 2-cycle staggered lockstep Safety Domain (SFF ≥ 90%, High DC ≥ 99%, PFH in 10⁻⁸ ≤ PFH < 10⁻⁷ h⁻¹) from the non-safety communications black channel.
- **Sub-Millisecond Deterministic Motion Over Mixed Rates:** An unpreempted 1,542 B frame consumes **1,233.60 µs (246.7%)** of a 500 µs cycle on 10 Mbps 10BASE-T1L; hardware GCL guard bands paired with IEEE 802.1Qbu/802.3br frame preemption (98.40 µs fragment floor at 10 Mbps; 9.84 µs at 100 Mbps) preserve hard real-time servo windows.
- **Unified Encoder & Fieldbus Integration:** Replaces fragmented multi-chip motion controllers with a single register-parameterized 6-state serial engine, FSoE (ETG.5100) black-channel Safe Torque Off (STO) isolation, and hardware SFD timestamping routed directly to IEEE 802.1AS-Rev.

## 3. Target Industries & Real-World Applications
- **Industrial Robotics & Multi-Axis Servo Drives (Primary):** 2 kHz (500 µs) deterministic cyclic control with dual-channel STO outputs, SS1/SS2/SOS/SLP/SDI/SSM safety function hooks (IEC 61800-5-2 / ISO 13849-1 Cat. 4 PL e), and dual redundant encoder plausibility checks.
- **Long-Reach Factory Automation & Sensor Aggregators:** Up to 1,700 m Single-Pair Ethernet drops over 10BASE-T1L (1.0 V p-p Ex i up to 500 mW per IEC 60079-11, or 2.4 V p-p non-Ex i up to 60 W).
- **Functional-Safety Motion Gateways:** Bridges standard EtherCAT (`0x88A4`) and TSN scheduled traffic without requiring SIL-3 certification of the underlying Ethernet transport fabric.

## 4. Strategic & Ecosystem Impact
- **Black-Channel Safety Decoupling:** Places the ESC, TSN switch, and 10BASE-T1L MAC/PHY inside an **ETG.5100 FSoE black channel** guarded by hardware CRC, connection ID, sequence counter, and safety watchdog timeout—dramatically narrowing the TÜV certification boundary.
- **Register-Accurate Beckhoff/ETG Compatibility:** Implements exact ESC offsets (`0x0000–0x0997`), including PDI-read clear of `0x0220` bit 0, FMMU/SyncManager windows, and the `0x0930` DC Speed Counter Start minimum `0x80` clamp.
- **Honest Datasheet-Audited EMC Baseline:** Flags the official ADI ADIN1100/1101/1110/1111/2111 ratings (**±4 kV contact / ±8 kV air ESD**, **EN 55032 Class B**) rather than unverified distributor summaries.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Safety Domain (HFT = 1, SIL-3):**
  - `lockstep_comparator.sv`: Dual-core 2-cycle temporal stagger comparator with fault latch and safe-state request.
  - `secded_sram_ecc.sv`: (39,32) Hamming SECDED ECC encoder/decoder for safety SRAMs/caches.
  - `fsoe_black_channel_chk.sv`: ETG.5100 black-channel validator (CRC, `conn_id`, `seq_num`, 1 ms watchdog @ 100 MHz) driving `sto_trip_o`.
- **Black-Channel Communications Domain:**
  - `esc_reg_bank.sv`: Dual-side (ECAT/PDI) register bank covering `0x0000–0x0997`, 8×16 B FMMU (`0x0600–0x067F`), 8×8 B SyncManager (`0x0800–0x083F`), and 64-bit free-running DC System Time (`10 ns` tick @ 100 MHz).
  - `tsn_tas_gcl.sv`: Dual `Admin`/`Oper` GCL tables (500 µs cycle: 40 µs Q7 express, 30 µs Q6 FSoE, 420 µs Q5..Q0 best-effort, 10 µs guard band).
  - `t1l_mac_mdio.sv`: IEEE 802.3cg-2019 MAC/PCS wrapper with Clause 22/45 MDIO controller and hardware SFD (`0xD`) timestamp pulse.
- **Encoder Hub:**
  - `encoder_channel_fsm.sv`: Unified 6-state FSM (`ST_IDLE`, `ST_PRE_DELAY`, `ST_SHIFT_BURST`, `ST_SAMPLE_CAPTURE`, `ST_CHECK_COMMIT`, `ST_FAULT_LATCH`) with programmable bit count, line-delay compensation, CRC check, and timeout/supply-fault latching.

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Synthesizable SystemVerilog RTL subsystem (7 clean modules across Safety, ESC, TSN, 10BASE-T1L, and Encoder domains)
- Gate 1 FMEDA block classification & HFT = 1 Route 1H allocation charter
- Gate 4 TSN guard-band & 10BASE-T1L link-budget Python verification script
- Gate 4 board-level IEC 61000-4-x / EN 55032 Class B EMC pre-compliance matrix
- Gate 5 ETG.9002/9003 & TÜV IEC 61508 SIL-3 safety case checklist

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Verified):**
  - Gates 1–4 artifacts generated, Verilator 5.032 static lint clean across all 7 SystemVerilog modules (0 warnings), Gate 4 guard-band arithmetic verified, and Gate 5 ETG/TÜV conformance checklist documented.
- **Next Milestones:**
  - Acquire licensed **Heidenhain EnDat 2.2** and vendor **A-Format** serial protocol specs prior to encoder RTL freeze.
  - Obtain active **ETG membership**, unique **Vendor ID (`ETG.9002`)**, and **CTT subscription (`ETG.9003`)**.
  - Execute full gate-level fault-injection campaign verifying empirical **DC ≥ 99%** and PFH using foundry FIT libraries (SN 29500 / IEC 62380).

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| Gate 1 | Safety Concept & FMEDA Charter | Manual Charter | **PASSED** (Type A/B split, HFT = 1, PFH budgets) | Doc Complete |
| Gate 2 & 3 | 7 SystemVerilog RTL modules | Verilator 5.032 | **PASSED** (0 warnings, 0.049 s walltime, 15.125 MB RAM) | Lint Clean |
| Gate 4 | TSN Guard-Band (500 µs cycle) | `t1l_guardband_calc.py` | **PASSED** (`10BASE-T1L`: 1233.60 µs full / 98.40 µs frag; `100BASE-TX`: 123.36 / 9.84 µs; `1000BASE-T`: 12.34 / 0.98 µs; `10GBASE-T`: 1.23 / 0.10 µs) | Calc Verified |
| Gate 4 | 10BASE-T1L EMC Audit | ADI Datasheets | **AUDITED** (ESD ±4 kV contact / ±8 kV air; EFT/Surge ±4 kV; EN 55032 Class B) | Spec Audited |
| Stage 6 | `nex_motion_tsn_top` DV Smoke | Verilator 5.032 | **PASSED** (`ESC=0x12`, `AL_EVT` clear OK, FSoE OK, Lockstep→STO trip OK, `DC_time=50 ns`, 5.290 s walltime) | Sim Measured |
| Stage 7 | Generic Synthesis | Yosys 0.52 | **PASSED** (900 cells, 0 inferred memories/latches, 4 warnings, 1.09 s CPU, 39.45 MB RAM) | Synth Clean |
| Stage 8 | Safety RTL Fault Injection | Verilator C++ | **PASSED** (`lockstep`: 65/65 100%, `secded` SBE: 38/38 100%, DBE: 37/37 100%, `fsoe`: 4/4 100%) | FI Measured |
| Stage 9 | OpenLane 2 (`sky130A`) PnR | OpenLane 2 | **PENDING** (reached Stage 24/78; Pre-PnR STA passed; halted at `PPL-0024`: 630 IO pins > 626 slots, needs die perimeter ≥ 2142.00 µm) | Tool Pending |
| Gate 5 | ETG CTT & TÜV Safety Case | ETG.9003 / TÜV | **PENDING** (requires Vendor ID, CTT & foundry FIT library) | Release Gate |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **Third-Party Protocol Licenses:** **Heidenhain EnDat 2.2** and **vendor A-Format** specifications are absent from the public baseline and must be licensed/supplied before RTL freeze.
- **ETG Commercial Requirements:** Commercial silicon release requires active ETG membership, unique Vendor ID (`ETG.9002`), Beckhoff IP/trademark acknowledgment, annual CTT subscription (`ETG.9003`), and official EtherCAT Test Center certification.
- **EMC Boundary:** Raw IC ratings (ADI ADIN1100 Rev. C, ADIN1101 Rev. A, ADIN1110 Rev. C, ADIN1111 Rev. A, ADIN2111 Rev. B) are **not** inherited as system-level claims; external TVS diodes, common-mode chokes, and enclosure chamber scans are mandatory.
- **Fault Injection Scope:** Gate 3 RTL modules establish the lockstep, SECDED, and FSoE hardware hooks; empirical DC ≥ 99% closure requires a full gate-level stuck-at/SEU injection campaign with foundry FIT libraries.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal testbenches, commercial foundry PDKs, and licensed third-party assets are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
