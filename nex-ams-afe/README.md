# NEX-AMS-AFE (Engine 4)

Analog/mixed-signal front-end reference IP targeting `sky130A` (`1.8 V` nominal, `-40 °C` to `+125 °C` industrial range, `+150 °C` thermal trip anchor), tagged **`ams-afe-v1.0.0`**.

> **Honest Scope:** **Simulated (Open PDK, Schematic / Behavioral Baseline)** — **NOT** post-layout R+C extracted, **NOT** silicon-proven.

## Gate 0–3 Highlights (`tt` Corner)
| Sub-Block | Key Metric | Result | Status |
| :--- | :--- | :--- | :--- |
| **Gate 1: Bandgap Reference** | `VREF` @ `27 °C` / Tempco | `1.2558 V` / `25.40 ppm/°C` | Schematic |
| **Gate 1: PTAT Thermal Sensor** | `dVBE` @ `150 °C` trip anchor | `77.75 mV` | Schematic |
| **Gate 2: StrongARM Comparator** | Decision delay @ `1 mV` ovd | `308.0 ps` | Schematic |
| **Gate 2: TG CDAC Switch** | Settling error (`2.048 pF`, `50 ns`) | `< 1e-12 mV` | Schematic |
| **Gate 2: 2-Stage Miller OTA PGA** | `A0` / GBW / Phase Margin | `75.98 dB` / `18.93 MHz` / `111.6°` | Schematic |
| **Gate 3: DSM2 + `sinc3` Filter** | SNDR / ENOB (`OSR=256` / `1024`) | `104.24 dB` / `129.67 dB` | Quantization-only |

See [`SHOWCASE_REPORT.md`](./SHOWCASE_REPORT.md) for full `tt`/`ff`/`ss` corner spreads and explicit post-layout/silicon status.

## Pending Work (Future `v1.1.0`)
- Monte Carlo (`N = 200`), line regulation, and LDO dropout/load regulation sweeps.
- Analog layout, Netgen LVS, and Magic C-only / full R+C parasitic extraction.
- Silicon bench characterization.

*Note: Proprietary netlists, layout data, and PDK files are excluded from this public showcase repository.*
