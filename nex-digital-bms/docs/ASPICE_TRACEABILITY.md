# ASPICE 4.0 (HWE.1–HWE.4) Traceability Matrix

| Req ID (HWE.1) | Requirement Summary | Design Block (HWE.2) | Verification Evidence (HWE.3 / HWE.4) | Result |
| :--- | :--- | :--- | :--- | :--- |
| `BMS-REQ-001` | Dual-mode Coulomb counting + fixed-point EKF SoC estimation | `bms_coulomb_ekf_top.sv` | `model/ekf_golden_model.py` (`1.18%` RMSE) + `sim/tb_ekf_golden.sv` (`max_lsb_diff=18` Q16 / `0.027%`) | **PASS** |
| `BMS-REQ-002` | Deterministic safe-open contactors on fault, reset, CLKLOSS, or ECC error | `bms_safety_fsm.sv` | SymbiYosys `formal/bms_safety_fsm.sby` (`bmc`, `prove`, `cover` via `yices`) | **PASS** |
| `BMS-REQ-003` | Bidirectional isoSPI (up to 31 devices) with 15-bit PEC (`0x4599`) | `bms_isospi_host.sv` | `sim/tb_isospi_fault.sv` (valid PEC, bit-flip PEC, broken-wire timeout) | **PASS** |
| `BMS-REQ-004` | ISO 11898-1 CAN-FD framing with TDC/SSP and priority TX mailbox | `bms_canfd_ctrl.sv` | `sim/tb_canfd_loopback.sv` (MB0 priority, loopback, RX mask filter) | **PASS** |
| `BMS-REQ-005` | Wireless-BMS nonce anti-replay & HSM key-slot interface | `bms_wbms_security.sv` | `sim/tb_digital_bms_top.sv` (valid accept + replay rejection assertions) | **PASS** |
| `BMS-REQ-006` | Immutable BPAN ID, metadata hash, anti-rollback FW version, audit digest | `bms_bpan_regs.sv` | `sim/tb_digital_bms_top.sv` (OTP lock + rollback rejection assertions) | **PASS** |
| `BMS-REQ-007` | Sector A 12-bit SAR ADC wrapper (LV NTC/aux/shunt only) | `bms_sar_adc_wrapper.sv` + `sar_adc_sector_a_behav.sv` | `sim/tb_digital_bms_top.sv` + `scripts/check_cdc_basic.py` | **PASS** |
| `BMS-REQ-008` | Unified APB3 register map & SKY130A physical-design readiness | `digital_bms_top.sv` + `pnr/config.json` + `pnr/digital_bms_top.sdc` | `sim/tb_apb_top.sv` + Verilator unified top lint | **PASS** |
