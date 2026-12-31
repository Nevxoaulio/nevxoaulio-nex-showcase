# === arty_a7_100t.xdc (Primary: XC7A100TCSG324-1; pin-compatible with Arty A7-35T) ===
set_property -dict { PACKAGE_PIN E3  IOSTANDARD LVCMOS33 } [get_ports { clk_100m }];
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { clk_100m }];
set_property -dict { PACKAGE_PIN C2  IOSTANDARD LVCMOS33 } [get_ports { rst_btn_n }];

set_property -dict { PACKAGE_PIN D10 IOSTANDARD LVCMOS33 } [get_ports { uart_tx }];
set_property -dict { PACKAGE_PIN A9  IOSTANDARD LVCMOS33 } [get_ports { uart_rx }];

set_property -dict { PACKAGE_PIN A8  IOSTANDARD LVCMOS33 } [get_ports { sw[0] }];
set_property -dict { PACKAGE_PIN C11 IOSTANDARD LVCMOS33 } [get_ports { sw[1] }];
set_property -dict { PACKAGE_PIN C10 IOSTANDARD LVCMOS33 } [get_ports { sw[2] }];
set_property -dict { PACKAGE_PIN A10 IOSTANDARD LVCMOS33 } [get_ports { sw[3] }];

set_property -dict { PACKAGE_PIN D9  IOSTANDARD LVCMOS33 } [get_ports { btn[0] }];
set_property -dict { PACKAGE_PIN C9  IOSTANDARD LVCMOS33 } [get_ports { btn[1] }];
set_property -dict { PACKAGE_PIN B9  IOSTANDARD LVCMOS33 } [get_ports { btn[2] }];
set_property -dict { PACKAGE_PIN B8  IOSTANDARD LVCMOS33 } [get_ports { btn[3] }];

set_property -dict { PACKAGE_PIN H5  IOSTANDARD LVCMOS33 } [get_ports { led[0] }];
set_property -dict { PACKAGE_PIN J5  IOSTANDARD LVCMOS33 } [get_ports { led[1] }];
set_property -dict { PACKAGE_PIN T9  IOSTANDARD LVCMOS33 } [get_ports { led[2] }];
set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } [get_ports { led[3] }];

# Pmod JA: Gate outputs + STO + fault_latch
set_property -dict { PACKAGE_PIN G13 IOSTANDARD LVCMOS33 SLEW FAST } [get_ports { pwm_out[0] }];
set_property -dict { PACKAGE_PIN B11 IOSTANDARD LVCMOS33 SLEW FAST } [get_ports { pwm_out[1] }];
set_property -dict { PACKAGE_PIN A11 IOSTANDARD LVCMOS33 SLEW FAST } [get_ports { pwm_out[2] }];
set_property -dict { PACKAGE_PIN D12 IOSTANDARD LVCMOS33 SLEW FAST } [get_ports { pwm_out[3] }];
set_property -dict { PACKAGE_PIN D13 IOSTANDARD LVCMOS33 SLEW FAST } [get_ports { pwm_out[4] }];
set_property -dict { PACKAGE_PIN B18 IOSTANDARD LVCMOS33 SLEW FAST } [get_ports { pwm_out[5] }];
set_property -dict { PACKAGE_PIN A18 IOSTANDARD LVCMOS33 } [get_ports { sto_2lto_o }];
set_property -dict { PACKAGE_PIN K16 IOSTANDARD LVCMOS33 } [get_ports { fault_latch_o }];

# Pmod JB: External protection inputs (pull-up safe defaults where needed)
set_property -dict { PACKAGE_PIN E15 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { desat_ext_n[0] }];
set_property -dict { PACKAGE_PIN E16 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { desat_ext_n[1] }];
set_property -dict { PACKAGE_PIN D15 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { desat_ext_n[2] }];
set_property -dict { PACKAGE_PIN C15 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { fast_oc_ext_n }];
set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { estop_ext_n }];
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { gate_rdy }];

# Pmod JC: AD2S1210 SPI & control
set_property -dict { PACKAGE_PIN U12 IOSTANDARD LVCMOS33 } [get_ports { rdc_sclk }];
set_property -dict { PACKAGE_PIN V12 IOSTANDARD LVCMOS33 } [get_ports { rdc_cs_n }];
set_property -dict { PACKAGE_PIN V10 IOSTANDARD LVCMOS33 } [get_ports { rdc_mosi }];
set_property -dict { PACKAGE_PIN V11 IOSTANDARD LVCMOS33 } [get_ports { rdc_miso }];
set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports { rdc_sample_n }];
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports { rdc_a0 }];
set_property -dict { PACKAGE_PIN T13 IOSTANDARD LVCMOS33 } [get_ports { rdc_a1 }];
set_property -dict { PACKAGE_PIN U13 IOSTANDARD LVCMOS33 } [get_ports { rdc_reset_n }];

# Pmod JD: AD2S1210 faults + encoder fallback
set_property -dict { PACKAGE_PIN D4  IOSTANDARD LVCMOS33 PULLUP true } [get_ports { rdc_lot_n }];
set_property -dict { PACKAGE_PIN D3  IOSTANDARD LVCMOS33 PULLUP true } [get_ports { rdc_dos_n }];
set_property -dict { PACKAGE_PIN F4  IOSTANDARD LVCMOS33 } [get_ports { enc_a }];
set_property -dict { PACKAGE_PIN F3  IOSTANDARD LVCMOS33 } [get_ports { enc_b }];
set_property -dict { PACKAGE_PIN E2  IOSTANDARD LVCMOS33 } [get_ports { enc_z }];
