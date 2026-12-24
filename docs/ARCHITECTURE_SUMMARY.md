# NEX Platform — Architecture Summary

Status: public summary. Implementation details are private.

## Layering
1. Verified baseline SoC (`shakti-c-class-verified` @ `v3.0.0`).
2. Reusable IP backbones (private implementation):
   - `rv-safe` — compute, fault-tolerance and functional-safety backbone
   - `pqc-rot` — hardware root-of-trust and crypto subsystem
   - `dsp-ctrl` — DSP, FFT/FIR, motor and power control accelerators
   - `ams-afe` — mixed-signal anchor macro (open-PDK target)
3. Thin vertical wrappers (one per target sector), reusing the backbones.

## Reuse model
- One source of truth for memory map, bus fabric, PMP/security boundary, verification flows, software BSP.
- Vertical wrappers add only sector-specific integration, software and documentation.
- No core RTL is duplicated per vertical.

## Baseline reference
The baseline v3.0.0 architecture, memory map, Zone B CSR map and edge-AI accelerator specification
are documented in the public baseline repository:
`shakti-c-class-verified/soc/ARCHITECTURE.md`.
