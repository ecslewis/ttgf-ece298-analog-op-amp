<!---
Tiny Tapeout Project Datasheet
Project: Telescopic Cascode Operational Amplifier
Target: GlobalFoundries 180nm CMOS (GF180MCU 3.3V)
Course: ECE298A | Authors: Qasim Ebsim, Ella Lewis
-->

## How it works

This chip implements a **single-stage, 102 dB telescopic cascode operational amplifier** (`amp_stg_1`) paired with a **resistorless, all-MOS self-biased cascode generator** (`amp_bias`) in GlobalFoundries 180 nm 3.3 V CMOS (`gf180mcuD`, `M1–M4` only). It runs on 74.84 µA total (0.247 mW) and requires only a single external 30 µA reference (or one external resistor).

![Top-Level Color-Coded Schematic](images/sch_amp_single_stage.png)

### Why Single-Stage Instead of Two-Stage?

On TinyTapeout, an analog output drives the on-chip analog mux, ESD pad, board traces, and a 10× scope probe—typically **8–15 pF** of load capacitance (CL), and up to **20–35 pF** in worst-case bench setups.

- **Two-Stage Miller Trap:** Heavy CL pulls the output non-dominant pole inward, eroding phase margin unless you burn extra output current or enlarge an internal Miller capacitor (Cc).
- **Single-Stage Advantage:** Achieving 102.07 dB gain in a **single** telescopic cascode stage makes CL the dominant pole with zero internal Cc. Heavier loads *improve* stability—raising phase margin from **70.37° (2 pF) to 87.35° (15 pF)** (35.64 dB gain margin, 0.23% overshoot at 2 pF).

![Single-Stage Telescopic vs. Two-Stage Miller Stability Across Load Capacitance](images/single_vs_two_stage_cl.png)

### Bias & Physical Layout Highlights

![Telescopic Cascode Core Schematic (amp_stg_1)](images/sch_amp_stg_1.png)

- **Resistorless Self-Bias (`amp_bias`):** One external bias into `ua[3]` drives a 4:1 mirror (`XM1`/`XM3` with a redundant multi-via `XM1` contact array), a PMOS cascode bias (`vbias_1`), and a deep-triode 1 µm / 9 µm headroom shifter (`XM7`) for `vbias_2`—no on-chip resistors needed.
- **Common-Centroid Core (`amp_stg_1`):** All four matched pairs (input pair, NMOS/PMOS cascodes, PMOS load) sit on solid interdigitized rows with rail-tied dummies, maximized straight `M1` guard walls, and 100% mirror-symmetric `M3` routing (+0.08 mV 100-run MC mean offset, σ = 1.17 mV, +7.1 µV TT systematic).
- **Zero-`Metal5` Power Grid & 17.5 pF Decoupling:** A slotted 21.5 × 21.5 µm `M4`/`M3` power mesh (4.91 pF) feeds 3× 3.3 V NMOS decaps (12.07 pF) and an `M1–M4` MOM decap (0.52 pF) via aligned `via1–via3` arrays.

![Interdigitized Op-Amp Core Layout](images/layout_core.png)

### Post-Layout Specifications (3.3 V, 27 °C, Iref = 30 µA, CL = 2 pF)

| Parameter | Post-Layout PEX | Notes |
| :--- | :---: | :--- |
| **Open-Loop DC Gain (A0)** | **102.07 dB** | Unloaded full-chip RC-PEX (126,800 V/V; 102.07 dB core) |
| **Unity-Gain Bandwidth (GBW)** | **16.99 MHz** | 2.37 MHz at CL = 15 pF (17.10 MHz core RC-PEX) |
| **Phase Margin (PM)** | **70.37°** | 87.35° at CL = 15 pF (70.42° core; unconditionally stable) |
| **Gain Margin (GM)** | **35.64 dB** | Full-chip RC-PEX (35.55 dB core RC-PEX) |
| **CMRR / PSRR+ @ DC** | **107.1 / 104.1 dB** | Full-chip RC-PEX with 17.5 pF on-chip decap |
| **Input Offset (Vos, 100-Run MC)** | **+0.08 mV (σ = 1.17 mV)** | ±3σ = [-3.44, +3.60] mV; +7.1 µV systematic (TT) |
| **Input Common-Mode Range** | **0.26 – 2.35 V** | Unity-gain error ≤ 10 mV (Vcm = 1.2 V nominal) |
| **Output Swing (100 MΩ load)** | **0.47 – 3.06 V** | 2.59 Vpp (error ≤ 10 mV, inverting Av = -1) |
| **Input Noise (1 kHz / 1 MHz)** | **110.5 / 14.1 nV/√Hz** | 325.5 µVrms integrated (1 Hz – 100 MHz) |
| **Step Response (50 mV Unity)** | **30.8 ns (1% settle)** | 13.7 ns rise, 0.23% overshoot (12.0 / 10.8 V/µs slew) |
| **Quiescent Current / Power** | **74.84 µA / 0.247 mW** | 44.84 µA core `VDPWR` + 30 µA `vbias_in` |
| **Sign-Off (DRC / LVS / Ant.)** | **0 / Clean / 0** | Magic & KLayout DRC (0 non-density/ant.), LVS, no `Metal5` |

![Ideal vs PEX Testbench Simulation Dashboard](images/testbench_dashboard.png)

*Note on the ~50–150 MHz phase dip (Panel 2):* The non-monotonic dip/recovery near 70–120 MHz comes from an internal cascode pole-zero doublet, well past the **16.99 MHz** unity-gain crossover where open-loop gain is already **-15 dB to -28 dB** (below unity gain, giving **35.64 dB** gain margin and 0.23% step overshoot). Under TinyTapeout's expected 8–15 pF load (`GBW ≈ 2.4 MHz`), that region sits below -30 dB and has zero impact on closed-loop stability.

### Full-Chip Floorplan & Metal Stack

![Full-Chip 1×2 Layout Overview](images/layout_overview.png)

![GF180MCU Layer-by-Layer Decomposition](images/layer_stack_decomposition.png)

### Pinout & Electrical Limits

| Pin | Direction | Signal | Nominal Operating Point & Notes |
| :--- | :---: | :---: | :--- |
| `ua[0]` | Analog Input | `vin_p` | Non-inverting input (0.26 – 2.35 V ICMR; bias Vcm ≈ 1.2 V) |
| `ua[1]` | Analog Input | `vin_n` | Inverting input (short to `ua[2]` for unity-gain buffer) |
| `ua[2]` | Analog Output | `vout` | High-Z cascode output (Rout ≈ 570 MΩ, Iout,max ≈ ±15 µA) |
| `ua[3]` | Analog Input | `vbias_in` | Bias current input (V ≈ 0.78 V; source 23–30 µA into pin) |
| `VDPWR` | Power | `VDD` | 3.3 V analog supply (3.0 – 3.6 V operating range) |
| `VGND` | Ground | `VSS` | 0 V ground reference |

*Unused analog pins (`ua[4:5]`, plus `ua[6:7]` outside the 6-pin mux) are unconnected; unused digital outputs (`uo_out`, `uio_out`, `uio_oe`) are tied to `VGND`.*

## How to test

> **CAUTION — High Output Impedance on `ua[2]` (Rout ≈ 570 MΩ, Iout,max ≈ ±15 µA):** Do not connect a **1× (1 MΩ)** scope probe or low-value feedback resistors directly to `ua[2]`—a 100 kΩ load drops open-loop gain from 102 dB to 26 dB. Always probe with a **10× (10 MΩ)** or active FET probe, or buffer `ua[2]` externally with a precision FET-input op-amp (`OPA140` / `TL071`).

1. **Power & External Bias Setup:** Apply 3.3 V to `VDPWR` and 0 V to `VGND` (select the project on the TinyTapeout board so the analog mux connects `ua[0..3]`). Connect a bias resistor from `VDPWR` to `ua[3]` (`vbias_in`):
   - **84.5 kΩ (1%)** for nominal Iref ≈ 30 µA (peak 17 MHz GBW / 12 V/µs slew at 3.3 V).
   - **100 kΩ (1%)** *(recommended for widest PVT margin)* for self-compensating Iref ≈ 25 µA (> 99.5 dB gain across TT, SS 3.0 V / 125 °C, and FF 3.6 V / -40 °C), or add a 20 kΩ series trim pot to tune Iref from 21 to 25 µA.
   - Verify V(`ua[3]`) ≈ 0.75 – 0.85 V and total `VDPWR` current ≈ 65 – 75 µA.

2. **Unity-Gain DC Transfer & Offset Check:** Short `ua[2]` (`vout`) to `ua[1]` (`vin_n`), drive `ua[0]` (`vin_p`) at 1.200 V, and measure V(`ua[2]`) − V(`ua[0]`) with a ≥ 10 MΩ DMM to read input offset Vos (expected |Vos| < 3.6 mV, 3σ). Sweep `ua[0]` from 0.4 V to 2.3 V to verify 1:1 linear tracking across ICMR.

3. **Small-Signal Step Response & Stability:** Keeping `ua[2]` tied to `ua[1]`, drive `ua[0]` with a 50 mVpp, 100 kHz square wave centered at 1.20 V (1.20 V → 1.25 V) and probe `ua[2]` with a **10× (10 MΩ, ~10–15 pF)** scope probe. Expect clean, critically damped edges (~150 ns rise time at 15 pF total load, ~2.4 MHz closed-loop -3 dB bandwidth) with **zero overshoot or ringing**.

4. **Closed-Loop Gain Test (Optional):** Buffer `ua[2]` externally with a unity-gain FET-input op-amp (`OPA140`) before driving a resistive feedback divider (e.g., 10 kΩ / 100 kΩ for Av = -10), or use 1 MΩ / 10 MΩ feedback resistors directly around Vcm = 1.2 V.

## External hardware

- **Power Supply:** Low-noise 3.3 V bench supply (or TinyTapeout demo board 3.3 V rail).
- **Bias Network:** One 100 kΩ or 84.5 kΩ (1%) metal-film resistor (optionally + 20 kΩ trim pot, or a 30 µA current source) from `VDPWR` to `ua[3]`.
- **Signal & Measurement:** Function generator with DC offset (or Analog Discovery), ≥ 10 MΩ DMM, and ≥ 100 MHz oscilloscope with a **10× (10 MΩ)** or active FET probe.
- **Optional Buffer:** Precision FET-input op-amp (`OPA140` or `TL071`) for driving < 1 MΩ resistive loads or resistive feedback networks.
