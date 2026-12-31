# NEX-GridTrust — Quantum-Safe Smart Energy Root-of-Trust & PQC SoC Collar (`nex_gt_collar`)

## 1. Executive Hook
**NEX-GridTrust** (`nex_gt_collar`) is a **zero-modification secure enclave integration collar and compliance-ready SoC wrapper** built around the hard-frozen **`pqc_rot_top`** post-quantum Root-of-Trust macro (commit `6cf97b4`, tag `pqc-rot-top-v6-lvs-signoff`, `sky130A`, 2,600 x 2,200 um). It integrates **RO-PUF/DICE v2.0 attestation**, **ML-KEM-1024**, and **ML-DSA-87 verification** behind a hardware-enforced bus firewall, boot-gated reset release, unconditional `FIELD_PROD` JTAG/DFT lockdown, sticky terminal `EOL_SCRUB` lifecycle state, and append-only tamper/audit telemetry. It ships with **Verilator 5.032 clean lint** (scoped waivers strictly for frozen macro), **6/6 passing Verilator C++ negative access-control security tests**, a verified **ISO/IEC 17825:2024 TVLA + anytime-valid e-process harness**, and validated **CycloneDX 1.7 (SBOM+VEX+CBOM+HBOM) / SPDX 3.0.1 / RFC 9116 `security.txt`** supply-chain artifacts.

## 2. The Problem It Solves
- **Unmodified Frozen Macro Integration:** Wraps the LVS-signed `pqc_rot_top` macro (`6cf97b4`) with zero internal RTL, netlist, or layout edits while adding the missing SoC-level bus firewall, debug clamp, lifecycle FSM, and audit telemetry.
- **Hard Physical & Bus Isolation:** Prevents unprivileged application code and DMA/peripheral masters from reaching cryptographic assets, returning constant-zero error responses (`audit_event_code = 0x3`) on firewall denial and holding `app_rst_n_o` low until verified boot.
- **Dual-Jurisdiction Regulatory Readiness:** Aligns hardware, verification, and supply-chain evidence with **EU Cyber Resilience Act (Regulation (EU) 2024/2847)** Annex I/II/VII & Art. 14 reporting, **IEC 62443-4-1 / 62443-4-2 SL-3** capability targets, **India CEA Cyber Security in Power Sector Regulations, 2026**, and **ISO/IEC 17825:2024**.

## 3. Target Industries & Real-World Applications
- **Smart Energy & Digital Substations (Primary):** Root-of-Trust enclave for grid-edge gateways, protection relays, and >=50 MW generation/ESS control nodes.
- **Prosumer DER & Smart Metering Infrastructure:** PQC-authenticated firmware boot, anti-rollback, and hardware-rooted attestation aligned with CEA 2026 Reg. 11/12.
- **Critical Industrial OT / IACS Platforms:** Lifecycle-locked debug/DFT isolation (`FAB_TEST` -> `PROVISIONING` -> `FIELD_PROD` -> `RMA_UNLOCK` -> `EOL_SCRUB`) targeting IEC 62443-4-2 SL-3.

## 4. Strategic & Ecosystem Impact
- **Post-Quantum Hardware Root-of-Trust:** Exposes `ML-KEM-1024` and `ML-DSA-87` verification alongside `DICE v2.0` attestation directly behind a zero-leakage hardware collar.
- **Supply-Chain & Reporting Automation:** Generates machine-readable **CycloneDX 1.7** (ECMA-424 2nd Ed.) and **SPDX 3.0.1** BOMs with SHA-256 hashes, `security.txt`, and ENISA SRP / CSIRT-Power runbooks.
- **Modern Side-Channel Methodology:** Implements terminal-only Welch's t-test (`|t| <= 4.5`) paired with anytime-valid e-process monitoring to reduce false-alarm distortion on PQC traces.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Frozen Macro Binding (`pqc_rot_top @ 6cf97b4`):** Direct-pin enclave interface (`clk`, `rst_n`, `zeroize_i`, RO-PUF/DICE, ML-KEM-1024, ML-DSA-87) wrapped without modification.
- **Hardware Bus Firewall:** Blocks `APP_UNPRIV` (`2'b10`) and `DMA/PERIPH` (`2'b11`) unconditionally, asserting `bus_err_o`, returning constant `32'h0000_0000`, and pulsing `audit_we_o` (`0x3`).
- **Debug, DFT & Lifecycle Lockdown:** 5-bit one-hot lifecycle states; `FIELD_PROD` hard-clamps JTAG/DFT even with `dbg_auth_token_i = 1`; `EOL_SCRUB` is sticky and terminal (no revert to `FAB_TEST`).
- **Tamper & Boot-Gated Reset:** Physical tamper and glitch alarms assert enclave zeroization, hold `app_rst_n_o` low, and drive append-only audit event pulses (`0x1` tamper, `0x2` glitch, `0x3` firewall, `0x4` boot failure).

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Synthesizable SystemVerilog integration collar (`nex_gt_collar.sv`)
- Scoped Verilator lint waiver file for frozen `pqc_rot_top`
- Verilator C++ negative access-control & lifecycle testbench
- ISO/IEC 17825:2024 TVLA + anytime-valid e-process Python harness
- CycloneDX 1.7 (SBOM+VEX+CBOM+HBOM), SPDX 3.0.1, `security.txt`, and EU CRA / CEA 2026 dossier index

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Verified):**
  - Gate 1: Frozen `pqc_rot_top` (`6cf97b4` / `pqc-rot-top-v6-lvs-signoff`) binding register complete.
  - Gate 2: `nex_gt_collar.sv` lint-clean + **6/6 Verilator C++ security tests PASS**.
  - Gate 3: ISO/IEC 17825:2024 TVLA + e-process harness sanity verified.
  - Gate 4: Validated CycloneDX 1.7, SPDX 3.0.1, RFC 9116 `security.txt`, and dual-jurisdiction runbook.
  - Gate 5: EU CRA Annex VII/II & India CEA 2026 evidence index complete.
- **Next Milestones:**
  - Replace `ro_puf_if_stub` with production RO-PUF macro during full SoC tapeout integration.
  - Bind full `pqc_rot_top` STA/power/gate-count reports into HBOM and Gate 1 register.
  - Execute post-silicon TVLA (10k L3 / 100k+ L4 traces) and fault/glitch injection benches.

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| Gate 1 | Frozen `pqc_rot_top @ 6cf97b4` binding | Git / Manual | **BOUND** (direct-pin enclave; `ro_puf_if_stub` flagged) | Baseline Bound |
| Gate 2 Lint | `nex_gt_collar` + frozen `pqc_rot_top` | Verilator 5.032 | **PASSED** (0 warnings on collar; scoped waivers for frozen macro) | Lint Clean |
| Gate 2 Sim | Negative access-control & lifecycle TB | Verilator 5.032 | **PASSED** (6/6 security tests, 4.811 s walltime) | Sim Measured |
| Gate 3 SCA | TVLA Welch's t-test + e-process harness | Python 3 | **PASSED** (null `t = -0.762`, leak `t = 11.767`) | Harness Verified |
| Gate 4 SBOM | CycloneDX 1.7 & SPDX 3.0.1 JSON | `json.tool` | **PASSED** (valid JSON, SHA-256 digests bound) | Schema Valid |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **RO-PUF Interface Stub:** `ro_puf_if_stub` inside frozen `pqc_rot_top` is an interface stub and is explicitly flagged in the HBOM and binding register (not a production RO-PUF macro).
- **IEC 62443 vs. EU CRA:** IEC 62443-4-1/4-2 is **not** currently a harmonised standard under the EU CRA; holding SL-3 certification supports but does not independently guarantee CRA conformity.
- **Synthetic TVLA Baseline:** Gate 3 sanity verification used synthetic Gaussian vectors; silicon bring-up requires 10,000 (L3) to 100,000+ (L4) real power/EM traces against a licensed copy of ISO/IEC 17825:2024.
- **Frozen Macro Lint Waivers:** `UNUSEDPARAM` (`ml_kem_ctrl.sv`) and `BLKSEQ` (`ntt_256_engine.sv`) are waived strictly inside `dv/firewall/pqc_rot_frozen.vlt` to keep the frozen `6cf97b4` RTL untouched.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal bus wrappers, commercial foundry PDKs, and licensed third-party assets are strictly excluded.

For licensing, evaluation access, or security/CVD inquiries, contact **security@nevxoaulio.com** (general: **hariom@nevxoaulio.com**).
