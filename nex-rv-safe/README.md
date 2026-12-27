# NEX-RV-Safe Engine 1 — Verification & Benchmark Summary (Sanitized)

*This document summarizes simulation and formal verification metrics for the NEX-RV-Safe configurable safety wrapper. All results are open-EDA simulation/formal-verification results; no third-party certification or silicon-proven claim is made.*

## Architecture Scope
* **Baseline Core Compatibility:** Dual-chassis architecture supporting RV64 (SHAKTI C-Class v3.0.0 baseline, OpenSBI + Linux + BusyBox boot verified in simulation) and RV32IM portability.
* **Operating Modes:**
  * **Mode A (Defense/Space):** Triple Modular Redundancy (TMR) bitwise majority voting (`rv_safe_tmr_voter`) for SEU masking.
  * **Mode B (Automotive/EV):** Dual-Core Lockstep (DCLS) with 2-cycle staggered delay (`rv_safe_dcls_top`), SECDED (72,64) ECC SRAM (`rv_safe_ecc_sram`), windowed watchdog (`rv_safe_windowed_wdt`), and sticky fault aggregator (`rv_safe_err_agg`).
  * **Mode C (Smart Grid/Industrial):** Deterministic single-core execution with watchdog and ECC protection.
  * **Mode D (Telecom/5G):** Host CPU subsystem integration baseline.

## Verification Results Summary

| Block / Campaign | Verification Method | Toolchain | Result |
| :--- | :--- | :--- | :--- |
| `rv_safe_ecc_sram` | Lint (`-Wall`) + Unit TB (clean R/W, 1-bit CE, 2-bit UE) | Verilator 5.032 / Icarus Verilog | **PASS** |
| `rv_safe_windowed_wdt` | Lint (`-Wall`) + Unit TB + BMC Formal (depth 20) | Verilator 5.032 / SymbiYosys + Z3 | **PASS (rc=0)** |
| `rv_safe_err_agg` | Lint (`-Wall`) + Unit TB + BMC Formal (depth 20) | Verilator 5.032 / SymbiYosys + Z3 | **PASS (rc=0)** |
| `rv_safe_dcls_top` | Lint (`-Wall`) + Unit TB + BMC Formal (depth 16) | Verilator 5.032 / SymbiYosys + Z3 | **PASS (rc=0)** |
| `rv_safe_dcls_top` FI | 10,000 randomized single/double/multi-bit fault trials | Icarus Verilog | **10,000 / 10,000 Detected (100.00%, 0 missed)** |
| `rv_safe_tmr_voter` | Lint (`-Wall`) + Unit TB (lanes A/B/C SEU) + BMC Formal (depth 2) | Verilator 5.032 / SymbiYosys + Z3 | **PASS (rc=0)** |
| CI Automation | Automated multi-IP + vertical wrapper matrix | GitHub Actions | **9 / 9 Checks Green** |

## Functional Safety Readiness Artifacts
* `fusa/fmeda_template.csv`: Structured FMEDA baseline linking safety mechanisms to verification evidence.
* `fusa/ASPICE_HWE_TRACE.md`: Traceability matrix covering `HWE.1`–`HWE.4`.
