# Linux on the Shakti C-Class RV64 core: results

All results are from Verilator simulation and SKY130 synthesis. No FPGA or silicon testing.

| Result | Status |
|---|---|
| OpenSBI and Linux 7.4 boot to BusyBox user space | Verified in simulation |
| Firmware memory protected from supervisor loads and stores (PMP) | Verified in simulation |
| Low-area configuration (no FPU, reduced predictor and buffers) boots Linux to a minimal test program | Verified in simulation |

| Core logic area, SKY130 standard cells | mm2 |
|---|---|
| Starting configuration | 2.70 |
| Low-area configuration | 1.50 |

Area is from synthesis only and excludes SRAM, pads and layout overhead.
