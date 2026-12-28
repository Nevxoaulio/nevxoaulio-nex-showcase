<!-- NEVXOAULIO VENTURES (OPC) PRIVATE LIMITED -->
<!-- Engine: NEX-AMS-AFE (Engine 4) | Sanitized Public Showcase Report -->
<!-- SAFE FOR EXTERNAL SHARING: Zero PDK files, zero netlists, zero proprietary layout data -->

# NEX-AMS-AFE — Analog & Mixed-Signal Front-End Summary Report

**Status:** Simulated (Open PDK, Schematic / Behavioral Baseline) — **NOT post-layout RC extracted, NOT silicon-proven.**  
**Process Target:** 130 nm Open-Source PDK (`1.8 V` nominal core supply, `-40 °C` to `+125 °C` industrial range, `+150 °C` thermal trip anchor).  
**Verification Methodology:** Automated PVT corner sweeps (`tt`, `ff`, `ss`) with explicit tracking of Schematic vs C-Only vs Full R+C Extracted vs Silicon status.

---

## 1. Executive Summary Across Gates 0–3

| Sub-Block | Key Metric | Schematic / Behavioral Result | Corner Spread (`ff` – `ss`) | Post-Layout R+C | Silicon |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Gate 1: Bandgap Reference** | `VREF` @ `27 °C` | `1.2558 V` (`tt`) | `1.2516 – 1.2594 V` | Pending | Pending |
| **Gate 1: Bandgap Reference** | Tempco (`-40` to `+125 °C`) | `25.40 ppm/°C` (`tt`) | `24.99` (`ff`) / `35.38` (`ss`) | Pending | Pending |
| **Gate 1: PTAT Thermal Sensor** | `dVBE` @ `150 °C` trip anchor | `77.75 mV` (`tt`) | `77.66 – 77.76 mV` | Pending | Pending |
| **Gate 2: StrongARM Comparator** | Decision delay @ `1 mV` ovd | `308.0 ps` (`tt`) | `209.6` (`ff`) / `489.4` (`ss`) | Pending | Pending |
| **Gate 2: TG CDAC Sampling Switch** | Settling error (`2.048 pF`, `50 ns`) | `< 1e-12 mV` (≫ 12-bit 0.5 LSB) | Passed `tt` / `ff` / `ss` | Pending | Pending |
| **Gate 2: 2-Stage Miller OTA PGA** | Open-loop DC Gain `A0` | `75.98 dB` (`tt`) | `75.72` (`ff`) / `75.22` (`ss`) | Pending | Pending |
| **Gate 2: 2-Stage Miller OTA PGA** | Gain-Bandwidth Product (`CL=2.048 pF`) | `18.93 MHz` (`tt`) | `20.98` (`ff`) / `16.56` (`ss`) | Pending | Pending |
| **Gate 2: 2-Stage Miller OTA PGA** | Phase Margin | `111.6°` (`tt`) | `112.1°` (`ff`) / `110.8°` (`ss`) | Pending | Pending |
| **Gate 3: DSM1 + `sinc3` Filter** | SNDR / ENOB (`OSR=1024`, `4 kSPS`) | `84.63 dB` / `13.77 bits` | Quantization-only | Pending | Pending |
| **Gate 3: DSM2 + `sinc3` Filter** | SNDR / ENOB (`OSR=256`, `16 kSPS`) | `104.24 dB` / `17.02 bits` | Quantization-only | Pending | Pending |
| **Gate 3: DSM2 + `sinc3` Filter** | SNDR / ENOB (`OSR=1024`, `4 kSPS`) | `129.67 dB` / `21.25 bits` | Quantization-only | Pending | Pending |

---

## 2. Honest Scope & Engineering Caveats

1. **Schematic vs Post-Layout RC:** All Gate 1 and Gate 2 analog metrics are **schematic-level** results. Routing resistance, coupling capacitance, and well-proximity effects will shift delay, gain, phase margin, and tempco once Magic full R+C extraction (`extresist on`) is completed.
2. **Quantization-Only DSM Limits:** Gate 3 `DSM1`/`DSM2` results reflect ideal discrete-time quantization noise only—**excluding** `kT/C` thermal noise, `1/f` flicker noise, finite OTA gain/GBW, and clock jitter.
3. **Monte Carlo Sign-Off:** `N >= 200` mismatch + process Monte Carlo sweeps are required prior to tapeout sign-off for Bandgap Untrimmed `3σ` spread and StrongARM comparator input-referred offset.

---

## 3. Next Phase: Layout Closure & MPW Decision

- **Pre-Tapeout Checklist:** Common-centroid & guard-ring layout → Netgen LVS clean → Magic full R+C extraction → `N = 200` Monte Carlo mismatch runs → Re-measure Schematic vs Full-RC deltas.
- **MPW Target Evaluation:** Compare shuttle slot availability, harness compatibility, and packaging cost across **Efabless chipIgnite** vs **wafer.space** prior to locking final silicon submission.
<<<<<<< HEAD

## 3. v1.1.0 Additions (Schematic / Behavioral)
- **Gate 1 Bandgap Line Regulation (`1.62–1.98 V` @ `27 °C`):** `0.694 mV/V` (`tt`) / `0.689 mV/V` (`ff`) / `0.694 mV/V` (`ss`) — **PASS** (`≤ 2.0 mV/V` target).
- **Gate 1 Monte Carlo (`N = 200`, `tt_mm`):** `VREF` mean `1.2558 V`, `σ = 4.50 mV`, **`1.08%` untrimmed 3-sigma spread**.
- **Gate 3 Non-Ideal `DSM2 + sinc3` (`A0 = 75.98 dB`, `Cs = 2.048 pF` `kT/C` @ `27 °C`):**
  - `OSR = 256` (`16 kSPS`): **`100.33 dB` / `16.37 bits`** (`+0.33 dB` vs. `100 dB` ref)
  - `OSR = 1024` (`4 kSPS`): **`112.13 dB` / `18.33 bits`** (`+12.13 dB` vs. `100 dB` ref)
=======
- **Gate 1 LDO Dropout / Load Regulation (`1.50 V` out, `0–10 mA`, `w=800u, l=0.5u, nf=80`):**
  - Dropout @ `10 mA`: **`162.89 mV` (`tt`)** / **`146.92 mV` (`ff`)** / **`182.13 mV` (`ss`)** — **PASS** (`≤ 200 mV` target)
  - Load Reg (`0–10 mA`): **`0.756 mV` (`tt`)** / **`0.738 mV` (`ff`)** / **`0.772 mV` (`ss`)**
>>>>>>> 7247a74 (ams-afe/docs: record StrongARM v12 PEX corner probe and signoff notes)
