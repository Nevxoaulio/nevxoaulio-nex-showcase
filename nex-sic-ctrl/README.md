# NEX-SiC-Ctrl — Sector B Safety Wrapper, AD2S1210 RDC & UPF 4.0 Power Intent (`nex_sic_ctrl_top`)

## 1. Executive Hook
**NEX-SiC-Ctrl** (`nex_sic_ctrl_top`) is a deterministic, hardware-safety-wrapped **Silicon Carbide (SiC) motor-drive control subsystem** built as a Sector B integration wrapper around the frozen `foc_svpwm_core` macro. Integrating an **AD2S1210-class Resolver-to-Digital Converter (RDC) SPI Mode 1 master**, a **formally proven hardware desaturation / shoot-through / STO protection FSM** (`sic_desat_protect_fsm`), a **100 Hz UART telemetry transmitter**, and an **IEEE 1801-2024 UPF 4.0 power-domain overlay**, it provides a silicon- and FPGA-ready safety front-end—verified end-to-end across **Icarus Verilog RDC simulation (0 errors)**, **SymbiYosys formal `bmc`/`prove`/`cover` (PASS)**, **UPF 4.0 static auditing (11 crossings, 0 deprecated tokens)**, **UPF brownout formal proof (PASS)**, and **Verilator 5.032 `-Wall` lint (0 errors)**.

## 2. The Problem It Solves
- **Deterministic SiC Fault Protection:** High-voltage SiC inverters require sub-microsecond, zero-software-latency shutdown on desaturation (DESAT), fast overcurrent, or E-stop events, with mathematically guaranteed mutual exclusion between high-side and low-side gate commands.
- **Reliable Position/Velocity Feedback:** Synchronizing AD2S1210-class resolver sampling, SPI Mode 1 configuration/readout, offset calibration, and hardware LOS/DOS/LOT fault decoding without corrupting read-only registers or stalling the control loop.
- **Auditable Power-Domain Isolation:** Ensuring that brownout or power-down of the DSP control domain unconditionally forces all 6 PWM gate outputs LOW in the always-on safety domain.

## 3. Target Industries & Real-World Applications
- **EV Traction Inverters & Commercial Electrification:** High-voltage SiC traction drives requiring hardware STO lockout, dead-time enforcement, and resolver feedback.
- **Industrial Servo Drives & Robotics:** Precision permanent-magnet synchronous motor (PMSM) controllers with deterministic PWM-synchronized RDC capture.
- **Aerospace & Defense Actuation:** Safety-critical electromechanical actuators needing formally proven fault-protection FSMs and transparent verification evidence.

## 4. Strategic & Ecosystem Impact
- **Non-Invasive Wrapper Around Frozen Core:** Keeps the `foc_svpwm_core` physical routing and antenna signoff completely untouched while adding production-grade safety, RDC, and telemetry peripherals.
- **Formally Proven Safety Properties:** SymbiYosys k-induction proofs mathematically guarantee bounded 1-cycle shutdown, dead-time enforcement, zero shoot-through, and safe isolation clamping under all reachable states.
- **Ready-to-Run FPGA Bring-Up Package:** Includes non-interactive Vivado batch scripts (`build_vivado.tcl`), Arty A7-100T / S7 fallback pin constraints, and a Python 100 Hz UART telemetry dashboard for immediate benchtop evaluation.

## 5. System Integration Snapshot (Architecture & Interfaces)
- **Core Sub-Blocks (`ip/sic-ctrl/rtl/`):**
  - `rdc_ad2s1210_ctrl` — AD2S1210 SPI Mode 1 (`CPOL=0, CPHA=1`) master with automated config initialization, PWM-synchronized pipelined position/velocity readout, offset calibration, hardware LOS/DOS/LOT fault detection, and loopback self-test.
  - `sic_desat_protect_fsm` — Deterministic 6-channel gate-protection FSM enforcing dead-time, blanking, 1-cycle unconditional trip to `ST_STO_TRIP`, latched `ST_LOCKOUT`, and explicit unlock sequencing.
  - `foc_svpwm_core_wrap` — Sector B wrapper around the frozen `foc_svpwm_core` macro.
  - `uart_telemetry_tx` — 100 Hz serial telemetry encoder streaming `Id`, `Iq`, `omega`, `theta`, dead-time, isolation, and fault flags.
  - `nex_sic_ctrl_top` — Top-level integration module connecting the RDC controller, protection FSM, FOC/SVPWM wrapper, and UART telemetry TX.
- **Power Intent (UPF 4.0):** External `nex_sic_ctrl.upf` overlay with always-on safety domain isolation clamping (`pd_dsp_iso_en`) verified structurally across 11 domain crossings.

## 6. Deliverables Checklist (Available Under NDA / License)
*Note: This public repository is a sanitized showcase. Production deliverables are licensed separately under NDA:*
- Synthesizable SystemVerilog RTL (`ip/sic-ctrl/rtl/*.sv`)
- AD2S1210 RDC simulation testbench (`ip/sic-ctrl/tb/tb_rdc_ad2s1210_ctrl.sv`)
- UPF brownout formal wrapper (`ip/sic-ctrl/tb/tb_upf_brownout.sv`)
- SymbiYosys formal configurations (`ip/sic-ctrl/formal/sic_desat_protect_fsm/*.sby`)
- IEEE 1801-2024 UPF 4.0 overlay & structural auditor (`ip/sic-ctrl/upf/nex_sic_ctrl.upf`, `check_upf_40.py`)
- Arty A7-100T / S7 fallback XDC constraints (`ip/sic-ctrl/fpga/*.xdc`)
- Non-interactive Vivado batch build script (`ip/sic-ctrl/scripts/build_vivado.tcl`)
- Python 100 Hz UART telemetry dashboard (`ip/sic-ctrl/scripts/nex_telemetry_dashboard.py`)

## 7. Roadmap & Readiness
- **Current Milestone (Completed & Verified in WSL):**
  - **RDC Simulation PASS** — Config init, pipelined readout + offset calibration, LOS/DOS fault injection, and loopback self-test (`0 errors`).
  - **Formal Proofs PASS** — SymbiYosys `bmc`, `prove`, `cover`, and `upf_brownout` all green.
  - **UPF 4.0 Check PASS** — 11 crossings verified, 0 deprecated tokens.
  - **Verilator Lint PASS** — Clean elaboration (`Verilator 5.032`, 0 errors).
- **Next Milestones:**
  - Execute `build_vivado.tcl -tclargs a7_100t` on a host with Vivado installed to generate the Arty A7-100T bitstream.
  - Flash the Arty A7-100T and run `nex_telemetry_dashboard.py` over USB-UART (`/dev/ttyUSB1` / `COM*`) for live benchtop telemetry.
  - Perform commercial low-power signoff (VC LP / Conformal LP) prior to tapeout.

## 8. Verification & Proof Summary

| Stage | Target | Status | Result / Notes | Evidence Tag |
| :--- | :--- | :--- | :--- | :--- |
| RDC Simulation | `tb_rdc_ad2s1210_ctrl.sv` | **PASSED** | Config init, pipelined readout (`theta`/`omega`), LOS/DOS fault injection, loopback self-test (`0 errors`) | Sim Measured |
| Formal BMC | `sic_desat_protect_fsm.sby bmc` | **PASSED** | Bounded model check clean across depth 20 | Formal Proven |
| Formal Proof | `sic_desat_protect_fsm.sby prove` | **PASSED** | K-induction proof closed with state-consistency invariant (`fault_latched_o` -> `ST_STO_TRIP`/`ST_LOCKOUT`) | Formal Proven |
| Formal Cover | `sic_desat_protect_fsm.sby cover` | **PASSED** | Non-vacuous high-side and low-side conduction covers reached | Formal Proven |
| UPF 4.0 Check | `check_upf_40.py` | **PASSED** | 11 crossings verified, 0 deprecated tokens | Static Audit |
| UPF Brownout | `upf_brownout.sby` | **PASSED** | Isolation clamping verified under brownout in always-on domain | Formal Proven |
| RTL Lint | Verilator 5.032 (`nex_sic_ctrl_top.sv`) | **PASSED** | 0 errors (`-Wall -Wno-WIDTH -Wno-UNUSED -Wno-PINCONNECTEMPTY`), 0.031 s | Lint Clean |
| FPGA Bitstream (OpenXC7) | `apio build` (`arty-a7-100t`) | **PASSED** | `xc7a100tcsg324-1`: **169.52 MHz** Fmax (+69% margin), 1,297 LUT (2%), 447 FF, 3 DSP48E1, 43 PAD | Bitstream Built |
| Benchtop UART | `nex_telemetry_dashboard.py` | **PENDING** | No Arty A7-100T attached to WSL (`/dev/ttyUSB1`) | Tool Ready |

### Known Limitations & Engineering Honesty Notes
- **OpenXC7 vs. Vivado & Benchtop Hardware:** Arty A7-100T bitstream generation completed via OpenXC7 (`apio build`, Yosys 0.71 + `nextpnr-xilinx`). `build_vivado.tcl` remains available for Vivado signoff. Physical flashing (`apio upload`) and UART bring-up (`nex_telemetry_dashboard.py`) require an attached Arty A7-100T board (`0403:6010`).
- **SPI `t_CSH` Margin:** In `rdc_ad2s1210_ctrl.sv`, `spi_cs_n` currently deasserts on the same clock edge as the 8th falling `spi_sclk`. Adding a 1-cycle CS hold state is recommended prior to silicon tapeout / physical AD2S1210 bring-up.
- **Commercial LP Signoff:** `check_upf_40.py` performs static structural auditing only. Commercial low-power signoff (e.g., Synopsys VC LP / Cadence Conformal LP) remains a separate tapeout gate.

## 9. IP & Security Notice
This public README contains sanitized architectural descriptions, verification summaries, and bring-up scripts only. Proprietary RTL source code, internal bus wrappers, commercial foundry PDKs, and licensed third-party assets are strictly excluded.

For licensing, evaluation access, or custom ASIC/FPGA integration inquiries, contact **hariom@nevxoaulio.com**.
