# NEX-PQC-RoT — Post-Quantum Silicon Root of Trust

![Status](https://img.shields.io/badge/Status-GDSII_Signed--Off_(SKY130A)-brightgreen)
![DRC](https://img.shields.io/badge/Magic_DRC-0_Errors-brightgreen)
![LVS](https://img.shields.io/badge/Netgen_LVS-Unique_Match-brightgreen)
![Antenna](https://img.shields.io/badge/Antenna-0_Violations-brightgreen)
![Next Milestone](https://img.shields.io/badge/Next_Milestone-MPW_/_FPGA_Eval-blue)

---

## 1. Executive Hook

**NEX-PQC-RoT** is a quantum-resistant hardware Root-of-Trust (RoT) silicon subsystem built to anchor secure boot, firmware signing, device identity, and encrypted key establishment for critical infrastructure. Combining NIST Category 5 post-quantum accelerators (**ML-DSA-87 / FIPS 204** and **ML-KEM-1024 / FIPS 203**) with **TCG DICE** attestation and masked symmetric cryptography, it eliminates the multi-year schedule risk of designing and physically closing a sovereign PQC security enclave from scratch.

---

## 2. The Problem It Solves

Hardware teams building long-lifecycle silicon (10–25+ years in the field) face three compounding bottlenecks:

* **Quantum-Era Obsolescence ("Harvest Now, Decrypt Later"):** Classical RSA and ECC keys deployed in today's chips cannot resist future cryptographically relevant quantum computers and face mandatory phase-out timelines under **NSA CNSA 2.0**, **NIST IR 8547**, **India CEA 2026**, and **EU Cyber Resilience Act (CRA)** rules.
* **Heavy Lattice Compute & Routing Complexity:** Post-quantum lattice math operates on large 256-coefficient polynomials (e.g., 2,592-byte public keys and 4,627-byte signatures for ML-DSA-87), making pure software execution slow on embedded RoT cores and naive flat hardware implementations severely routing-congested.
* **Supply-Chain & Side-Channel Audit Overhead:** Government, defense, and utility buyers increasingly demand auditable, non-backdoored hardware security with verified physical closure, clean separation of trusted assets, and zero hidden third-party IP dependencies.

**NEX-PQC-RoT** solves this with a pre-hardened, hierarchical macro architecture that is already signed off through **DRC, LVS, Antenna, and Timing** on SKY130A—ready for rapid SoC integration or FPGA evaluation.

---

## 3. Target Industries & Real-World Applications

* **Defense, Aerospace & Strategic Microelectronics:** Sovereign secure boot, authenticated mission firmware updates, and quantum-safe key exchange for tactical radios, avionics, and satellites.
* **Smart Grid & Energy Infrastructure:** Trusted hardware anchors for smart meters, digital substations, inverters, and grid-edge gateways aligned with India's CEA Cyber Security Regulations (2026).
* **Secure Automotive Gateways & SDVs:** Hardware identity (DICE), OTA firmware authentication, and long-lived V2X / telematics trust anchors.
* **Industrial Automation & Critical IoT:** Tamper-aware device attestation, factory provisioning, and EU CRA-ready lifecycle security for PLCs, motion controllers, and edge nodes.

---

## 4. Strategic & Ecosystem Impact

* **Open-PDK Tape-Out Validation:** Physically closed using open-source EDA (**OpenLane 2 / OpenROAD / Magic / Netgen**) on **SKY130A**, drastically lowering prototyping and MPW validation costs while keeping the design portable to commercial foundry PDKs (BCD / FinFET / FD-SOI).
* **Indigenous Processor Readiness:** Designed as a clean, drop-in security enclave for domestic and open RISC-V ecosystems (such as **SHAKTI**, **VEGA**, and custom SoCs), accelerating regional semiconductor self-reliance in strategic and regulated sectors.
* **Dual-Standard Global Compliance:** Directly aligned with global **FIPS 203 / 204** and **CNSA 2.0** security tiers alongside emerging **India CEA 2026** and **EU CRA (Dec 2027)** procurement gates.

---

## 5. System Integration Snapshot (PPA & Interfaces)

* **Architecture:** Hierarchical RoT enclave integrating a hardened **ML-DSA-87** signature verification engine (with dedicated `ntt_256_engine` macro), **ML-KEM-1024** key-encapsulation controller, **TCG DICE** attestation FSM, masked **AES-256** engine, **Keccak/SHA-3** sponge core, and isolated mailbox CSR interface.
* **Physical Footprint (SKY130A):** Top-level macro **`2,600 × 2,200 µm` (5.72 mm²)**; hardened sub-macros include `ml_dsa_verify_ctrl` (`1,200 × 1,200 µm`, 17,596 stdcells), `ntt_256_engine` (`600 × 600 µm`, 13,804 stdcells, 256×23-bit SRAM boundary), `dice_attest_fsm` (`750 × 750 µm`), and `ml_kem_ctrl` (`750 × 750 µm`).
* **Interfaces & Clocks:** Standard host mailbox CSR control/status interface, synchronous single-clock RoT domain (signoff baseline closed with **0 setup / 0 hold violations** on `sky130_fd_sc_hd`; commercial node frequency scales directly with target PDK).

---

## 6. Deliverables Checklist (Available Under NDA / License)

*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*

- [ ] Synthesizable SystemVerilog RTL (all RoT sub-blocks + integration wrapper)
- [ ] Macro hardening recipes, SDC constraints, and hierarchical floorplan configs (OpenLane 2 / commercial flow portable)
- [ ] Multi-corner signoff views (`.gds`, `.lef`, `.def`, `.odb`, `.lib`, `.sdf`, `.spef`, netlists)
- [ ] Self-checking simulation testbenches & known-answer test (KAT) integration hooks
- [ ] Integration guide, register-map documentation, and security/lifecycle provisioning flow
- [ ] Optional FPGA evaluation bitstream & host driver package

---

## 7. Roadmap & Readiness

* **Current Milestone (Completed):** `pqc_rot_top` hierarchical physical signoff frozen on `sky130A` (tag: `pqc-rot-top-v6-lvs-signoff`, commit: `6cf97b4`).
* **Next Milestones:**
  * Replace black-box `ntt_coeff_sram_bb` stub with foundry-specific compiled SRAM macro for tape-out.
  * Close optional corner transition (max slew / max cap) optimization and cross-tool KLayout DRC / EQY equivalence checks as required by shuttle/customer specifications.
  * FPGA evaluation bring-up & side-channel TVLA characterization (ISO/IEC 17825).

---

## 8. Verification & Silicon Proof

> **Metric Provenance:** Results below are **Physical Signoff (Post-PNR, OpenLane 2.3.10 on `sky130A` v`1.0.493-0-g0fe599b`)**, not bare RTL estimates.

### Top-Level Signoff Summary — `pqc_rot_top` (`pqc_rot_top_sky130_g8_v6_lvs`)

| Verification Gate | Status | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- |
| **Magic DRC (`drc(full)`)** | **PASSED** | **0 errors** across `2,600 × 2,200 µm` die | Signoff Measured |
| **Netgen LVS** | **PASSED** | **Circuits match uniquely** (`lvs.netgen.rpt`) | Signoff Measured |
| **Antenna Check** | **PASSED** | **0 net / 0 pin violations** (verified post-fill) | Signoff Measured |
| **Illegal Overlap Check** | **PASSED** | **Clear** (0 errors) | Signoff Measured |
| **Setup Timing** | **PASSED** | **0 violations** | Signoff Measured |
| **Hold Timing** | **PASSED** | **0 violations** | Signoff Measured |
| **Max Slew / Max Cap** | **WARNING** | Slew warnings in `max_ss_100C_1v60` / `nom_ss_100C_1v60`; Cap warnings across 9 corners on long inter-macro buses | Signoff Measured |
| **KLayout DRC / Yosys EQY** | **N/A** | Skipped in this baseline run (optional pre-tapeout gate) | Not Run |

### Sub-Macro Hardening Matrix (`sky130A`)

| Sub-Macro | Die Size | Status | Key Highlights |
| :--- | :--- | :--- | :--- |
| `ntt_256_engine` | `600 × 600 µm` | Hardened | 13,804 stdcells; Setup `TNS = 0` all 9 corners (`+37.76 ns` WNS `nom_tt`, `+5.55 ns` WNS `nom_ss`); Hold WNS `+0.31 ns` |
| `ml_dsa_verify_ctrl` | `1,200 × 1,200 µm` | Hardened | 17,596 stdcells (wrapping `ntt_256_engine`); Setup `TNS = 0` all 9 corners (`+72.39 ns` `nom_tt`, `+68.27 ns` `nom_ss`); 0 MaxSlew/MaxCap; 0 wrapper DRC |
| `dice_attest_fsm` | `750 × 750 µm` | Hardened | Signed off (`dice_attest_sky130_g6c`) |
| `ml_kem_ctrl` | `750 × 750 µm` | Hardened | Signed off (`ml_kem_sky130_g6`) |
| `pqc_mailbox_csr` | Signed off | Hardened | Isolated host-to-RoT command/status mailbox |
| `keccak_sponge_core` | Signed off | Hardened | SHA-3 / SHAKE sponge engine |
| `aes256_masked` | Signed off | Hardened | Masked symmetric engine with on-the-fly key schedule |

### Known Limitations & Engineering Honesty Notes

* `ntt_256_engine` uses a `120 × 120 µm` abstract black-box SRAM stub (`ntt_coeff_sram_bb`) for coefficient storage to eliminate flat mux-crossbar congestion during open-PDK routing. Final commercial tape-out replaces this stub with a foundry-compiled SRAM macro.
* Side-channel resistance (SPA/DPA/TVLA) and fault-injection hardness require post-silicon or full gate-level trace testing on the target foundry node before claiming FIPS 140-3 or Common Criteria certification.

---

## 9. IP & Security Notice

This public README contains sanitized architectural descriptions, physical signoff metrics, and verification summaries only. **Proprietary RTL source code, internal bus wrappers, commercial foundry PDKs, and licensed third-party assets are strictly excluded.**

*For licensing, evaluation access, or custom ASIC integration inquiries, contact the NEX engineering team.*

---

### Notes on Referenced Standards (External Context)

* **NIST FIPS 204 (ML-DSA-87):** Published August 13, 2024; Category 5 signature parameters are 2,592-byte public key, 4,896-byte private key, and 4,627-byte signature.
* **NIST FIPS 203 (ML-KEM-1024):** CNSA 2.0 Category 5 key encapsulation target (1,568-byte ciphertext).
* **EU Cyber Resilience Act (CRA):** Mandatory reporting of actively exploited vulnerabilities began September 11, 2026; full enforcement begins December 11, 2027.
* **India CEA Cyber Security in Power Sector Regulations, 2026:** Notified July 31, 2026; general commencement April 1, 2027.

---

## 10. Foundational Research & Standards Lineage

Architectural upgrades planned for **NEX-PQC-RoT v2** map directly to standardized post-quantum specifications and peer-reviewed IEEE/IACR hardware literature:

| Subsystem | Architectural Technique | Key Standards / Peer-Reviewed References |
| :--- | :--- | :--- |
| **NTT / Polynomial Engine** (`ntt_256_engine`, `ml_dsa_verify_ctrl`) | **Radix-16/8 Winograd BFU** (28×N/16 mults vs. 32×N/16 CT), conflict-free **16-bank memory** (`16 × 23`-bit Dilithium / `16 × 12`-bit Kyber), Modified Hadamard Gate, and **K-RED** reduction (free `N⁻¹` scaling) | **Mandal & Roy**, *"Winograd for NTT: A Case Study on Higher-Radix and Low-Latency Implementation of NTT for Post Quantum Cryptography on FPGA,"* **IEEE TCAS-I**, Vol. 71, No. 12, pp. 6396–6409, Dec 2024 (45 nm ASIC ref: `0.34 mm²` Dilithium, `0.19 mm²` Kyber) |
| **Folded Matrix-Vector Unit** (`ml_kem_ctrl`) | **Hierarchical interleaved folding** (`γ = 2`): fixed 2× length-128 R2MDC NTT + 2× iNTT processors (28 mults constant across `k = 2, 3, 4`) with recursive PE summing unit | **IEEE ISCAS 2024**, *"Interleaved & Folded Matrix-Vector Polynomial Multiplier for ML-KEM"* (DOI: `10.1109/ISCAS58744.2024.10558584`; Artix-7 ML-KEM-1024: `8,204 LUTs` [-71.55% avg], `54 DSPs`, `200 MHz`, `856 cycles` / `4.28 µs`) |
| **Low-Complexity NWC** (`ntt_256_engine`) | **Twiddle factor pushing (`twpush`) & pulling (`twpull`)** with `2⁻¹ mod q` per-stage scaling, eliminating separate NWC pre/post-processing stages | **IEEE MWSCAS 2025**, *"Alternative Derivation of Low-Complexity NTT & INTT,"* pp. 445–447 (DOI: `10.1109/MWSCAS53549.2025.11244551`) |
| **High-Order Side-Channel Protection** (`ml_kem_ctrl`, `aes256_masked`) | Hardware masking framework & TVLA leakage evaluation (<code>&#124;t&#124; &lt; 4.5</code> Welch's t-test) | **Camacho-Ruiz et al.**, **IACR TCHES**, Vol. 2026, Issue 2, pp. 272–295 (DOI: `10.46586/tches.v2026.i2.272-295`); **ISO/IEC 17825** |
| **PQC Standards** | Category 5 Lattice Signatures & Key Encapsulation | **NIST FIPS 204** (ML-DSA-87, Aug 2024); **NIST FIPS 203** (ML-KEM-1024, Aug 2024) |

## Next-Gen `v2` Datapath Verification Status (ML-DSA-87 / ML-KEM-1024)

Alongside the signed-off `v1/v6` baseline (`pqc_rot_top`), a unified next-generation `v2` datapath (`pqc_rot_v2_core`) has been developed and verified through Gates 0–6 using peer-reviewed hardware optimizations:

* **Architecture & Research Lineage:**
  * Conflict-free 16-bank coefficient memory (`ntt_coeff_bank16`) with Stage-2 cyclic addressing and single-edge async `zeroize_n` (*Mandal & Roy, IEEE TCAS-I, 2024*).
  * Dual-mode Winograd butterfly unit (`ntt_winograd_bfu`) supporting ML-DSA-87 and ML-KEM-1024 with fused $2^{-1} \bmod q$ per-stage scaling (*MWSCAS 2025*).
  * Interleaved folded matrix-vector multiplier PE (`ml_kem_folded_mv`) with $\gamma = 2$ stream interleaving and in-place recursive accumulation (*IEEE ISCAS 2024*).
* **Verification Summary (Gates 0–6):**
  * **Gate 0 (Spec):** Architecture specification and roadmap locked.
  * **Gates 1–3 (Unit Sim):** Verilator 5.032 standalone smoke tests — `3/3 PASS` per block (zero lint errors).
  * **Gate 4 (Integration Sim):** Unified `pqc_rot_v2_core` co-simulation — `3/3 PASS` (FWD BFU path, folded MV path, async `zeroize_n`).
  * **Gate 5 (Formal BMC):** SymbiYosys (`smtbmc z3`) bounded model checking on `ntt_coeff_bank16_bmc` — `PASS (rc=0)` proving `zeroize_n` clearing and pairwise-distinct Stage-2 bank addresses.
  * **Gate 6 (Synthesis Check):** Yosys 0.52 elaboration and assertion check — clean, zero unintended latches (`0` `$dlatch`/`$_DLATCH_`).
* **Next Step:** Pre-PnR hardening (replacing behavioral `% Q` with explicit K-RED/Barrett reduction and narrowing the top-level bus wrapper for `sky130A` I/O perimeter budgets) prior to OpenLane 2 physical implementation.
