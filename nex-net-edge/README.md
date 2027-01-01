# NEX-NET-EDGE — 100G/200G Carrier Access/Edge P4-Style Parser, FlexE Shim & Inline MACsec

## 1. Executive Hook
**NEX-NET-EDGE** is a synthesizable, vendor-neutral **SystemVerilog-2017** carrier-grade **100G/200G access, aggregation, and telecom edge data-plane** IP core combining a **P4_16-subset programmable parser & Match-Action pipeline**, **P4 INT v2.1 telemetry**, **line-rate IEEE 802.1AE-2018 inline MACsec**, an **OIF-FLEXE-02.1 lightweight shim**, and a **25G/56G/112G SerDes PHY macro wrapper**. Across **Stages 1–7**, all **8 SystemVerilog-2017 modules pass Verilator 5.032 lint clean**, the **C11 host MKA v3 SA API (`sw/driver/nex_macsec_api.c`) compiles clean (`-std=c11 -Wall -Wextra -Werror`)**, and the **full Stage 2–6 Verilator regression (`make sim_all`) passes**, covering **elastic credit-based backpressure** (`64 B → 96 B` +38.10% deficit, `sent=2000 rcvd=2000 xoff_events=1`), **VLAN/IPv4/VXLAN-GPE/Geneve/eCPRI parsing**, **INT-MD shim-excluded length accounting (`28 B`) & UDP Telemetry Report v1.0 (`ver=1 len=6 swid=0xDEADBEEF`)**, **MACsec IV/replay/E=1,C=0 bypass/Strict drop**, and **OIF-FLEXE-02.1 `0x4B`/`0x5` OH + hitless `CR → CA → C` Calendar A→B switching**. **Physical synthesis, timing closure, and unrolled AES-256 CTR top-level integration** are staged as the next milestones.

## 2. The Problem It Solves
- **MACsec Wire Expansion & 512-bit Beat Deficit:** Adding a 16 B SecTAG + 16 B ICV expands a 64 B minimum Ethernet frame (84 BT) to 116 BT (**+38.10% wire-time expansion**) and forces a 2-beat deficit on non-segmented 512-bit AXI4-Stream (`195.3125 MHz` → `215.52 MHz` min, **`250 MHz` target**). `nex_credit_fifo.sv` provides hysteretic `XOFF/XON` credit-based backpressure so bursts never corrupt framing.
- **Programmable Overlay & Fronthaul Parsing:** `nex_p4_parser.sv` extracts Ethernet II, 802.1Q/Q-in-Q, IPv4/IPv6, UDP/TCP, GRE, **VXLAN-GPE (UDP 4790)**, **Geneve (UDP 6081)** with `C=1` >256 B overflow flagging, and **eCPRI (`0xAEFE`/UDP)** feeding double-buffered Exact/TCAM/LPM tables (`nex_mat_engine.sv`) with frame-boundary atomic bank flipping.
- **Standard-Exact In-Band Telemetry:** `nex_int_engine.sv` supports **INT-XD**, **INT-MX**, and **INT-MD** with the **12 B metadata header**, **16-bit instruction bitmap**, **4 B shim word exclusion** from length fields, and **16 B+ UDP Telemetry Report v1.0** sink emission.
- **Carrier-Grade L2 Confidentiality & Hitless Slicing:** Pairs **IEEE 802.1AE-2018 / AEbn / AEbw (`0x88E5`)** cipher/validation/replay/bypass policies with **OIF-FLEXE-02.1** 5G calendar slots and 3-step hitless `CR → CA → C` A/B calendar swaps (`0x4B`/`0x5` OH every `20 × 1023 = 20,460` data blocks).

## 3. Target Industries & Real-World Applications
- **Enterprise Campus & Data-Center Interconnect (DCI):** 100G/200G edge switches requiring line-rate `GCM-AES-256` / `XPN-256` encryption paired with P4-style header visibility.
- **Telecom xHaul & Fronthaul Transport Routers:** Deterministic 5G FlexE slicing with native eCPRI parsing and strict hitless calendar reconfiguration.
- **Sovereign & Critical-Infrastructure Appliances:** Vendor-neutral SystemVerilog-2017 RTL with zero proprietary SerDes/hard-macro lock-in (`nex_serdes_wrap.sv`).

## 4. Strategic & Ecosystem Impact
- **Verified Standards Alignment:** **P4_16** parse graph subset, **P4 INT v2.1 / Telemetry Report v1.0**, **IEEE 802.1AE-2018 / 802.1AEbn / 802.1AEbw**, **IEEE 802.1X-2020 (MKA v3 SA API)**, and **OIF-FLEXE-02.1**.
- **Vendor-Neutral Portability:** Isolates commercial 25G/56G/112G SerDes PHY hard macros behind clean PCS/PMA/gearbox, CDR/block/AM lock, PRBS/loopback, and APB/MDIO wrapper hooks.
- **Single-Command Regression:** `make sim_all` runs all 8 module lint checks and all 5 self-checking Verilator C++ testbenches reproducibly.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Core Pipeline (`rtl/core/` + `rtl/pkg/`):**
  - `nex_net_pkg.sv`: Parameterizable `512b`/`1024b` bus widths, `nex_tuser_t`, `nex_phv_t`, INT/MACsec enums, FlexE constants, and 64 KB AXI4-Lite CSR offsets (`0x0000`–`0xBFFF`).
  - `nex_credit_fifo.sv`: Elastic credit-based AXI4-Stream FIFO with hysteretic `XOFF/XON` watermarks.
  - `nex_p4_parser.sv` & `nex_mat_engine.sv`: 256 B parse window + double-buffered Exact/TCAM/LPM tables with `tlast`-synchronized atomic bank flip.
  - `nex_int_engine.sv`: INT-XD/MX/MD engine + `16 B+` UDP Telemetry Report v1.0 sink emitter.
- **Inline MACsec (`rtl/macsec/`):**
  - `nex_ghash_koa_pipe.sv`: NIST SP 800-38D GF(2^128) multiplier (`R = 0xE100...00`).
  - `nex_macsec_top.sv`: 8/16 B SecTAG, 16 B ICV, 96-bit IV derivation (non-XPN & XPN), offsets `0/30/50 B`, `E/C` control bypass, replay window, `Disabled/Check/Strict` modes, per-SC 64-bit counters.
- **FlexE & SerDes Wrapper (`rtl/flexe/` + `rtl/phy/`):**
  - `nex_flexe_shim.sv`: `0x4B`/`0x5` OH block (`FLEXE_OH_PERIOD = 20461`), 20-lane 5G calendar, hitless `CR → CA → C` A/B switch.
  - `nex_serdes_wrap.sv`: Parameterizable `NUM_LANES × LANE_W` lane bus, lock aggregation, PRBS/near-end loopback, APB/MDIO bridge.
- **Host Driver (`sw/driver/`):**
  - `nex_macsec_api.h` / `nex_macsec_api.c`: Thread-safe C11 MKA v3 SA API (`nex_sa_install`, `nex_sa_activate_an`, `nex_secy_set_policy`, `nex_sc_get_stats`).

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Full SystemVerilog-2017 RTL (`8` modules + `nex_net_pkg.sv` across `rtl/pkg/`, `rtl/core/`, `rtl/macsec/`, `rtl/flexe/`, `rtl/phy/`)
- Self-checking Verilator C++ testbenches (`tb/stress/`, `tb/kat/`) & unified `Makefile` (`make sim_all`)
- Host C11 MKA v3 SA driver API (`sw/driver/nex_macsec_api.h`, `sw/driver/nex_macsec_api.c`)
- Vendor-neutral SerDes integration guide (`docs/serdes_integration_guide.md`)

## 7. Roadmap & Readiness
- **Completed & Verified (Stages 1–7):**
  - Stage 1: Repo scaffold, `nex_net_pkg.sv`, and `Makefile`.
  - Stage 2: `nex_credit_fifo.sv` (64 B→96 B 2-beat deficit stress passed).
  - Stage 3: `nex_p4_parser.sv` & `nex_mat_engine.sv` (VLAN+IPv4+VXLAN-GPE parse passed).
  - Stage 4: `nex_int_engine.sv` (INT-MD shim exclusion + UDP Telemetry Report v1.0 passed).
  - Stage 5: `nex_ghash_koa_pipe.sv` & `nex_macsec_top.sv` (IV, replay, `E=1/C=0` bypass, Strict drop passed).
  - Stage 6: `nex_flexe_shim.sv` & `nex_serdes_wrap.sv` (`0x4B`/`0x5` OH + hitless `CR→CA→C` passed).
  - Stage 7: `nex_macsec_api.c` C11 compile check & full `make sim_all` regression passed.
- **Pending Execution (Stage 8+):**
  - Full 14-round unrolled `nex_aes256_ctr_pipe.sv` + end-to-end `nex_net_edge_top.sv` integration.
  - Ratified **IEEE 802.1AE-2018 Annex C Table C-8** KAT lockdown & **P4 INT v2.1 §5.8** bits 5–8 check.
  - FPGA/ASIC synthesis & timing closure (`≥250 MHz` 100G/512b or 200G/1024b; `≥425–450 MHz` 200G/512b).

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool / Harness | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| **Lint** | All 8 SV-2017 modules | Verilator 5.032 (`-Wall -Wno-UNUSEDPARAM -Wno-UNUSEDSIGNAL`) | **PASSED** — 0 errors | Lint Verified |
| **Stage 2** | `nex_credit_fifo.sv` | `Vnex_credit_fifo` | **PASSED** — `sent=2000 rcvd=2000 xoff_events=1 final_fill=0 credits=1024` | Unit Verified |
| **Stage 3** | `nex_p4_parser.sv` | `Vnex_p4_parser` | **PASSED** — VLAN+IPv4+VXLAN-GPE (`m_phv_valid=1`) | Unit Verified |
| **Stage 4** | `nex_int_engine.sv` | `Vnex_int_engine` | **PASSED** — `meta_len=28B` (4B shim excluded), `rem_hop=9`, `ver=1 len=6 swid=0xDEADBEEF` | Unit Verified |
| **Stage 5** | `nex_macsec_top.sv` | `Vnex_macsec_top` | **PASSED** — `icv_pass=1 replay_drop=1 bypass_ec10=1 strict_drop=1` | Unit Verified |
| **Stage 6** | `nex_flexe_shim.sv` | `Vnex_flexe_shim` | **PASSED** — `0x4B`/`0x5` OH emitted, hitless `CR→CA→C` to bank `1` (`C=0b111`) | Unit Verified |
| **Stage 7** | `nex_macsec_api.c` | `gcc -std=c11 -Wall -Wextra -Werror` | **PASSED** — Clean compile | SW Verified |
| **Regress** | Full Suite (`make sim_all`) | Verilator 5.032 + C++ TBs | **PASSED** — Stages 2–6 clean | Reg Verified |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **Pre-Synthesis Stage:** All verified metrics above are Verilator RTL simulation baselines; no post-synthesis Fmax, LUT/ALM/area, or post-PnR signoff metrics are claimed yet.
- **Pending Datapath Closure:** Full 14-round unrolled `nex_aes256_ctr_pipe.sv` and unified top-level `nex_net_edge_top.sv` wiring remain queued for the next milestone.
- **Ratified Spec Cross-Checks:** `Table C-8` (60 B GCM-AES-256 omitted-SCI expected ICV) from ratified IEEE 802.1AE-2018 Annex C and Instruction Bitmap bits 5–8 from P4 INT v2.1 Section 5.8 require confirmation before automated KAT lockdown.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal testbenches, and driver implementations are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.

## Verified Milestones (Tag: `nex-net-edge-v2.0-e2e`)

### Cryptographic & Data-Plane Verification (Verilator 5.032)
All Known-Answer Tests (KATs) execute on the full RTL hierarchy (`nex_aes256_ctr_pipe` + `nex_ghash_koa_pipe` + `nex_net_edge_top`) with zero behavioral reference substitutions.

| Suite | Standard / Vector | Scope | Result |
| :--- | :--- | :--- | :--- |
| **AES-128 / AES-256 Block Core** | FIPS 197 (App. B, C.1, C.3) | Single-block cipher correctness | **3/3 PASS** |
| **MACsec Hash Subkey (`H`)** | IEEE 802.1AE-2018 (Tables C-9, C-10) | `H = E(K, 0^128)` for GCM-AES-128/256 | **2/2 PASS** |
| **MACsec Integrity-Only ICV** | IEEE 802.1AE-2018 (Tables C-9–C-12) | 60B Table C-8 frame (`P = 0`), GCM & XPN 128/256 | **4/4 PASS** |
| **Full GCM (Conf. + Integrity)** | NIST SP 800-38D (TC4, TC16) | 60B PT + 20B AAD, CTR encryption + partial-block mask + tag | **2/2 PASS** |

**Total:** **11/11** KATs passing bit-for-bit on cycle-accurate Verilator simulation.

### Synthesis Readiness & Timing Constraints
- **Conversion & Elaboration:** Clean elaboration through `sv2v v0.0.13` → Yosys (`hierarchy -check`, `proc/opt/fsm/memory`, `check -assert`) with zero syntax errors and zero inferred latches.
- **Timing Target (`nex_net_edge_top.sdc`):** Constrained at **250 MHz (`4.0 ns`)** for the standalone crypto/data-plane core (`clk_core`), with asynchronous clock-group scaffolding for multi-clock full-chip integration (`clk_core`, `clk_serdes`, `clk_csr`).
- **Pre-Silicon Engineering Notes:**
  - AES-128/256 round and key-expansion logic is currently combinational per block (1 block/cycle throughput in simulation); pipelining rounds or registering the key schedule is planned for ≥250 MHz post-PnR timing closure.
  - Physical signoff (OpenLane 2 / `sky130A`), formal equivalence/model checking (SymbiYosys), and pre-silicon side-channel assessment remain on the roadmap.
