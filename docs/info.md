<!---
Tiny Tapeout Project Datasheet
Project: Telescopic Cascode Operational Amplifier
Target: GlobalFoundries 180nm CMOS (GF180MCU 3.3V)
Course: ECE298A | Authors: Qasim Ebsim, Ella Lewis
-->

## How it works

This chip implements a **single-stage, `102 dB` telescopic cascode operational amplifier** (`amp_stg_1`) paired with a **resistorless, all-MOS self-biased cascode generator** (`amp_bias`) in GlobalFoundries 180 nm 3.3 V CMOS (`gf180mcuD`, `M1–M4` only). It runs on `74.84 µA` total (`0.247 mW`) and requires only a single external `30 µA` reference (or one external resistor).

![Top-Level Color-Coded Schematic](images/sch_amp_single_stage.png)

### Why Single-Stage Instead of Two-Stage?

On TinyTapeout, an analog output drives an off-chip analog mux, ESD bondpad, breadboard traces, and a `10×` scope probe—easily adding **`10–15 pF`** of worst-case load capacitance (`CL`).

- **Two-Stage Miller Trap:** Heavy `CL` pulls the output non-dominant pole inward, eroding phase margin unless you burn extra output-stage current or enlarge an internal Miller capacitor (`Cc`).
- **Single-Stage Advantage:** Achieving `102.07 dB` gain in a **single** telescopic cascode stage makes `CL` itself the dominant pole with zero internal `Cc`. Heavier worst-case loads *improve* stability—raising phase margin from **`70.37°` (`2 pF`) to `87.35°` (`15 pF`)** (`35.64 dB` gain margin, `0.23%` step overshoot at `2 pF`).

![Single-Stage Telescopic vs. Two-Stage Miller Stability Across Load Capacitance](images/single_vs_two_stage_cl.png)

### Bias & Physical Layout Highlights

![Telescopic Cascode Core Schematic (amp_stg_1)](images/sch_amp_stg_1.png)

- **Resistorless Self-Bias (`amp_bias`):** A single external bias into `ua[3]` drives a `4:1` mirror (`XM1`/`XM3` with a redundant multi-via `XM1` contact array), a PMOS cascode reference (`vbias_1`), and a deep-triode `1 µm / 9 µm` headroom shifter (`XM7`) for `vbias_2`—no on-chip resistors needed.
- **Common-Centroid Core (`amp_stg_1`):** All four matched pairs (input pair, NMOS/PMOS cascodes, PMOS load) sit on solid interdigitized rows with rail-tied dummies, straight maximized `M1` guard walls, and `100%` mirror-symmetric `M3` routing (`+0.08 mV` 100-run MC mean offset, `σ = 1.17 mV`, `+7.1 µV` TT systematic).
- **Zero-`Metal5` Power Grid & `17.5 pF` Decoupling:** A slotted `21.5 × 21.5 µm` `M4`/`M3` power mesh (`4.91 pF`) feeds `3×` 3.3 V NMOS decaps (`12.07 pF`) and an `M1–M4` MOM decap (`0.52 pF`) via aligned `via1–via3` arrays.

![Interdigitized Op-Amp Core Layout](images/layout_core.png)

---

### Post-Layout Specifications (`3.3 V`, `27 °C`, `Iref = 30 µA`, `CL = 2 pF`)

| Parameter | Post-Layout PEX | Notes |
| :--- | :---: | :--- |
| **Open-Loop DC Gain (A<sub>0</sub>)** | **`102.07 dB`** | Full-chip RC-PEX unloaded (`126,800 V/V`; `102.07 dB` core RC-PEX) |
| **Unity-Gain Bandwidth (GBW)** | **`16.99 MHz`** | `2.37 MHz` at `CL = 15 pF` (`17.10 MHz` core RC-PEX) |
| **Phase Margin (PM)** | **`70.37°`** | `87.35°` at `CL = 15 pF` (`70.42°` core RC-PEX, unconditionally stable) |
| **Gain Margin (GM)** | **`35.64 dB`** | Full-chip RC-PEX (`35.55 dB` core RC-PEX) |
| **CMRR / PSRR+ @ DC** | **`107.1 dB` / `104.1 dB`** | Full-chip RC-PEX with `17.5 pF` on-chip decap |
| **Input Offset (V<sub>os</sub>, 100-Run MC)** | **`+0.08 mV` (`σ = 1.17 mV`)** | `±3σ = [-3.44, +3.60] mV`; `+7.1 µV` systematic (TT) |
| **Input Common-Mode Range (ICMR)** | **`0.26 – 2.35 V`** | Unity-gain `|err| ≤ 10 mV` (`Vcm = 1.2 V` recommended) |
| **Output Swing (Unloaded, `100 MΩ`)** | **`0.47 – 3.06 V`** | `2.59 Vpp` (`|err| ≤ 10 mV`, inverting `Av = -1`) |
| **Input-Referred Noise (`1 kHz` / `1 MHz`)** | **`110.5 / 14.1 nV/√Hz`** | `325.5 µVrms` integrated (`1 Hz – 100 MHz`) |
| **Step Response (`50 mV` Unity)** | **`30.8 ns` (`1%` settle)** | `13.7 ns` rise, `0.23%` overshoot (`12.0 / 10.8 V/µs` slew) |
| **Quiescent Current / Power** | **`74.84 µA` / `0.247 mW`** | `44.84 µA` core `VDPWR` + `30 µA` `vbias_in` |
| **Sign-Off (DRC / LVS / Antenna)** | **`0` / Clean / `0`** | Magic DRC, KLayout Sign-Off (`0` non-density/antenna), Netgen LVS, zero `Metal5` |

![Ideal vs PEX Testbench Simulation Dashboard](images/testbench_dashboard.png)

### Full-Chip Floorplan & Metal Stack

![Full-Chip 1x2 Layout Overview](images/layout_overview.png)

![GF180MCU Layer-by-Layer Decomposition](images/layer_stack_decomposition.png)

![3D Isometric Core Metal Stack Cutaway (amp_stg_1)](images/layout_core_3d.png)

---

### Pinout & Electrical Limits

| Pin | Direction | Signal | Nominal Operating Point & Notes |
| :--- | :---: | :---: | :--- |
| `ua[0]` | Analog Input | `vin_p` | Non-inverting input (`0.26 – 2.35 V` ICMR; bias at `Vcm ≈ 1.2 V`) |
| `ua[1]` | Analog Input | `vin_n` | Inverting input (short to `ua[2]` for unity-gain buffer test) |
| `ua[2]` | Analog Output | `vout` | High-impedance unbuffered cascode output (`Rout ≈ 570 MΩ`, `Iout,max ≈ ±15 µA`) |
| `ua[3]` | Analog Input | `vbias_in` | Reference current input (`V(ua[3]) ≈ 0.78 V`; source `23–30 µA` into pin) |
| `VDPWR` | Power | `VDD` | `3.3 V` analog supply (`3.0 – 3.6 V` range) |
| `VGND` | Ground | `VSS` | `0 V` ground reference |

*Unused analog pins (`ua[4:5]`, plus `ua[6:7]` outside the TinyTapeout `6`-pin analog mux) are unconnected; unused digital outputs (`uo_out`, `uio_out`, `uio_oe`) are tied internally to `VGND`.*

---

## How to test

> [!CAUTION]
> **High Output Impedance on `ua[2]` (`Rout ≈ 570 MΩ`, `Iout,max ≈ ±15 µA`):** **Do not connect a `1×` (`1 MΩ`) scope probe or low-value feedback resistors directly to `ua[2]`**—a `100 kΩ` load drops open-loop gain from `102 dB` to `26 dB`. Always probe with a **`10×` (`10 MΩ`)** or active FET probe, or buffer `ua[2]` externally with a precision FET-input op-amp (e.g., `OPA140` / `TL071`).

1. **Power & External Bias Setup:**
   - Apply `3.3 V` to `VDPWR` and `0 V` to `VGND` (select the project on the TinyTapeout demo board so the analog mux connects `ua[0..3]`).
   - Connect an external bias resistor from `VDPWR` (`3.3 V`) to `ua[3]` (`vbias_in`):
     - **`84.5 kΩ` (`1%`)** for nominal `Iref ≈ 30 µA` (maximum `17 MHz` GBW / `12 V/µs` slew rate at `3.3 V`).
     - **`100 kΩ` (`1%`)** *(recommended for widest PVT margin)* for self-compensating `Iref ≈ 25 µA` nominal (`> 99.5 dB` gain across `TT`, `SS 3.0 V / 125 °C`, and `FF 3.6 V / -40 °C`).
     - Alternatively, place `100 kΩ` in series with a `20 kΩ` trim pot to tune `Iref` between `21 µA` and `25 µA` on the bench.
   - Verify `V(ua[3]) ≈ 0.75 – 0.85 V` and total `VDPWR` current `≈ 65 – 75 µA`.

2. **Unity-Gain Buffer DC Transfer & Offset Check:**
   - Connect `ua[2]` (`vout`) directly to `ua[1]` (`vin_n`).
   - Apply a DC voltage to `ua[0]` (`vin_p`) at `1.200 V` and measure `V(ua[2]) - V(ua[0])` with a high-impedance (`≥ 10 MΩ`) DMM to read the input offset voltage `Vos` (expected `|Vos| < 3.6 mV`, `3σ`).
   - Sweep `ua[0]` from `0.4 V` to `2.3 V` to verify `1:1` linear tracking across the input common-mode range.

3. **Small-Signal Step Response & Stability Check:**
   - Keeping the unity-gain buffer connection (`ua[2]` → `ua[1]`), drive `ua[0]` with a `50 mVpp` square wave centered at `1.20 V` (`1.20 V → 1.25 V`, `100 kHz`).
   - Observe `ua[2]` with a `10×` (`10 MΩ`, `~10–15 pF`) oscilloscope probe. Expected response: clean, critically-damped rising/falling edges (`~150 ns` rise time at `15 pF` total load, `~2.4 MHz` closed-loop `-3 dB` bandwidth) with **zero overshoot or ringing**.

4. **Closed-Loop Inverting / Non-Inverting Gain Test (Optional):**
   - Buffer `ua[2]` externally using a unity-gain FET-input op-amp (`OPA140`) before feeding back into a resistive divider (e.g., `10 kΩ / 100 kΩ` for `Av = -10`), or use `1 MΩ / 10 MΩ` resistors directly around `Vcm = 1.2 V`.

---

## External hardware

- **Power Supply:** Low-noise `3.3 V` bench supply (or TinyTapeout demo board `3.3 V` rail).
- **Bias Network:** One `100 kΩ` or `84.5 kΩ` (`1%`) metal-film resistor (or `100 kΩ` + `20 kΩ` multi-turn trim pot, or precision `30 µA` current source) connected between `VDPWR` and `ua[3]`.
- **Signal Source & Measurement:** Function generator with DC offset capability (or Digilent Analog Discovery), `≥ 10 MΩ` digital multimeter, and `≥ 100 MHz` oscilloscope with a **`10×` (`10 MΩ`)** or active FET probe.
- **Optional Buffer:** Precision FET-input op-amp (e.g., `OPA140` or `TL071`) on a breadboard for driving `< 1 MΩ` resistive loads or measuring closed-loop resistive gain.
