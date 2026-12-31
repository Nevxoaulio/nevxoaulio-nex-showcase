# APB3 Register Map (`digital_bms_top`)
**Base Address:** `0x4000_0000` | **Data Width:** 32-bit | **Ready:** Single-cycle (`pready = 1`)

| Offset | Name | Access | Reset | Description |
| :--- | :--- | :--- | :--- | :--- |
| `0x000` | `ID_VER` | RO | `0xB050_0100` | Digital BMS Companion Version ID (`v1.0`) |
| `0x004` | `CTRL` | RW | `0x0000_0004` | `[0]` `cmd_close_req`, `[1]` `cmd_fault_clear` (W1P), `[2]` `adc_scan_en` |
| `0x010` | `EKF_I_PACK` | WO | `0x0000_0000` | `[15:0]` Signed pack current (`Q4`, Amps × 16) |
| `0x014` | `EKF_V_CELL` | WO | `0x0000_3C00` | `[15:0]` Cell voltage (`Q12`); write triggers `ekf_sample_valid` |
| `0x018` | `EKF_SOC_OUT` | RO | `0x0000_8000` | `[15:0]` `soc_est_q16`, `[16]` `ekf_busy`, `[17]` `ekf_done` |
| `0x01C` | `EKF_SEED` | WO | `0x0000_8000` | `[15:0]` Seed SoC (`Q16`); write triggers `ekf_seed_en` |
| `0x020` | `SAFETY_STATUS` | RO | `0x0000_0000` | `[11:0]` `fault_status_vec`, `[14:12]` `fsm_state_out` |
| `0x024` | `SAFETY_LATCH` | RO | `0x0000_0000` | `[11:0]` `fault_latched_vec` |
| `0x030` | `ISOSPI_CMD` | WO | `0x0000_0001` | `[15:0]` `cmd_word`, `[16]` `start_cmd` (W1P) |
| `0x034` | `ISOSPI_STAT` | RO | `0x0000_0000` | `[7:0]` `pec_err_cnt`, `[8]` `busy`, `[9]` `rx_frame_ok`, `[10]` `broken_wire` |
| `0x040` | `CANFD_MB0_ID` | WO | `0x0000_0055` | `[10:0]` MB0 DTC CAN ID, `[16]` `tx_mb0_req` (W1P) |
| `0x044` | `CANFD_STAT` | RO | `0x0000_0000` | `[10:0]` `rx_id_out`, `[11]` `tx_done`, `[12]` `rx_valid`, `[13]` `crc_err` |
| `0x050` | `BPAN_FW_VER` | RO | `0x0000_0001` | Monotonic AIS-190 anti-rollback firmware version |
| `0x054` | `BPAN_DIGEST` | RO | `0xA5A5_5A5A` | Tamper-evident rolling audit digest |
| `0x060` | `ADC_STAT` | RO | `0x0000_0010` | `[4:0]` `fifo_level`, `[5]` `fifo_empty`, `[6]` `fifo_full`, `[7]` `oor_fault` |
| `0x064` | `ADC_DATA` | RW | `0x0000_0000` | Read: `[15:0]` FIFO head (`{oor, ch[2:0], data[11:0]}`); Write `[0]=1`: pop |
