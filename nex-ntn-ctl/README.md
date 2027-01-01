# NEX-NTN-CTL — LEO/NTN DVB-S2X Acquisition, Doppler & Digital Beam-Control Hub

## 1. Executive Hook
**NEX-NTN-CTL** is a zero-stub, deterministic **SystemVerilog-2017** LEO/NTN baseband control and phased-array steering hub combining **TAI/GPS/UTC epoch conversion**, **3GPP Rel-17+ SIB19 2nd-order polynomial Doppler & delay pre-compensation**, **ETSI EN 302 307-2 DVB-S2X Format 0/2/3 super-frame framing & FEC descriptor wrapping**, and a **two-tier 50 MHz SPI + <100 ns fast-latch beam-steering hub** targeting commercial Ka-band BFICs (**Axiro/Renesas F6522 Tx** and **F6212 Rx**). Across **Stages 1–7**, all **14 SystemVerilog-2017 modules pass Verilator 5.032 strict lint (`-Wall -sv`) with 0 errors**, the **golden orbital & DVB-S2X vector suites** pass, the **self-checking Verilator C++ top-level regression (`make sim`) passes** (`SYS_ID_REV=0x4e540100`, epoch conversion, SIB19 commit & TX-gate release, **15 ns Tier 2 fast-latch**, and SF→FEC descriptor handshake), and **SymbiYosys formal BMC (`smtbmc z3`, depth 32)** proves the Tier 2 `<100 ns` latency bound and strobe gating invariant (`DONE PASS, rc=0`). **OpenLane 2 `sky130A` physical implementation** is staged (`openlane/nex_ntn_ctl_top/config.json`) as the next milestone.

## 2. The Problem It Solves
- **Extreme LEO Doppler & RTT Sweeps:** A 600 km circular LEO orbit (`7.5617 km/s`, `12.84 min` pass) induces up to **+/-691.57 kHz** Ka-band Doppler (30 GHz) and **3.7–18.0 ms** RTT sweeps. `ntn_sib19_poly.sv`, `ntn_nco_mixer.sv`, and `ntn_frac_delay.sv` track the 2nd-order `ta-Common` / `ta-Drift` / `ta-DriftVariant` polynomial in hardware with a **T430 watchdog** that safely asserts `tx_gate_inhibit_o` on stale ephemeris.
- **Epoch Offset Catastrophic Pointing Errors:** Confusing GPS, UTC, and TAI introduces **136.1 km** (`GPS-UTC = 18 s`), **143.7 km** (`TAI-GPS = 19 s`), or **279.8 km** (`TAI-UTC = 37 s`) of along-track orbital error. `ntn_epoch_conv.sv` maintains hardware-synchronized TAI, GPS, and UTC epoch counters from 1PPS + ToD loads.
- **Standard-Exact DVB-S2X Super-Frame Alignment:** `s2x_sf_ctrl.sv`, `s2x_plh_gen.sv`, and `s2x_fec_wrap.sv` sequence the **612,540-symbol** ETSI EN 302 307-2 Format 0/2/3 super-frame (including 639 Format 2 pilots ending at symbol `611,629`) and emit cycle-accurate `sf_boundary_o` strobes to synchronize both FEC descriptors and beamformer swaps.
- **Sub-100 ns Deterministic Beam Switching Without Vendor Lock-In:** Tier 1 (`bf_lut_ram.sv` + `bf_spi_master.sv`) preloads on-chip BFIC RAM at up to **50 MHz SCLK** using a **64×64 programmable command-descriptor ROM** that isolates NDA-gated vendor register maps from RTL. Tier 2 (`bf_fast_trig_fsm.sv`) executes a deterministic **<100 ns** (`45 ns` sequence, `15 ns` latch pulse in sim) hardware strobe aligned to DVB-S2X super-frame boundaries.

## 3. Target Industries & Real-World Applications
- **LEO/MEO Satellite User Terminals (UTs):** Ka/Ku/S-band flat-panel electronically steered antennas (ESAs) requiring hitless beam tracking across rapid LEO passes.
- **Regenerative NTN Payloads & Gateways:** On-board baseband processors needing deterministic DVB-S2X super-frame control coupled with multi-bus 1.8 V BFIC steering.
- **Sovereign & Defense SATCOM Modems:** Zero-stub, vendor-neutral SystemVerilog-2017 RTL with strict pre-NDA / post-NDA separation for commercial phased-array ICs.

## 4. Strategic & Ecosystem Impact
- **Verified Standards Alignment:** **3GPP Rel-17+ TS 38.331 SIB19** (`ta-Common`, `ta-Drift`, `ta-DriftVariant`, T430 watchdog), **ETSI EN 302 307-2** DVB-S2X Format 0/2/3 super-frame framing, and **TAI / GPS / UTC** epoch handling.
- **NDA-Clean IP Boundary:** Vendor-specific opcodes, gain-table offsets, and calibration maps for **Axiro/Renesas F6522 (8-ch Tx)** and **F6212 (16-ch Dual-Beam Rx)** are loaded at runtime into the `64×64` descriptor ROM—zero proprietary register maps live in RTL.
- **Reproducible Verification & Formal Proof:** Single-command Verilator lint (`make lint`), golden vector generation (`make vectors`), C++ self-checking regression (`make sim`), and formal BMC (`sby -f formal/bf_fast_trig_fsm.sby`).

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Control & Status (`rtl/csr/`):**
  - `ntn_axi_csr.sv`: 32-bit AXI4-Lite slave (`4 KB` aperture) with atomic `SIB19_COMMIT` shadow latching, epoch offset config, DVB-S2X mode control, and beamformer trigger CSRs (`SYS_ID_REV = 0x4E540100`).
- **Timing & Doppler Engine (`rtl/timing/` + `rtl/doppler/`):**
  - `ntn_epoch_conv.sv`: 1PPS + ToD loader outputting hardware-aligned 64-bit `tai_sec_o`, `gps_sec_o`, and `utc_sec_o`.
  - `ntn_sib19_poly.sv`: 2nd-order SIB19 polynomial evaluator with T430 watchdog and `tx_gate_inhibit_o`.
  - `ntn_nco_mixer.sv`: 48-bit phase-accumulator NCO complex mixer (`16-bit signed I/Q`).
  - `ntn_frac_delay.sv`: Linear fractional-delay interpolator (sign-extended `25-bit` intermediate arithmetic, 0 `WIDTHEXPAND` warnings).
- **DVB-S2X Framing & FEC Wrapper (`rtl/dvbs2x/`):**
  - `s2x_sf_ctrl.sv`: `612,540`-symbol Format 0/2/3 super-frame sequencer (`SFH`, `SOSF`, `SFFI`, Format 2/3 pilots, `sf_boundary_o`).
  - `s2x_plh_gen.sv`: SOF + Reed-Muller `(64,7)` PLS physical-layer header generator.
  - `s2x_fec_wrap.sv`: 32-bit AXI4-Stream FEC descriptor master (`tvalid`/`tready`/`tdata`/`tlast`).
- **Two-Tier Beam-Steering Hub (`rtl/beam/` + `tb/vip/`):**
  - `bf_lut_ram.sv`: Dual-port beam-state LUT RAM (`512 × 32-bit`) feeding Tier 1 SPI preloads.
  - `bf_spi_master.sv`: Multi-bus `50 MHz` 1.8 V SPI master with `64 × 64-bit` programmable command-descriptor ROM.
  - `bf_fast_trig_fsm.sv`: Deterministic `<100 ns` Tier 2 fast-latch / `bf_idx_sel_o[5:0]` GPIO FSM.
  - `bf_f6522_model.sv` & `bf_f6212_model.sv`: Cycle-accurate behavioral VIP models for pre-NDA simulation.
- **Top-Level Integration (`rtl/top/`):**
  - `nex_ntn_ctl_top.sv`: Unified wrapper connecting AXI4-Lite CSR, timing/Doppler chain, DVB-S2X sequencer/FEC wrapper, 50 MHz SPI master, and Tier 2 fast-latch FSM.

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Full SystemVerilog-2017 RTL (`13` synthesizable modules + `ntn_ctl_pkg.sv` across `rtl/pkg/`, `rtl/csr/`, `rtl/timing/`, `rtl/doppler/`, `rtl/dvbs2x/`, `rtl/beam/`, `rtl/top/`)
- Behavioral BFIC VIP models (`tb/vip/bf_f6522_model.sv`, `tb/vip/bf_f6212_model.sv`) & C++ top-level regression (`tb/test/tb_nex_ntn_ctl.cpp`)
- Golden orbital & DVB-S2X Python vector generators (`models/leo_pass_golden.py`, `models/dvbs2x_vec_gen.py`)
- SymbiYosys formal BMC harness (`formal/bf_fast_trig_fsm_formal.sv`, `formal/bf_fast_trig_fsm.sby`)
- OpenLane 2 `sky130A` configuration & SDC (`openlane/nex_ntn_ctl_top/config.json`, `openlane/nex_ntn_ctl_top/base.sdc`)
- NDA-ready beamformer profile integration guide (`docs/nda_bf_profile_guide.md`)

## 7. Roadmap & Readiness
- **Completed & Verified (Stages 1–7):**
  - **Stage 1:** Repository scaffold, `ntn_ctl_pkg.sv`, and `leo_pass_golden.py` (`771` LEO samples).
  - **Stage 2:** Timing & Doppler RTL (`ntn_epoch_conv`, `ntn_sib19_poly`, `ntn_nco_mixer`, `ntn_frac_delay`) linted clean.
  - **Stage 3:** DVB-S2X framing & FEC wrapper (`s2x_sf_ctrl`, `s2x_plh_gen`, `s2x_fec_wrap`) + `dvbs2x_vec_gen.py` verified.
  - **Stage 4:** Two-tier 50 MHz beam-steering hub (`bf_lut_ram`, `bf_spi_master`, `bf_fast_trig_fsm`) + F6522/F6212 VIPs linted clean.
  - **Stage 5:** Top-level integration (`ntn_axi_csr`, `nex_ntn_ctl_top`) & C++ regression (`tb_nex_ntn_ctl.cpp`) passing.
  - **Stage 6:** SymbiYosys formal BMC proof (`bf_fast_trig_fsm`) **PASS** & OpenLane 2 `sky130A` config staged.
  - **Stage 7:** NDA-ready beamformer integration guide (`docs/nda_bf_profile_guide.md`) & sanitized showcase README published.
- **Pending Execution (Stage 8+):**
  - Execute OpenLane 2 `sky130A` physical implementation (synthesis, PnR, Magic DRC, Netgen LVS, timing closure).
  - Bind post-NDA Axiro/Renesas F6522/F6212 binary descriptor profiles for hardware-in-the-loop (HIL) validation.

## 8. Verification & Proof Summary

| Stage | Check / Target | Tool / Harness | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| **Lint** | All 14 SV-2017 modules | Verilator 5.032 (`-Wall -sv`) | **PASSED** — 0 errors across Stages 1–5 | Lint Verified |
| **Vectors** | `leo_pass_golden.py` | Python 3 | **PASSED** — 771 samples (`Ka_30: +/-691.57 kHz`, `136.1–279.8 km` epoch error) | Model Verified |
| **Vectors** | `dvbs2x_vec_gen.py` | Python 3 | **PASSED** — 639 Format 2 pilots end at sym `611,629 <= 612,540` | Model Verified |
| **Stage 5** | `nex_ntn_ctl_top` | Verilator C++ (`tb_nex_ntn_ctl.cpp`) | **PASSED** — `SYS_ID_REV=0x4e540100`, `TAI=100 GPS=81 UTC=63`, `tx_gate_inhibit=0`, **15 ns** Tier 2 latch (`IDX_SEL=17`), SF→FEC handshake | Reg Verified |
| **Stage 6** | `bf_fast_trig_fsm` | SymbiYosys (`smtbmc z3`, depth 32) | **PASSED** — `<100 ns` latency bound & `latch_en_n_o` gating proven (`1 s` runtime, `rc=0`) | Formal Verified |
| **Stage 6** | `sky130A` PnR Config | OpenLane 2 (`config.json`, `base.sdc`) | **STAGED** — `CLOCK_PERIOD = 10.0 ns`, `FP_CORE_UTIL = 40`, LVS/DRC enabled (not yet run) | Staged |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **Pre-Physical-Signoff Stage:** All verified metrics above are Verilator RTL simulation and SymbiYosys formal BMC proofs; OpenLane 2 `sky130A` synthesis, PnR, DRC, and LVS are staged but **not yet executed**.
- **Pre-NDA Behavioral BFIC Models:** `bf_f6522_model.sv` and `bf_f6212_model.sv` use generic slot/channel decoding for pre-NDA simulation; vendor-specific opcodes and calibration curves must be loaded into the `64×64` descriptor ROM post-NDA.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal testbenches, formal harnesses, and NDA integration guides are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
