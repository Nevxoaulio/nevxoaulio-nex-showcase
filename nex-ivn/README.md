# NEX-IVN — Automotive ISO 11898-1:2024 CAN XL, 10BASE-T1S PLCA & ISO 15118-20 V2G IP Subsystem (`nex_ivn`)

## 1. Executive Hook
**NEX-IVN** (`nex_ivn`) is a **PDK-independent, synthesizable automotive in-vehicle networking (IVN) silicon IP subsystem** built for rapid FPGA evaluation, ASIC integration, and Tier-1/OEM licensing. Integrating an **ISO 11898-1:2024 CAN XL MAC/protocol controller** (backward-compatible with Classical CAN and CAN FD, up to 20 Mbit/s FAST mode), an **IEEE 802.3cg 10BASE-T1S Clause 148 PLCA MDIO master**, an **Ethernet-to-CAN XL tunneling bridge** (CiA 611-1 `SDT 0x04`/`0x05`), an **ISO 15118-20:2022 (+ Amd 1:2026) V2G transport adapter**, and **AUTOSAR SecOC / CiA 613-2 CANsec / TLS 1.3 HSM offload hooks**, it ships with **Verilator 5.032 `-Wall` clean RTL** across all 5 top-level modules, a passing loopback smoke testbench (`SMOKE_PASS: TEC=0 REC=0`), an **Accellera UVM 1.2 VIP package**, and explicit regulatory/licensing disclosures.

## 2. The Problem It Solves
- **High-Bandwidth Automotive Convergence:** Modern zonal E/E architectures need to bridge **20 Mbit/s CAN XL** control networks with **10BASE-T1S** multidrop Ethernet segments without software-copy bottlenecks or silent FIFO drops.
- **Imminent EV Charging & Cybersecurity Mandates:** With the EU **ISO 15118-20** mandate taking effect **1 January 2027** for newly installed/renovated public and applicable private Mode 3/4 chargers, and India's draft **AIS-189 (CSMS) / AIS-190 (SUMS)** CMVR Rules **125-T / 125-U** (G.S.R. 503(E)) aligned to UN R155/R156, automotive ECUs and EVSE controllers need deterministic hardware framing paired with HSM-backed TLS 1.3, SecOC, and CANsec hooks.
- **PDK-Independent Fast Evaluation:** Zero foundry PDK dependency enables immediate OEM/Tier-1 evaluation on FPGA/ASIC flows and commercial UVM 1.2 simulators.

## 3. Target Industries & Real-World Applications
- **Automotive Zonal Gateways & Body/Chassis ECUs (Primary):** CAN XL backbone controllers, mixed Classic/FD/XL islands, and Ethernet-to-CAN XL tunneling bridges.
- **EV Charging (EVSE) & On-Board Chargers (OBC):** ISO 15118-20:2022 (+ Amd 1:2026) V2G transport framing covering bidirectional power transfer (BPT), dynamic control, multi-contract signaling, AC DER, and Megawatt Charging System (MCS) services.
- **Defense, Commercial EV & Autonomous Platforms:** Secure deterministic messaging with external HSM offload for mutual-auth TLS 1.3 and replay-protected control PDUs.

## 4. Strategic & Ecosystem Impact
- **Verified CRC & Dual Bit-Stuffing Architecture:** Implements official CiA/ISO 11898-1:2024 normal-form polynomials (`PCRC-13`: `0x19E7`, `FCRC-32`: `0xF4ACFB13`, HD=6) alongside dynamic (5-bit arbitration) and fixed (10-bit data phase) bit-stuffing.
- **Multi-Protocol Security Decoupling:** Separates line-rate Layer-2 framing from cryptographic primitives via standardized AUTOSAR SecOC (AES-128 CMAC + Freshness Manager), CiA 613-2 CANsec (`SEC=1`), and TLS 1.3 HSM mailbox interfaces.
- **Simulator-Agnostic UVM 1.2 VIP:** Strictly Accellera UVM 1.2 compliant with zero vendor-proprietary macros, accompanied by a lightweight non-UVM Verilator C++/SV smoke harness.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Core Sub-Blocks (`rtl/`):**
  - `nex_ivn_canxl_pkg.sv` — Frame format enums (`FMT_CLASSIC_CAN`, `FMT_CAN_FD`, `FMT_CAN_XL_SIC`, `FMT_CAN_XL_FAST`), CiA 611-1 SDT constants, verified CRC polynomials, CANsec constants, and `canxl_llc_hdr_t`.
  - `nex_ivn_cdc_sync.sv` — 2-FF synchronizer (`nex_ivn_cdc_2ff`) and Gray-coded dual-clock async FIFO (`nex_ivn_async_fifo`).
  - `nex_ivn_crc_engine.sv` — Dual CRC engine (`PCRC-13` / `FCRC-32`) with parameterized `PCRC_INIT` / `FCRC_INIT` seeds.
  - `nex_ivn_bitstuff.sv` — Dual bit-stuffer (dynamic 5-bit arbitration, fixed 10-bit data phase) with Gray-codable `dyn_stuff_cnt`.
  - `nex_ivn_canxl_mac.sv` — CAN XL TX MAC FSM (XLFF header, ADS/DAS switch, PWM enable, TEC/REC bus-off recovery, CiA 613-3 `EN_FRAG` pause hook).
  - `nex_ivn_plca_mdio_master.sv` — IEEE 802.3 Clause 22/45 indirect MDIO master for MMD 31 PLCA registers (`0xCA00`–`0xCA04`) with `plca_fallback_csma` diagnostic.
  - `nex_ivn_eth_canxl_bridge.sv` — Ethernet-to-CAN XL tunneling bridge (`SDT 0x04`/`0x05`) with 4096 B async FIFO, `bridge_pause_req`, and `bridge_drop_cnt`.
  - `nex_ivn_v2g_adapter.sv` — ISO 15118-20:2022 (+ Amd 1:2026) V2GTP header parser emitting routing/service flags (`PART2`, `PART20`, `BPT`, `DYN`, `MCS`, `AC_DER`).
  - `nex_ivn_crypto_hook.sv` — AUTOSAR SecOC / CiA 613-2 CANsec (`SEC=1`) / TLS 1.3 HSM descriptor mailbox hook and `sec_fail_irq`.
- **Clocking & Reset:** Cleanly separated `CD_SYS` (100–250 MHz CSR/bridge/V2G/crypto), `CD_CAN` (40–160 MHz MAC/CRC/stuffer), `CD_MII_TX`/`CD_MII_RX` (2.5 MHz 10BASE-T1S MII), and synchronous divided `MDC` (≤2.5 MHz).

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Synthesizable SystemVerilog RTL (`rtl/nex_ivn_*.sv`, 9 modules)
- Accellera UVM 1.2 dual-role VIP package (`vip/nex_ivn_canxl_vip_pkg.sv`)
- Non-UVM Verilator loopback smoke harness (`tb/verilator_smoke.sv`)
- Lint, synthesis, and CDC/RDC runner script (`scripts/run_lint_cdc.sh`)
- Mandatory licensing and signoff disclosures (`docs/LICENSING_AND_SIGNOFF_DISCLOSURES.md`)

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Verified in WSL2 Ubuntu):**
  - **9/9 RTL files** organized under `ip/nex-ivn/rtl/` matching sibling IP naming conventions.
  - **5/5 standalone top modules** pass `verilator --lint-only -Wall` with **0 errors**.
  - **Loopback Smoke Sim** passes on Verilator 5.032 (`SMOKE_PASS: TEC=0 REC=0` at `5us`).
- **Next Milestones:**
  - Implement symmetric CAN XL RX de-stuffer and PCRC/FCRC checker FSM behind `rx_*` ports.
  - Add standalone AXI4-Lite / APB CSR slave wrapper around control/status/timestamp/MDIO ports.
  - Add `tb/nex_ivn_canxl_if.sv` and `tb/tb_top.sv` for Vivado XSim / VCS UVM 1.2 regression.
  - Run commercial CDC/RDC signoff (VC SpyGlass CDC / JasperGold) prior to silicon tapeout.

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| Lint | `nex_ivn_canxl_mac` | Verilator 5.032 | **PASSED** (0 errors; latch & width warnings resolved) | Lint Clean |
| Lint | `nex_ivn_plca_mdio_master` | Verilator 5.032 | **PASSED** (0 errors; `div_q` width resolved) | Lint Clean |
| Lint | `nex_ivn_eth_canxl_bridge` | Verilator 5.032 | **PASSED** (0 errors; FIFO `UNOPTFLAT` & width resolved) | Lint Clean |
| Lint | `nex_ivn_v2g_adapter` | Verilator 5.032 | **PASSED** (0 errors) | Lint Clean |
| Lint | `nex_ivn_crypto_hook` | Verilator 5.032 | **PASSED** (0 errors) | Lint Clean |
| Smoke Sim | `tb/verilator_smoke.sv` | Verilator 5.032 | **PASSED** (`SMOKE_PASS: TEC=0 REC=0` at `5us`) | Sim Measured |
| Synth / CDC | `yosys -m slang`, `checkrtl` / `cdc_snitch` | Open-source flow | **SKIPPED** (not installed in current WSL2 environment) | Tool Pending |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **Commercial CDC/RDC Signoff Audit Gate:** Open-source static CDC/RDC tools provide pre-synthesis structural checks only. **Commercial CDC/RDC signoff (e.g., Synopsys VC SpyGlass CDC or Cadence JasperGold CDC/RDC) remains the mandatory final silicon-tapeout audit gate** for all Tier-1 and OEM licensees.
- **Robert Bosch GmbH CAN Protocol License:** Any commercial implementation of CAN FD, TTCAN, CAN FD Light, or CAN XL — including self-developed or third-party IP such as NEX-IVN — requires a **mandatory CAN Protocol License from Robert Bosch GmbH**. Confirm current lump-sum and running-royalty terms directly with Robert Bosch GmbH prior to commercial shipment.
- **CRC Seed Parameterization:** `PCRC_INIT` and `FCRC_INIT` are parameterized and must be locked to the licensed ISO 11898-1:2024 specification prior to silicon tapeout.
- **RX & CSR Scope:** `nex_ivn_canxl_mac.sv` currently implements the TX serialization path; the symmetric RX de-stuffer/checker FSM and standalone AXI4-Lite/APB CSR wrapper are queued for the next milestone.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal bus wrappers, commercial foundry PDKs, and licensed third-party assets are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
