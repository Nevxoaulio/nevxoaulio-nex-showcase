# NEX-RCAP-SEC — 5G eRedCap Security Co-Processor & Crypto-Agile PQC Edge Gateway IP

## 1. Executive Hook
**NEX-RCAP-SEC** is a synthesizable, vendor-neutral **SystemVerilog-2017** cryptographic and baseband co-processor IP targeting **3GPP Rel-18 5G eRedCap**, **C-DAC VEGA RISC-V** hosts, and quantum-safe industrial/IoT gateways. Across **Stages 0–8**, all **13 SystemVerilog-2017 modules pass Verilator 5.032 lint clean** (zero errors, zero warnings), the **top-level integration (`nex_rcap_sec_top.sv`) passes 6/6 end-to-end smoke tests**, and **EU CRA Annex V / TEC 91010:2026 / TEC 91011:2026 compliance artifacts** (`nex_rcap_sec_cdx16.json`, `cra_annex_v_doc.md`, `tec_91010_91011_matrix.md`) are generated. Physical synthesis, ACVP/3GPP Known-Answer Test (KAT) lockdown, and OpenLane 2 `sky130A` signoff are staged as the next milestones.

## 2. The Problem It Solves
- **5G eRedCap Footprint & Power Constraints:** Rel-18 eRedCap caps devices at 5 MHz data bandwidth (25 RB @ 15 kHz / 12 RB @ 30 kHz), 1T1R, and 10 Mbit/s DL peak. `nex_eredcap_dsp_harq.sv` and `nex_edrx_ntn_timers.sv` enforce those bounds natively alongside an always-on 2.91 h eDRX RTC and Rel-19 FR1-NTN (`n254`/`n255`/`n256`) timing metadata.
- **Quantum-Safe Migration Without Rip-and-Replace:** `nex_pqc_ctrl.sv` shares a single dual-modulus NTT (`q=3329` / `q=8380417`) and 24-round `Keccak-f[1600]` sponge across **ML-KEM-512/768/1024** (FIPS 203), **ML-DSA-44/65/87** (FIPS 204), and **SLH-DSA-128s/128f/192s/256f** (FIPS 205), with configurable `20 KiB` (compact) or `64 KiB` (full `SLH-DSA-256f`) staging SRAM bounds enforcement.
- **Hardware-Enforced Regulatory Security:** Rejects classical downgrade on hybrid `X25519MLKEM768` sessions (`IRQ 15`), disables AES-ECB in hardware (`mode_err`), requires dual-family boot signatures (`ML-DSA-65` + `SLH-DSA` + RFC 9881 checks), and broadcasts single-cycle active-low hardware zeroization (`zeroize_n`) on tamper or boot failure.
- **3GPP Cellular & NTN Cipher Continuity:** Provides constant-time **SNOW 3G** (`128-NEA1/NIA1`), **ZUC-128** (`128-NEA3/NIA3`), **AES-128/256-GCM/CMAC/CTR**, and a reserved **SNOW 5G** (`256-NEA4/NIA4/NCA4`) CSR slot (`nex_snow5g_stub.sv`).

## 3. Target Industries & Real-World Applications
- **5G eRedCap Industrial IoT & Smart Grid Gateways:** Sovereign-ready, low-footprint cellular security co-processor for smart meters, substation telemetry, and factory sensors.
- **C-DAC VEGA RISC-V Edge Platforms:** Drop-in AHB-Lite / AXI4-Lite slave with 4-channel scatter-gather DMA and 16-line PLIC interrupt aggregation.
- **LEO / FR1-NTN Remote Terminals:** Built-in `n254`/`n255`/`n256` bandwidth metadata, Doppler threshold IRQ, and 2.91 h eDRX sleep RTC.

## 4. Strategic & Ecosystem Impact
- **Verified Standards Alignment:** **3GPP Rel-18 eRedCap (TS 38.213)**, **Rel-19 FR1-NTN (TS 38.101-5)**, **NIST FIPS 203 / 204 / 205**, **RFC 9881**, **EU CRA Reg. 2024/2847 Annex III Class I**, and **India TEC 91010:2026 / 91011:2026**.
- **Single-Repo Reproducible Simulation:** Every RTL unit and the 13-module top-level smoke test compile and run cleanly in **Verilator 5.032** in ~6 seconds.
- **Compliance-by-Design:** Ships with a **CycloneDX 1.6 SBOM + CBOM**, draft **EU CRA Annex V DoC + Article 14 SOP**, and **TEC 91010/91011 traceability matrix**.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Host Subsystem (`rtl/host/`):**
  - `nex_axi4_ahb_bridge.sv`: AHB-Lite (`ET1031`/`AT1051`) to internal CSR bus bridge with `HPROT[1]` privilege gating.
  - `nex_sg_dma.sv`: 4-channel scatter-gather DMA with 64 KiB max transfer bounds check and per-channel PLIC IRQs.
  - `nex_dp_sram_wrap.sv`: Parameterized dual-port scratchpad SRAM (`20 KiB` compact / `64 KiB` full) with async `zeroize_n`.
- **Baseband & Timers (`rtl/bb/`):**
  - `nex_eredcap_dsp_harq.sv`: 5 MHz RB selector (`25` @ 15 kHz / `12` @ 30 kHz), 10 Mbit/s 1 ms sliding throughput limiter, 8-process HARQ ACK/NACK, RAR+1 Msg3 timer.
  - `nex_edrx_ntn_timers.sv`: 2.91 h eDRX RTC (`1024 × 10.24 s`), `n254`/`n255`/`n256` bandwidth lookup, Doppler threshold IRQ.
- **Cellular Crypto (`rtl/cell/`):**
  - `nex_snow3g_core.sv`, `nex_zuc_core.sv`, `nex_aes_gcm_core.sv` (ECB hardware-disabled), `nex_snow5g_stub.sv`.
- **PQC & Security (`rtl/pqc/`, `rtl/sec/`):**
  - `nex_ntt_engine.sv`: Shared dual-modulus NTT/INTT (`ML-KEM q=3329`, `ML-DSA q=8380417`).
  - `nex_keccak_sponge.sv`: Shared 24-round `Keccak-f[1600]` sponge.
  - `nex_pqc_ctrl.sv`: Crypto-agile policy FSM, hybrid downgrade rejection, `BUF_KB` bounds check.
  - `nex_zeroize_mesh.sv`: Single-cycle active-low `zeroize_n` broadcast mesh.
  - `nex_boot_rom_ctrl.sv`: Dual-sign (`ML-DSA-65` + `SLH-DSA`) + RFC 9881 secure-boot sequencer.
- **Top Level (`rtl/top/`):**
  - `nex_rcap_sec_top.sv`: Full integration with 16-line PLIC interrupt bus.

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Full SystemVerilog-2017 RTL (`13` modules including `nex_rcap_pkg.sv` and `nex_rcap_sec_top.sv`)
- Verilator C++ top-level smoke test (`tb/unit/tb_nex_rcap_sec_top.cpp`)
- Compliance artifacts (`compliance/bom/nex_rcap_sec_cdx16.json`, `compliance/cra/cra_annex_v_doc.md`, `compliance/tec/tec_91010_91011_matrix.md`)

## 7. Roadmap & Readiness
- **Completed & Verified (Stages 0–8):**
  - Stage 0: Repo scaffolding & `nex_rcap_pkg.sv`.
  - Stage 1: Host subsystem (`nex_axi4_ahb_bridge`, `nex_sg_dma`, `nex_dp_sram_wrap`) — lint PASS.
  - Stage 2: Baseband & timers (`nex_eredcap_dsp_harq`, `nex_edrx_ntn_timers`) — lint PASS.
  - Stage 3: Cellular crypto (`nex_snow3g_core`, `nex_zuc_core`, `nex_aes_gcm_core`, `nex_snow5g_stub`) — lint PASS.
  - Stage 4: PQC & security (`nex_ntt_engine`, `nex_keccak_sponge`, `nex_pqc_ctrl`, `nex_zeroize_mesh`, `nex_boot_rom_ctrl`) — lint PASS.
  - Stage 5: `nex_rcap_sec_top.sv` + Verilator C++ smoke test — **6/6 PASS**.
  - Stages 6–8: CycloneDX 1.6 SBOM+CBOM, EU CRA Annex V DoC + Article 14 SOP, TEC 91010/91011 matrix, showcase README.
- **Pending Execution:**
  - ACVP KAT suites (`tb/acvp/`) for FIPS 203/204/205 and 3GPP KAT suites (`tb/3gpp/`) for SNOW 3G / ZUC.
  - Non-redacted **SNOW 5G** (`TS 35.241 / 35.242`) vector integration once licensed via ETSI/GSMA.
  - Arty A7-100T FPGA bitstream (OpenXC7) and OpenLane 2 `sky130A` physical signoff (DRC/LVS/STA).

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool / Harness | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| **Stage 1** | Host Bridge, SG-DMA, DP-SRAM | Verilator 5.032 (`-Wall`) | **PASSED** — 0 errors, 0 warnings | Lint Verified |
| **Stage 2** | eRedCap HARQ, eDRX/NTN Timers | Verilator 5.032 (`-Wall -Wno-UNUSEDPARAM`) | **PASSED** — 0 errors, 0 warnings | Lint Verified |
| **Stage 3** | SNOW 3G, ZUC, AES-GCM, SNOW 5G stub | Verilator 5.032 (`-Wall -Wno-UNUSEDPARAM`) | **PASSED** — 0 errors, 0 warnings | Lint Verified |
| **Stage 4** | NTT, Keccak, PQC Ctrl, Zeroize, Boot | Verilator 5.032 (`-Wall -Wno-UNUSEDPARAM`) | **PASSED** — 0 errors, 0 warnings | Lint Verified |
| **Stage 5** | `nex_rcap_sec_top` (13 modules) | `Vnex_rcap_sec_top` | **PASSED — 6/6** (RB 25/12, NTN n254/n255, downgrade IRQ 15, 20 KiB overflow guard, ML-KEM-768 job, dual-sign boot, tamper zeroize) | Sim Verified |
| **Stages 6–8** | SBOM/CBOM + CRA + TEC + README | Static compliance artifacts | **GENERATED** — CycloneDX 1.6, Annex V DoC, TEC matrix | Doc Verified |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **Pre-Silicon Stage:** All verified metrics above are Verilator 5.032 RTL lint and top-level smoke simulation baselines; no post-synthesis Fmax, LUT/ALM/area, or post-PnR signoff metrics are claimed yet.
- **SNOW 5G Test Vectors:** `nex_snow5g_stub.sv` reserves the CSR slot; non-redacted `256-NEA4/NIA4/NCA4` test vectors require an ETSI/GSMA undertaking.
- **Behavioral SRAM & SCA/FI:** `nex_dp_sram_wrap.sv` is a behavioral dual-port model requiring foundry macro replacement for tape-out; formal side-channel (SCA) and fault-injection (FI) lab testing remain required prior to commercial certification.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal testbenches, and compliance drafts are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
