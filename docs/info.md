<!---
Tiny Tapeout Project Datasheet
Project: Telescopic Cascode Operational Amplifier
Target: GlobalFoundries 180nm CMOS (GF180MCU 3.3V)
Course: ECE298A | Authors: Qasim Ebsim, Ella Lewis
-->

## How it works

A **single-stage, `102 dB` telescopic cascode operational amplifier** (`amp_stg_1`) with an **all-MOS self-biased cascode generator** (`amp_bias`) in GF180MCU 3.3 V CMOS (`gf180mcuD`, `M1–M4` only, zero `Metal5`).

### What Makes This Design Interesting
- **Load-Compensated Stability for TinyTapeout Pads:** Rather than fighting TinyTapeout's off-chip analog mux, ESD pad, and scope probe capacitance (`10–15 pF`), the single-stage telescopic cascode uses `CL` as its dominant pole. Adding probe capacitance *improves* phase margin from **`70.3°` (`2 pF`) to `87.4°` (`15 pF`)** with zero ringing.
- **Resistorless Cascode Headroom Biasing (`amp_bias`):** A single `30 µA` reference into `ua[3]` drives a `4:1` mirror and a deep-triode long-channel FET (`1 µm / 9 µm`) under a diode-connected NMOS to track cascode saturation headroom across PVT without on-chip resistors.
- **Common-Centroid Matching (`σ_Vos = 1.07 mV`):** The `10`-finger input pair is interleaved **`D - P - N N - P P - N N - P - D`** with `VSS`-tied edge dummies and mirror-symmetric core routing (`axis x = 62.93 µm`), yielding `< 43 µV` systematic offset across PVT and `+0.18 mV` mean (`σ = 1.07 mV`) over 100 Monte Carlo runs.
- **Zero-`Metal5` Unified Slotted Power Grid + `17.5 pF` Decoupling:** Constant `21.5 × 21.5 µm` (`26.0 µm` square pitch) `M4` (`VDPWR`) over `M3` (`VGND`) tile mesh with `8.0 µm` centered ties and alternating `8.0 µm` centered spine feeders (`4.91 pF`), backed by `3×` thick-oxide 3.3 V NMOS decaps (`12.07 pF`) and an `M1–M4` MOM decap (`0.52 pF`).

![Top-Level Block Schematic](images/sch_amp_single_stage.png)

---

### Key Specifications (Full-Chip RC-PEX, `3.3 V`, `27 °C`, `CL = 2 pF`)

| Parameter | RC-PEX Result | Notes |
| :--- | :---: | :--- |
| **Open-Loop DC Gain ($A_0$)** | **`102.07 dB`** | Ideal: `102.43 dB` (`126,900 V/V`) |
| **Unity-Gain Bandwidth ($\text{GBW}$)** | **`16.86 MHz`** | `2.36 MHz` at `CL = 15 pF` |
| **Phase Margin ($\text{PM}$)** | **`70.31°`** | `87.3°` at `15 pF` (unconditionally stable) |
| **CMRR / PSRR+ @ DC** | **`107.1 dB` / `104.0 dB`** | Post-layout full-chip PEX |
| **Input Offset ($V_{os}$, 100-Run MC)** | **`+0.18 mV` (`σ = 1.07 mV`)** | Systematic `< 43 µV` over PVT |
| **Step Response (`50 mV` Unity)** | **`28.65 ns` (`1%` settle)** | `0.08%` overshoot (`11.9 / 10.8 V/µs` slew) |
| **Quiescent Current / Power** | **`74.84 µA` / `0.247 mW`** | `44.84 µA` core `VDPWR` + `30 µA` `vbias_in` |
| **Sign-Off (DRC / LVS / Antenna)** | **`0` / Clean / `0`** | Magic DRC, KLayout Sign-Off, Netgen LVS |

---

### Pinout

| Pin | Direction | Signal | Function |
| :--- | :---: | :---: | :--- |
| `ua[0]` | Input | `vin_p` | Non-inverting input (`Vcm ≈ 1.2 V`) |
| `ua[1]` | Input | `vin_n` | Inverting input |
| `ua[2]` | Output | `vout` | High-impedance analog output (`Rout ≈ 570 MΩ`) |
| `ua[3]` | Input | `vbias_in` | `30 µA` reference current input (sourced into pin) |
| `VDPWR` / `VGND` | Power | `VDD` / `VSS` | `3.3 V` analog supply / `0 V` ground |

*Unused digital pins (`ui_in`, `uo_out`, `uio`) are tied internally to `VGND`.*

---

## How to test

1. **Power & Bias:** Apply `3.3 V` to `VDPWR` (`0 V` to `VGND`) and source `30 µA` into `ua[3]` (or tie an `84.5 kΩ` 1% resistor from `VDPWR` to `ua[3]`; use `110 kΩ` / `~23 µA` for extra cascode headroom at `3.0 V` / hot corners).
2. **Unity-Gain Buffer Check:** Short `ua[2]` (`vout`) to `ua[1]` (`vin_n`). Sweep `ua[0]` (`vin_p`) over `1.0 V – 1.5 V` to verify `1:1` tracking within `±5 mV`, or apply a `50 mV` step around `1.2 V` with a `10×` (`10 MΩ`) scope probe to observe clean, ringing-free settling.
3. **Closed-Loop Gain Tests:** Because the unbuffered cascode has `Iout,max = ±15 µA` and high output impedance, buffer `ua[2]` externally with a FET-input op-amp (e.g., OPA140) before driving `< 1 MΩ` resistive feedback networks, or use `1 MΩ / 10 MΩ` feedback resistors centered at `1.2 V`.

## External hardware

- Low-noise `3.3 V` bench supply and `30 µA` current source (or `84.5 kΩ` 1% bias resistor).
- Signal generator with `1.2 V` DC offset and `> 100 MHz` oscilloscope (`10×` `10 MΩ` or active probe).
- TinyTapeout analog carrier board (`ua[0..3]`); optional bench FET-input buffer for resistive loads.
