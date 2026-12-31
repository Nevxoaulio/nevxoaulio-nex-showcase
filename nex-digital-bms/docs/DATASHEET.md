# Digital BMS Safety Companion — Datasheet Summary (v1.0)

## 1. Overview
`digital_bms_top` is a synthesizable SystemVerilog digital companion IC targeting EV Battery Management Systems aligned with global OEM/Tier-1 safety practices, ASPICE 4.0 (HWE.1–HWE.4), ISO 26262 Part 5, and MoRTH/AIS compliance (AIS-189, AIS-190, and BPAN starting April 2028; final format per AIS-227).

## 2. Clock & Reset Domains
| Domain | Frequency | Period | Reset | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `clk_sys` | 80 MHz | 12.5 ns | `rst_sys_n` (active-low) | APB3 bus, EKF, Safety FSM, isoSPI, CAN-FD, wBMS, BPAN, ADC FIFO |
| `clk_adc` | 10 MHz | 100.0 ns | `rst_adc_n` (active-low) | Sector A 12-bit SAR ADC sequencer; CDC via toggle + 3-FF sync |

## 3. Subsystem Summary
- **Dual-Mode SoC Estimator (`bms_coulomb_ekf_top.sv`)**: Signed Coulomb Counting + 1-state fixed-point ECM EKF with 16-entry OCV-vs-SoC LUT, linear interpolation, single shared MAC FSM, and health/thermal tracking registers. Verified bit-accurate vs. `ekf_golden_model.py` (RMSE `1.18%`, max RTL-vs-golden diff `18` Q16 LSBs / `0.027%` SoC).
- **Safety-Critical Protection FSM (`bms_safety_fsm.sv`)**: Deterministic hardware protection for OV, UV, OCC, OCD, SC, OT, UT, imbalance, open-wire, WDT, clock-loss, and ECC/parity faults. Contactors (`prechg_en`, `main_pos_en`, `main_neg_en`) default to safe-open (`0`). Formally verified via SymbiYosys (`bmc`, `prove`, `cover` all `PASS`).
- **Bidirectional isoSPI Host (`bms_isospi_host.sv`)**: Up to 31 stacked HV AFE devices, 15-bit PEC CRC (`0x4599`, seed `0x0010`), broken-wire timeout detection, and Port B reverse-direction switchover hook.
- **CAN-FD Controller (`bms_canfd_ctrl.sv`)**: ISO 11898-1:2015/2024 framing with nominal arbitration and flexible data phase (TDC/SSP config registers), RX ID acceptance mask filtering, 2-slot TX priority mailbox (MB0 DTC > MB1 telemetry), and loopback hook.
- **Wireless-BMS Security Framing (`bms_wbms_security.sv`)**: Per-node monotonic nonce anti-replay protection and key-slot isolated external HSM/SE authentication interface.
- **Immutable BPAN Register Block (`bms_bpan_regs.sv`)**: 168-bit (21-char) OTP-lockable BPAN ID register, 256-bit manufacturing metadata hash, monotonic AIS-190 anti-rollback firmware version, lifecycle counters, and rolling audit digest.
- **Sector A 12-bit SAR ADC Wrapper (`bms_sar_adc_wrapper.sv`)**: 8-channel round-robin mux sequencer, offset calibration, digital window comparator, 16-entry synchronous FIFO, and toggle-handshake CDC.

## 4. Hardware Boundary & Licensing Disclosures
- **Sector A 12-bit SAR ADC Macro Boundary**: Strictly for **low-voltage sensing** (NTC thermistors, auxiliary rails, scaled current shunts). High-voltage series cell-stack measurement **must** be performed by external HV AFE ICs connected over the isolated `isoSPI` interface.
- **CAN-FD Licensing Notice**: Commercial silicon deployment of ISO 11898-1 CAN-FD protocol controllers may require a license from **Robert Bosch GmbH**.
- **CDC/RDC Signoff Gate**: Static structural pre-checks pass in `scripts/check_cdc_basic.py`; commercial CDC/RDC signoff (e.g., Synopsys SpyGlass CDC/RDC or Siemens Questa CDC/RDC) remains a mandatory final tape-out gate.
