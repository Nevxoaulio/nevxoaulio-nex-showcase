# NEX Platform — Public Roadmap

Status: targets only. Nothing here is claimed verified unless it points to a captured
baseline v3.0.0 release artifact.

## Reusable IP backbones
| Backbone | Purpose | Reuse |
|---|---|---|
| NEX-RV-Safe | Compute, fault tolerance, functional-safety backbone | A/B/C/D |
| NEX-PQC-RoT | Hardware root-of-trust and crypto subsystem | A/B/C/D |
| NEX-DSP-Ctrl | DSP, FFT/FIR, motor/power control accelerators | A/B/C/D |
| NEX-AMS-AFE | Verified mixed-signal anchor macro (open PDK target) | A/B/C/D |

## Target verticals (thin wrappers over the shared backbones)
| Vertical | Target domain |
|---|---|
| A — Defense / Space | Payload and telemetry controller |
| B — Automotive / EV | EV powertrain / BMS safety island |
| C — Smart Grid / Industrial | Metering, drive and solar control |
| D — Telecom / 5G | Host CPU and low-PHY subsystem |

## Execution order
1. `rv-safe` on baseline v3.0.0
2. `pqc-rot`
3. `dsp-ctrl`
4. `ams-afe`
5. Thin vertical wrappers after backbones have minimal verified evidence

## Wording policy
Functional-safety, cybersecurity, metrology, automotive and industrial compliance
targets remain targets until backed by captured evidence and any required third-party
assessment. No certified/compliant claim is made in this showcase.
