# NEX Platform — Verification Summary (baseline only)

This summary lists what is verified in the public baseline `v3.0.0`.
No new NEX IP backbone is claimed verified in this showcase.

## Verified baseline (shakti-c-class-verified @ v3.0.0)
- C-Class RV64GC ACT compliance: 443/624 PASS (70%), documented fail categories.
- CoreMark 2.30 CoreMark/MHz (25 iterations).
- PMP isolation demo: U-mode out-of-region store traps with `mcause=0x7`.
- Differential trace vs Spike: rv64ui-p 54 PASS, 1 documented SKIP.
- C32 RV32IMAC build verified; ACT RV32 config valid, 361/362 ELFs generated;
  sample RV32I trace comparison documented; full RV32 ACT pass not claimed.
- Edge-AI accelerator: Q15 8×8 MAC array + 256-entry sigmoid LUT + 8-8-1 MLP;
  simulation PASS (`OUT_GOT=5d60 EXP=5d60`), MAC/LUT unit tests PASS.
- Software: BSP, drivers, demo ELFs build PASS, host logic tests PASS, mini RTOS PASS.
- GitHub release `v3.0.0` includes three vertical application-note PDFs.

## Not verified yet
- Any new NEX IP backbone (rv-safe, pqc-rot, dsp-ctrl, ams-afe) — implementation private.
- Full RV32IMAC ACT pass.
- Formal verification on the baseline core (RVFI not exposed).
- Tape-out, silicon power/TOPS-per-W, or any industry certification.
