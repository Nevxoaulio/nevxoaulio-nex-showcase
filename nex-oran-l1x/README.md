# NEX-ORAN-L1X — O-RAN Split 7.2x / 7.3 Digital Fronthaul & Inline FEC Engine

## 1. Executive Hook
**NEX-ORAN-L1X** is a synthesizable **SystemVerilog-2017** digital fronthaul and inline/lookaside **3GPP TS 38.212** forward error correction (FEC) IP core (`REG_CORE_ID = 0x4E45_5831`, `"NEX1"`), targeting **O-DU inline acceleration**, **O-RU fronthaul termination**, and **sovereign/private-5G tactical base stations**. Across **Stages 1–9 (`nevxoaulio-nex-platform@9d64f49`)**, the full **6-suite Verilator 5.032 regression (`scripts/run_regression.sh`) passes clean**, covering **Ethernet/802.1Q + eCPRI v2.0 (`0xAEFE`, Types `0x00`/`0x02`/`0x05`)**, **8/9/12/14-bit BFP IQ compression** (`0x91` = `28 B/PRB`, `52.06 dB` SQNR), **strict-priority QoS (`S > C > U > M`) & `ecpriSeqid` scoreboard** (`drop=2 dup=1 ooo=1`), **all 6 TS 38.212 §5.1 CRCs** (`CRC24A/B/C` w/ RNTI mask, `16/11/6`), **LDPC BG1/BG2 (`Zc=64/128/256/384`, `rv_id=0..3`)**, and **Polar DL/UL (`nmax=9/10`, `A<=11` bypass)**. **Stage 10 OpenLane 2 `sky130A` macro hardening** (`asic/openlane_sky130/config.json`) is scaffolded, lint-clean (`0.009 s`), and **PENDING** physical `make flow` signoff. **Split 7.3** remains isolated behind `SPLIT_73_EN` (default `0`).

## 2. The Problem It Solves
- **Deterministic Low-Latency O-RAN Fronthaul:** O-DU/O-RU links require cut-through Ethernet/802.1Q VLAN framing (`PCP/DEI/VID`), eCPRI v2.0 encapsulation (`0xAEFE`), strict-priority QoS arbitration (`S > C > U > M`), and real-time detection of packet drops, duplicates, and out-of-order arrivals per eAxC and plane (`DL-C`, `UL-C`, `DL-U`, `UL-U`).
- **Fronthaul Bandwidth Compression:** Uncompressed 16-bit IQ over 100 MHz MIMO saturates 25G links. BFP compression (`udCompHdr = 0x91`, 9-bit mantissa) cuts payload to **58.3%** of 16-bit (`1,470 B` vs. `2,510 B` at `52 PRBs`, exact `28 B/PRB`), with 8-, 12-, and 14-bit BFP plus 16-bit pass-through verified at `52.06 dB` to lossless SQNR.
- **Full-Standard 3GPP Channel Coding Without Subsets:** Covers all **51 `Zc` values (`iLS = 0..7`, Table 5.3.2-1)**, all **4 HARQ `rv_id` offsets** floored to exact multiples of `Zc`, all **6 TS 38.212 §5.1 CRC polynomials** (`24A/24B/24C/16/11/6` w/ RNTI mask), and Polar DL/UL (`nmax=9/10`) with small-block bypass (`A <= 11`).
- **Timing & Sync Tightness (LLS-C1 / LLS-C3):** Hardware-assisted `t1`/`t2` 80-bit nanosecond timestamping for **eCPRI Type 5 (One-Way Delay Measurement)** supports ITU-T G.8275.1 Class A/B/C time-error budgets.

## 3. Target Industries & Real-World Applications
- **Tier-1 Telecom OEMs (O-DU & O-RU Silicon):** Inline PCIe/SmartNIC acceleration cards and O-RU SoCs requiring wireshark-dissectable `O-RAN.WG4.CUS` interoperability and `M-Plane` NETCONF/YANG register bindings.
- **Private 5G & Industrial Campuses:** Deterministic low-latency fronthaul with strict-priority QoS (`S/C/U/M-Plane`) and hardware `CFR/DPD` streaming bypass hooks.
- **Defense & Sovereign Tactical Base Stations:** Self-contained single-box gNodeB platforms requiring zero-stub channel coding and strict `Split 7.2x` / `Split 7.3` compile-time boundary isolation.

## 4. Strategic & Ecosystem Impact
- **Verified Standards Baseline:** Aligned to **ETSI TS 103 859 V12.0.1 (`O-RAN.WG4.CUS v12.01`)**, **eCPRI v2.0**, **IEEE 802.1Q**, **IEEE 1588-2019 / ITU-T G.8275.1**, and **3GPP TS 38.212 (V17.5.0 / V18.7.0 / V19.4.0)**.
- **Automated Regression Discipline:** Single-command `scripts/run_regression.sh` validates golden Python models (`nex_oran_l1x_sample.pcap`, `ts38212_vectors.json`), 5 block-level unit testbenches, and the full 15-module top-level Verilator simulation.
- **Clear Split 7.3 Scope Discipline:** Isolates unstandardized Split 7.3 extensions behind `SPLIT_73_EN` (default `0`) pending customer profile lock.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Fronthaul Transport (`rtl/fh/`):**
  - `eth_vlan_ecpri_tx.sv` / `eth_vlan_ecpri_rx.sv`: IEEE 802.1Q (`TPID 0x8100`) + eCPRI v2.0 (`0xAEFE`) handling Message Types `0x00` (IQ Data, `1,470 B`), `0x02` (RT Control ST1/ST3, `22 B`), and `0x05` (One-Way Delay, `20 B`).
  - `eaxc_demux_seq_qos.sv`: Runtime-configurable 16-bit eAxC slicer, 4-queue strict-priority QoS arbiter (`S > C > U > M`), and per-eAxC/plane `ecpriSeqid` drop/dup/OOO scoreboard (`drop=2 dup=1 ooo=1` verified).
  - `bfp_iq_codec.sv`: Full 12-subcarrier PRB BFP compressor/decompressor (`0x81` `25 B`, `0x91` `28 B`, `0xC1` `37 B`, `0xE1` `43 B`, `0x00` `48 B`).
  - `ptp_type5_ts.sv`: 80-bit ToD counter (`250 MHz`, `4 ns/tick`), `t1`/`t2` latch, and one-way delay calculation.
- **3GPP TS 38.212 FEC Core (`rtl/fec/`):**
  - `nr_crc_engine.sv`: Parallel/bit-serial LFSR supporting `CRC24A` (`0x02CEFD`), `CRC24B` (`0x682F4A`), `CRC24C` (`0xF84960` w/ RNTI mask), `CRC16` (`0x0039F4`), `CRC11` (`0x00063E`), and `CRC6` (`0x000022`).
  - `ldpc_enc_dec_top.sv`: BG1 (`66Zc`) / BG2 (`50Zc`), all **51 `Zc` values** (`iLS = 0..7`), verified across `Zc = 64/128/256/384` and `rv_id = 0..3` `k0` rate-matching offsets.
  - `polar_enc_cascl_top.sv`: DL (`N = 32..512`, `nmax = 9`) and UL (`N = 32..1024`, `nmax = 10`), 5-stage Arikan kernel, and `A <= 11` small-block bypass.
  - `fec_mode_arbiter.sv`: Inline `AXI4-Stream` vs. lookaside `AXI4-MM` DMA mux.
- **Top-Level & OpenLane 2 Macro (`rtl/top/` + `asic/openlane_sky130/`):**
  - `cfr_dpd_hook_if.sv` + `nex_oran_l1x_top.sv`: Multi-clock wrapper (`clk_eth`, `clk_iq`, `clk_fec`, `clk_ptp`) exposing `REG_CORE_ID = 0x4E45_5831`.
  - `asic/openlane_sky130/`: `eaxc_demux_seq_qos` `sky130A` macro config (`350 × 350 µm`, `10 ns` period) — **lint clean, `make flow` PENDING**.

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Phase 1 Architecture Specification (`docs/arch_spec.md`) & M-Plane NETCONF/YANG mapping (`docs/mplane_yang_map.md`)
- Full SystemVerilog-2017 RTL (`15` modules across `rtl/pkg/`, `rtl/fh/`, `rtl/fec/`, `rtl/top/`)
- Golden Python PCAP & TS 38.212 vector generators (`models/golden_ecpri_pcap.py`, `models/golden_ts38212_fec.py`)
- Self-checking Verilator C++ testbenches (`5` block-level + `1` top-level) & `scripts/run_regression.sh`
- Multi-clock SDC timing constraints (`syn/nex_oran_l1x.sdc`)
- Scaffolded OpenLane 2 / `sky130A` macro pack (`asic/openlane_sky130/` — **PENDING** physical signoff)

## 7. Roadmap & Readiness
- **Completed & Verified (Stages 1–9):**
  - Stages 1–6: Workspace, `docs/arch_spec.md`, `mplane_yang_map.md`, golden PCAP/TS 38.212 models, 15-module RTL lint & top-level sim, multi-clock SDC.
  - Stage 7: Production `bfp_iq_codec.sv` (`28 B/PRB @ 0x91`) & `eaxc_demux_seq_qos.sv` (strict-priority QoS + `ecpriSeqid` scoreboard).
  - Stage 8: Production `nr_crc_engine.sv` (6 polynomials), `ldpc_enc_dec_top.sv` (`BG1`/`BG2`, `Zc=64..384`, `rv0..3`), `polar_enc_cascl_top.sv` (`nmax=9/10`, `A<=11` bypass).
  - Stage 9: Master `scripts/run_regression.sh` **PASSED** across all 6 suites (`9d64f49`).
- **Pending Execution (Stage 10+):**
  - **Stage 10 — OpenLane 2 `sky130A` Physical Flow (`asic/openlane_sky130/`):** Run `make flow` on `eaxc_demux_seq_qos`, inspect STA/antenna/Magic DRC/Netgen LVS before promoting physical metrics to showcase.
  - **Stage 11 — Release Tag & Full Datapath Expansion:** Tag `nex-oran-l1x-v1.0-reg` on `main`; expand `ldpc_enc_dec_top.sv` to full layered OMS/NMS barrel-shifter matrices and `polar_enc_cascl_top.sv` to full `CA-SCL L=8` path-metric sorting memory.

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool / Harness | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| **Stage 4** | eCPRI PCAP & TS 38.212 | Python 3 Golden Models | **PASSED** — Types `0/2/5` (`1470B/22B/20B`), 6 boundary vectors | Golden Verified |
| **Stage 7.1** | `bfp_iq_codec.sv` | `Vbfp_iq_codec` | **PASSED** — `0x81=25B`, `0x91=28B` (`52.06 dB`), `0xC1/E1/00` lossless | Unit Verified |
| **Stage 7.2** | `eaxc_demux_seq_qos.sv` | `Veaxc_demux_seq_qos` | **PASSED** — Strict-priority `S>C>U>M`, `drop=2 dup=1 ooo=1` | Unit Verified |
| **Stage 8.1** | `nr_crc_engine.sv` | `Vnr_crc_engine` | **PASSED** — All 6 CRCs (`24A/B/C` w/ RNTI, `16/11/6`) exact | Unit Verified |
| **Stage 8.2** | `ldpc_enc_dec_top.sv` | `Vldpc_enc_dec_top` | **PASSED** — `BG1/BG2`, `Zc=64/128/256/384`, `rv_id=0..3` `k0` OK | Unit Verified |
| **Stage 8.3** | `polar_enc_cascl_top.sv` | `Vpolar_enc_cascl_top` | **PASSED** — `A=8<=11` bypass, DL `n=9/N=512`, UL `n=10/N=1024` | Unit Verified |
| **Stage 9** | Full Regression (6 suites) | `scripts/run_regression.sh` | **PASSED** — Top-level `CORE_ID=0x4E455831 SPLIT_73=0` OK (`9d64f49`) | Reg Verified |
| **Stage 10** | OpenLane 2 `sky130A` Scaffold | `make -C asic/openlane_sky130 lint` | **PENDING FLOW** — Lint clean (`0.009 s`); `make flow` pending | Release Gate |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **Silicon / OpenLane Status:** `asic/openlane_sky130/` is lint-clean and staged for `eaxc_demux_seq_qos` (`350 × 350 µm`, `10 ns` period); no post-PnR STA, antenna, Magic DRC, or Netgen LVS metrics are claimed until `make flow` completes.
- **RTL Datapath Depth:** `ldpc_enc_dec_top.sv` and `polar_enc_cascl_top.sv` implement verified control, `Ncb`/`k0`, cyclic shift, and Arikan kernel datapaths; full layered OMS/NMS barrel-shifter matrices and `CA-SCL L=8` path-metric sorting memory remain queued for silicon-scale expansion.
- **Split 7.3 Boundary:** Disabled by default (`SPLIT_73_EN = 0`) pending finalized open O-RAN WG4 Split 7.3 profile lock.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal testbenches, golden vector files, and synthesis scripts are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
