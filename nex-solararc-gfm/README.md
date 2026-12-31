# NEX-SolarArc-GFM — Dual-Function SiC DC AFCI, IEEE 2800-2022 GFM/VSG & CEA 2026 Security IP Core

## 1. Executive Hook
**NEX-SolarArc-GFM** is a **dual-function SiC solar/ESS inverter control IP core** pairing a **30–100 kHz DSP/INT8 Edge-AI DC Arc-Fault Circuit Interrupter (AFCI)** (`UL 1699B` / `IEC 63027:2023`) with an **IEEE Std 2800-2022 Grid-Forming Virtual Synchronous Generator (GFM/VSG)**, protected by a companion hardware Root-of-Trust (`pqc_rot_bridge.sv`) and aligned to the **India CEA (Cyber Security in Power Sector) Regulations, 2026**. All **4 Gate 1 hold points are frozen** (`nevxoaulio-nex-platform@03a837f`), targeting **TI `TMS320F28P550SJ` (`F28P550SJ9PNA`)** and **ST `STM32H7P`** controllers with a **100.0% AFCI accuracy** (`64` frames, `0` FP/FN), **zero-heap C99 GFM/VSG** (`HIL-GFM-01..05` pass), **Verilator top-level integration** (`OTA` + `TZ1–TZ5` pass), and **signed OTA rollback** (`HIL-SEC-01`).

## 2. The Problem It Solves
- **High-Energy DC Arc-Fault Clearance:** Series/parallel PV DC arcs ($V_{	ext{DC}} \ge 80	ext{ V}$) demand deterministic detection and trip-zone shutdown within $\le \min(2.5	ext{ s},\; 750	ext{ J} / (V_{	ext{arc}} I_{	ext{arc}}))$ without nuisance tripping. Combining a 30–100 kHz DSP/INT8 pipeline (250 kHz reference sampling) with a `10-of-16` persistence manual lockout (`TZ5`) and analog `CMPSS` backup (`TZ4`) guarantees safe DC contactor tripping.
- **Weak-Grid Ride-Through & Current Limiting:** Grid-forming inverters face severe overcurrent risk during balanced LVRT, asymmetrical SLG faults, HVRT swells (`1.18 pu`), and weak-grid SCR drops. The zero-heap C99 VSG state machine (`S0_NORMAL_GFM` -> `S1_ADAPTIVE_VI` / `S2_CIRC_SAT` -> `S4_RECOVERY`) enforces a strict `1.250 pu` current ceiling, negative-sequence reactive current division ($\lambda_{12} = 1$ for $\|v_{s2}\| \ge 0.25	ext{ pu}$), and Critical Clearing Time (CCT) damping supervision (`max_delta = 0.680 rad`).
- **Regulatory Cyber Security & Data Residency:** India's **CEA Cyber Security Regulations, 2026** (commencement `2027-04-01`) mandate **Reg 11 & 12** vendor compliance even for prosumer Distributed Generation Resource (DGR) inverters: encrypted India-only data residency, mutual-auth encrypted remote comms, digitally signed OTA with rollback, SBOM disclosure, `6 h` incident reporting, and `180 d` / `365 d` forensic log retention.

## 3. Target Industries & Real-World Applications
- **Utility-Scale & C&I Solar/ESS Inverters ($\ge 50	ext{ MW}$ Statutory Tier):** Grid-forming inverters requiring IEEE Std 2800-2022 LVRT/HVRT/TOV ride-through, PFR dynamic response (`0.5 s` reaction, `10 s` settling), and full CEA 2026 operational compliance.
- **Commercial & Residential Rooftop Solar / Prosumer DGRs:** SiC string and hybrid inverters subject to UL 1699B / IEC 63027:2023 DC arc-fault protection (including 24-hour periodic self-test) and CEA 2026 **Reg 12** vendor security/data-residency mandates.
- **Microgrid & Weak-Grid Battery Storage Systems:** Autonomous VSG power plants operating across low-SCR feeders with hardware DESAT (`TZ1`), shoot-through interlock (`TZ2`), and tamper-proof OTA firmware lifecycle management.

## 4. Strategic & Ecosystem Impact
- **Fully Frozen Gate 1 Compliance Baseline:** All 4 statutory and hardware hold points (`ul1699b_iec63027_frozen`, `ieee2800_2022_frozen`, `sic_mosfet_timing_frozen`, `cea2026_full_gazette_verified`) are locked to verified numeric parameters from official IEEE/UL/IEC references, Infineon CoolSiC datasheets, and the 31 July 2026 Gazette of India PDF.
- **Zero-Heap Deterministic Embedded Footprint:** Both the AFCI inference/persistence pipeline and the `gfm_vsg_core.c` controller compile cleanly with `-Wall -Wextra -Werror` and zero dynamic memory allocation, enabling direct integration onto safety-rated TI C2000 (`F28P550SJ9PNA`) and STM32H7P targets.
- **End-to-End Hardware Root-of-Trust Boundary:** Pairs MCU firmware Bank4 Live Firmware Update (LFU) with `pqc_rot_bridge.sv` signature verification and a SHA-256 tagged local SOE ring buffer, rejecting tampered images (`SOE 0xE1`) before execution.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **DC AFCI Edge-AI Pipeline:**
  - `30–100 kHz` DSP/INT8 feature-extraction & classifier (`250 kHz` reference sampling) with `10-of-16` persistence manual lockout (`TZ5`), analog `CMPSS` backup trip (`TZ4`), and 24-hour periodic self-test hook.
- **GFM/VSG Ride-Through Core (`sw/gfm_vsg/gfm_vsg_core.c`):**
  - Zero-heap C99 state machine (`S0_NORMAL_GFM`, `S1_ADAPTIVE_VI`, `S2_CIRC_SAT`, `S4_RECOVERY`) implementing IEEE Std 2800-2022 LVRT/HVRT/TOV ride-through, PFR (`0.5 s` / `10 s`), negative-sequence injection, and CCT damping supervision.
- **SiC Trip-Zone Protection & Power Stage Reference:**
  - Reference device: **Infineon CoolSiC `IMZA120R014M1H`** (`1200 V`, `14 mΩ`, $t_{	ext{SC}} = 3.0	ext{ µs}$, $t_{d(	ext{off})} = 60	ext{ ns}$, $t_r = 21	ext{ ns}$, $L_\sigma = 15	ext{ nH}$, `200 ns` dead-time & DESAT LEB, $V_{GS} = 0/+18	ext{ V}$).
  - Hardware Trip-Zone matrix: `TZ1` (DESAT latch & PWM block), `TZ2` (shoot-through interlock), `TZ4` (CMPSS AFCI backup + DC contactor trip), `TZ5` (AFCI manual lockout & LED).
- **CEA 2026 Security & Root-of-Trust Boundary (`pqc_rot_bridge.sv`):**
  - Bank4 LFU signed OTA verification with automatic rollback on tamper (`HIL-SEC-01` -> `SOE 0xE1`), valid-commit RoT ACK, and SHA-256 tagged local SOE ring buffer (`16` records).

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Frozen Gate 1 configuration pack (`config/standards_params.json`, `config/sic_timing_unfrozen.h`)
- Zero-heap C99 GFM/VSG control core (`gfm_vsg_core.c`) and `HIL-GFM-01..05` test harness
- AFCI DSP/INT8 evaluation suite (`64`-frame dataset, `10-of-16` persistence lockout)
- Top-level SystemVerilog wrapper (`nex_solararc_top`) with `pqc_rot_bridge.sv` and Verilator testbench
- Gate 1 hold-point checklist (`STAGE7_HOLD_POINT_CHECKLIST.md`) and HIL signoff report (`HIL_SIGNOFF_REPORT.md`)

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Verified):**
  - Stages 0–6 & 8a–8b complete and verified (`100.0%` AFCI accuracy, `HIL-GFM-01..05` pass, `TZ1–TZ5` pass, `HIL-SEC-01` pass, Verilator top-level assertions pass).
  - Stage 7 Gate 1 **100% closed** (`4/4` hold points frozen: `80b8fa5`, `a7cac6a`, `03a837f`).
- **Next Milestones:**
  - Target hardware port to **TI `TMS320F28P550SJ` (`F28P550SJ9PNA`)** / **ST `STM32H7P`** with live ADC/PWM/CMPSS drivers.
  - Physical SiC half-bridge DESAT & arc-generator benchtop validation (`UL 1699B` / `IEC 63027:2023` lab pre-scan).
  - Formal SBOM (CycloneDX/SPDX) and CSIRT-Power vulnerability disclosure package ahead of the **1 April 2027** CEA 2026 commencement date.

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool / Harness | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| **Stage 2** | AFCI DSP/INT8 (`64` frames) | Python / INT8 eval | **PASSED** — `100.0%` accuracy (`TP=16`, `TN=48`, `FP=0`, `FN=0`), `10-of-16` manual lockout latched | Eval Verified |
| **Stage 3** | GFM/VSG (`HIL-GFM-01..03`) & `TZ1–TZ5` | `run_hil_matrix.sh` | **PASSED** — `max|I| <= 1.250 pu` (`LVRT`, `SLG`, `HVRT 1.18 pu`); `TZ1`/`TZ2`/`TZ4`/`TZ5` clean | HIL Verified |
| **Stage 5** | CEA 2026 Security (`HIL-SEC-01`) | Bank4 LFU + SOE | **PASSED** — Signed OTA commit, tampered reject + rollback, SHA-256 SOE ring (`3/16` records) | Sec Verified |
| **Stage 7** | Gate 1 Standards & Device Freeze | Official PDFs / Datasheets | **COMPLETE** — `4/4` hold points frozen (`80b8fa5`, `a7cac6a`, `03a837f`) | Gate 1 Closed |
| **Stage 8a** | Zero-Heap C99 GFM/VSG (`HIL-GFM-01..05`) | `gcc -O2 -Wall -Wextra -Werror` | **PASSED** — Weak-grid SCR (`0.875 pu`), CCT damping (`cct=1`, `max_delta=0.680 rad`) | C99 Verified |
| **Stage 8b** | Top-Level RTL Integration | Verilator `Vnex_solararc_top` | **PASSED** — OTA tampered reject -> `SOE 0xE1`; valid commit -> RoT ACK; `TZ5` trip + SOE | RTL Verified |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **Standards Licensing Boundary:** Numeric thresholds from UL 1699B, IEC 63027:2023, and IEEE Std 2800-2022 are cited strictly for engineering alignment; commercial certification ("UL 1699B Certified") requires formal licensed copies and accredited test-lab evaluation (UL/TÜV/Intertek).
- **CEA 2026 Statutory Timing:** While Vendor **Reg 11 & 12** rules are frozen from the 31 July 2026 Gazette PDF, statutory commencement is **1 April 2027** (with existing prosumer DGR timelines notified separately by the Authority).
- **Synthetic vs. Field Arc Data:** Stage 2 `100.0%` accuracy reflects the curated `64`-frame synthetic evaluation set; real-world PV string arc-generator capture and nuisance-load stress testing (optimizer/MLPE switching) are required prior to field release.
- **SiC Parasitics:** `IMZA120R014M1H` timing values ($t_{	ext{SC}} = 3.0	ext{ µs}$, $L_\sigma = 15	ext{ nH}$) reflect the Infineon test-circuit baseline; final PCB busbar inductance and gate-driver propagation must be re-characterized on the production power stage.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, C99 firmware cores, internal testbenches, synthetic datasets, and EDA scripts are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
