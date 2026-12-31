# NEX-Digital-Metrology — Digital Metrology DSP & Sigma-Delta Companion IC

## 1. Executive Hook
**NEX-Digital-Metrology** is a **polyphase energy-metering and embedded IEC 61000-4-30 Class S power-quality DSP companion IC** engineered to match **Analog Devices ADE9430** mixed-signal metrology performance while integrating Indian smart-meter compliance hooks (**IS 16444 Parts 1 & 2**, **IS 15959 Parts 1–3**, and 4-tier magnetic-tamper immunity) directly in silicon rather than offloading Class S mathematics to an external microcontroller. It delivers (1) a **32 kSPS / 8 kSPS dual-tap `sinc3`/`sinc4` decimation pipeline** with a 29-bit wrap-around CIC engine and bypassable DC-blocking HPF, (2) an **embedded IEC 61000-4-30 Class S aggregation state machine** (`10/12-cycle` → `150/180-cycle` → `10-min` → `2-h` UTC-aligned rollovers with dip/swell/interruption/RVC hysteresis), (3) an **ADE9430-compatible 20 MHz SPI control block** with `WR_LOCK` (`0x3C64`/`0x4AD1`), CRC-16-CCITT, and transaction audit registers, and (4) an **IS 15959 atomic shadow-freeze snapshot buffer** paired with **IS 16444 magnetic-tamper latching** (`67 mT` DC stray, `0.27 T` DC abnormal, `0.5 mT` AC stray, `10 mT` AC abnormal). All 5 signoff gates passed cleanly under **Verilator 5.032 `-Wall`** with **418 official ADE9430 registers** parsed directly from ADI's `no-OS` driver header, **32/32 zero-LSB bit-true CIC matches**, **-83.93 dB** FFT worst spur, and **±18.5 ppm/°C** residual temperature-drift modeling.

## 2. The Problem It Solves
- **High-Dynamic-Range Revenue Metrology Without External PQ Offload:** Reference metrology AFEs such as the ADE9430 achieve 101 dB SNR at 8 kSPS and 10,000:1 dynamic range, but rely on an external ARM Cortex host running the optional proprietary `ADSW-PQ-CLS` library for full IEC 61000-4-30 Class S compliance. Embedding the Class S aggregation FSM, event hysteresis detector, and 24-bit internal 1,024-pt FFT path on-chip removes host-CPU jitter and guarantees contiguous, gap-free UTC-aligned power-quality logging.
- **Passband Droop vs. Fault-Detection Latency:** A standalone 8 kSPS `sinc4` (`R = 512`) droops `-1.628 dB` by `1,344 Hz`. Pairing a 32 kSPS `sinc4` (`R = 128`, 29-bit wrap-around integrators) with a 4× decimating droop-compensating IIR LPF preserves a flat `0.1 dB` passband to `1.344 kHz` at 8 kSPS, while a programmable `sinc3` tap (`46.51 µs` group delay) serves low-latency protective fault detection and a bypassable HPF preserves DC-offset-sensitive measurements.
- **Magnetic-Tamper Immunity & Skew-Free DLMS/COSEM Snapshots:** Indian smart-meter tenders under IS 16444 / IS 15959 demand simultaneous, skew-free instantaneous profile snapshots alongside continuous monitoring for DC/AC magnetic tampering that can saturate iron-core CTs. Hardware shadow-freeze registers (`SNAPSHOT_FREEZE`, `0x0804`) capture `AIRMS`, `AVRMS`, `AWATT`, and `INRMS` in a single clock cycle, while 4-tier tamper comparators latch events and neutral-current magnitude into a W1C queue (`TAMPER_STATUS`, `0x0800`).

## 3. Target Industries & Real-World Applications
- **Transformer-Operated & Whole-Current Smart Meters (Primary):** Utility deployments targeting **IS 16444 Part 1** (Class 1.0/2.0) and **Part 2** (Class 0.2S/0.5S/1.0S) over 10,000:1 dynamic range with **IS 15959 Parts 1–3** DLMS/COSEM interoperability.
- **Grid-Edge Power Quality Analyzers & Substation Monitors:** Continuous **IEC 61000-4-30 Class S** monitoring covering dips, swells, interruptions, RVCs, flicker (`Pst`/`Plt`), unbalance, and `≥40` harmonics without requiring external GNSS sync (`±30 ppm` XTAL yields `±2.59 s/24 h` vs. `±5 s/24 h` Class S limit).
- **Industrial Switchgear & Energy Management Sub-Meters:** 3P4W wye (`240 V rms L-N`) and 3P3W delta (`250 V rms L-L`) metering panels compatible with `EVAL-ADE9430ARDZ`-style resistor-divider and CT/Rogowski front ends.

## 4. Strategic & Ecosystem Impact
- **Single-Source-of-Truth Register Provenance:** Zero guessed or hallucinated hex offsets — all 418 ADE9430 register addresses were ingested directly from ADI's official `no-OS` `ade9430.h`, and all Theory-of-Operation scaling equations (`xRMS`, `xWATT`, `xPF`, 42/45-bit energy accumulators, `IPEAK`/`VPEAK` `2^5` shift, `TEMP_RSLT`) were verified against uploaded ADE9430 Rev. 0 datasheet pages (pp. 25–27, 32, 34).
- **Deterministic Fixed-Point Sizing:** Sized for `≥28–32-bit` internal headroom above `±74,532,013` peak full-scale codes (`+29.19 dB` peak margin in 32-bit datapaths), eliminating peak clipping and FFT quantization masking across 10,000:1 dynamic range.
- **Audit-Ready Utility Compliance Traceability:** Explicitly aligns verification gates to NABL/CBIP type-test checklists, environmental sweeps (`-40 °C` to `+85 °C` characterization), and reference board topologies.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Register Map & Fixed-Point Spec (`rdl/`, `doc/`, `scripts/`):**
  - `ade9430_official.h` & `ade9430_compat_regmap.csv`: 418 parsed ADI registers; verified critical/custom map (`LAST_DATA_32` `0x0423`, `RUN` `0x0480`, `LAST_DATA_16` `0x04AC`, `LAST_CMD` `0x04AE`, `EP_CFG` `0x04B0`, `WR_LOCK` `0x04BF`, `AIRMS` `0x020C`, `AVRMS` `0x020D`, `AWATT` `0x0210`, `TAMPER_STATUS` `0x0800`, `SNAPSHOT_FREEZE` `0x0804`).
- **Golden Model & CIC Decimator (`model/`, `rtl/`):**
  - `golden_metrology.py`: Bit-true wrap-around two's-complement `sinc4` (`R=128`, 29-bit), bypassable DC-blocking HPF, 24-bit 1,024-pt FFT spur analyzer, and 10,000:1 DR RMS rounding checker.
  - `sinc_decimator.sv`: Parameterized synthesizable SystemVerilog CIC decimator matching Python golden vectors bit-for-bit.
- **IEC 61000-4-30 Class S Engine (`rtl/pq_class_s_agg.sv`):**
  - Hierarchical rollover FSM (`W_10_12` → `W_150_180` [15×] → `W_10MIN` [200× / UTC tick] → `W_2HR` [12×]) paired with half-cycle dip, swell, interruption, and RVC hysteresis detectors.
- **IS 16444 / Tamper / SPI Control Block (`rtl/tamper_snapshot_spi_ctrl.sv`):**
  - `WR_LOCK` range guard (`0x0000–0x0073`, `0x0400–0x04FE`), CRC-16-CCITT (`0x1021`, seed `0xFFFF`), SPI audit mirrors, 4-tier magnetic-tamper latch with neutral-current capture, and single-cycle atomic shadow-freeze bank.
- **Calibration & Type-Test Pack (`sw/`, `doc/`):**
  - `factory_cal.py`: `xPGAIN` (`2^27`-scaled) and `TEMP_RSLT` conversion equations plus `±25 ppm/°C` full-range drift check (`-40 °C` to `+85 °C`).

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Synthesizable SystemVerilog RTL modules (`sinc_decimator.sv`, `pq_class_s_agg.sv`, `tamper_snapshot_spi_ctrl.sv`) & Verilator 5.032 C++ testbenches
- Version-controlled ADE9430-compatible register CSV/header & provenance audit script (`ade9430_compat_regmap.csv`, `gen_rdl_check.py`)
- Python bit-true fixed-point golden model (`golden_metrology.py`) & factory calibration script (`factory_cal.py`)
- Frozen fixed-point word-length spec (`fixed_point_spec.md`) & NABL/CBIP type-test readiness checklist (`nabl_cbip_checklist.md`)

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Verified):**
  - Gates 1–5 executed cleanly: 418 official ADE9430 registers ingested, `sinc_decimator.sv` zero-LSB match (`32/32`), Class S aggregation/event FSM verified (`2,400` 3 s / `12` 10 m / `1` 2 h rollovers), `WR_LOCK`/tamper/atomic snapshot verified, and calibration/NABL checklist generated.
- **Next Milestones:**
  - OpenLane 2 `sky130A` synthesis, floorplanning, and static timing closure for `sinc_decimator`, `pq_class_s_agg`, and `tamper_snapshot_spi_ctrl`.
  - Wrap full 20 MHz 4-wire SPI slave frontend (`SCLK`, `MOSI`, `MISO`, `SS`, Modes 0 & 3, burst waveform readback) around `tamper_snapshot_spi_ctrl.sv`.
  - Full-chip UVM RAL generation from SystemRDL and benchtop bring-up against an `EVAL-ADE9430ARDZ`-class 3P4W/3P3W reference board.

## 8. Verification & Proof Summary

| Gate | Check / Target | Tool / Script | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| Gate 1 | Register Map & Fixed-Point Freeze | `gen_rdl_check.py` | **PASSED** (418 ADI registers parsed; 11/11 verified, 0 pending) | Regmap Frozen |
| Gate 2 | CIC Sinc4 Golden vs. RTL & FFT | `run_gate2.sh` / Verilator 5.032 | **PASSED** (32/32, **0 bit mismatches**; `-83.93 dB` spur; `0.00397%` DR err) | RTL Verified |
| Gate 3 | IEC 61000-4-30 Class S FSM | `run_gate3.sh` / Verilator 5.032 | **PASSED** (Dip/RVC, Int, Swell; 2,400 / 12 / 1 rollovers; `52,702,092` avg) | RTL Verified |
| Gate 4 | IS 16444 / Tamper / `WR_LOCK` / Snap | `run_gate4.sh` / Verilator 5.032 | **PASSED** (`WR_LOCK` `0x3C64`/`0x4AD1`, 4-tier tamper+W1C, `LAST_CMD` `0x8040`) | RTL Verified |
| Gate 5 | Calibration & Drift Budget | `factory_cal.py` | **PASSED** (`xPGAIN=0x00045ECD`, `T=24.32 °C`, `±18.5 ppm/°C` <= `±25 ppm/°C`) | Model Verified |

### Known Limitations, Disclosures & Engineering Honesty Notes
- **ADE9430 `CRC_SPI` Direction & Mode Confirmation:** Gate 1 locked `CRC-16-CCITT` (`0x1021`, seed `0xFFFF`) and `MOSI`-side computation per ADE9430 Rev. 0 p. 34; full 4-wire SPI physical serialization (Modes 0 & 3) and burst waveform FIFO wrapping remain queued for top-level integration.
- **Analog Front-End Boundary:** This IP covers the digital metrology DSP, Class S engine, tamper FSM, and register control plane; external isolated Σ-Δ modulators or a foundry-qualified 24-bit Σ-Δ ADC macro plus 12-bit SAR temperature sensor are required for tape-out.
- **AC Magnetic Tamper Field Tolerances:** DC stray (`67 mT ±5%`) and DC abnormal (`0.27 T ±5%`) thresholds match normative utility specs; AC stray (`0.5 mT ±5%`) and AC abnormal (`10 mT`) tolerances should be re-verified against the target utility's latest tender edition prior to NABL/CBIP submission.
- **Placeholder ATE Trim Constants:** `TEMP_GAIN_DEFAULT = 42264` and `TEMP_OFFSET_DEFAULT = 15286` in `factory_cal.py` are architectural defaults pending per-die ATE characterization.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and interface snapshots only. Proprietary RTL source code, internal testbenches, commercial foundry PDKs, and licensed third-party assets are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
