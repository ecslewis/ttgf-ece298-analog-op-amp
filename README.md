![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# Telescopic Cascode Operational Amplifier (GF180MCU / TinyTapeout)

**Authors:** Qasim Ebsim & Ella Lewis · **Course:** ECE298A  
**Process:** GlobalFoundries 180 nm 3.3 V CMOS (`gf180mcuD`, `M1–M4` only) · **Tile:** TinyTapeout `1 × 2` Analog (`346.64 µm × 325.36 µm`)

A low-power (`0.247 mW`), `102 dB` **single-stage telescopic cascode op-amp** (`amp_stg_1`) with an **all-MOS self-biased cascode network** (`amp_bias`), common-centroid interleaved input pair, and `17.5 pF` of on-chip power decoupling—verified across full-chip RC-PEX, PVT corners, and 100-run Monte Carlo mismatch.

- [TinyTapeout Datasheet & Bench Test Guide](docs/info.md) · [TinyTapeout Analog Spec](https://tinytapeout.com/specs/analog/)

---

## 1. Design Highlights

- **Naturally Stable on TinyTapeout Pads:** Uses off-chip analog mux + pad + probe capacitance (`2–15 pF`) as its dominant pole—phase margin *improves* from **`70.3°` (`2 pF`) to `87.4°` (`15 pF`)** with `0.08%` step overshoot and zero internal compensation cap.
- **`102 dB` Gain in One Stage (`74.8 µA` Total):** Long-channel (`L = 2.0 µm`) NMOS/PMOS cascodes achieve `102.07 dB` unloaded gain in `0.247 mW` (`44.8 µA` core + `30 µA` reference).
- **Resistorless Self-Biasing (`amp_bias`):** A single external `30 µA` current into `ua[3]` generates `vbias_1` and `vbias_2` via a deep-triode `1 µm / 9 µm` headroom shifter that tracks cascode saturation across PVT.
- **Common-Centroid Core & Zero-`Metal5` Unified Power Grid:** `10`-finger `D - P - N N - P P - N N - P - D` input array (`σ_Vos = 1.07 mV`, systematic `< 43 µV`) paired with a uniform `21.5 × 21.5 µm` (`26.0 µm` pitch, `8.0 µm` ties) `M4`/`M3` power mesh (`4.91 pF`) + `3×` 3.3 V NMOS decaps (`12.07 pF`) + `M1–M4` MOM decap (`0.52 pF`).

---

## 2. Post-Layout Performance (`3.3 V`, `27 °C`, `CL = 2 pF`)

| Metric | Ideal Schematic | Full-Chip RC-PEX | Notes |
| :--- | :---: | :---: | :--- |
| **DC Open-Loop Gain ($A_0$)** | `102.43 dB` | **`102.07 dB`** | Unloaded (`RL = open`) |
| **Unity-Gain Bandwidth ($\text{GBW}$)** | `17.30 MHz` | **`16.86 MHz`** | `2.36 MHz` at `CL = 15 pF` |
| **Phase Margin ($\text{PM}$)** | `72.35°` | **`70.31°`** | `87.3°` at `15 pF` (critically damped) |
| **CMRR / PSRR+ @ DC** | `107.5 / 104.2 dB` | **`107.1 / 104.0 dB`** | Common-centroid input + `17.5 pF` decap |
| **Input Offset ($V_{os}$, 100-Run MC)** | — | **`+0.18 mV` (`σ = 1.07 mV`)** | `±3σ = ±3.21 mV`; systematic `< 43 µV` over PVT |
| **Small-Signal `1%` Settle (`50 mV`)** | — | **`28.65 ns` (`0.08%` OS)** | `1.20 V → 1.25 V` unity-gain step |
| **Large-Signal Slew Rate (R / F)** | — | **`11.87 / 10.77 V/µs`** | `0.90 V → 1.25 V` step (`CL = 2 pF`) |
| **Quiescent Current / Power** | `74.81 µA` | **`74.84 µA` (`0.247 mW`)** | `44.84 µA` core `VDPWR` + `30 µA` `Iref` |

---

## 3. Architecture & Device Sizing (`xschem`)

![Top-Level Schematic](docs/images/sch_amp_single_stage.png)

<details>
<summary><b>View Core (<code>amp_stg_1</code>) &amp; Bias (<code>amp_bias</code>) Schematics and Transistor Table</b></summary>

![Amplifier Core Schematic](docs/images/sch_amp_stg_1.png)
![Bias Network Schematic](docs/images/sch_amp_bias.png)

| Block | Instance | Device | `W / L` (`nf`, `m`) | Role |
| :--- | :--- | :--- | :---: | :--- |
| `amp_stg_1` | `XM1`, `XM7` | `nfet_03v3` | `16u / 1.4u` (`nf=2, m=2` → `32u`) | Common-centroid differential input pair |
| `amp_stg_1` | `XMD` | `nfet_03v3` | `8u / 1.4u` (`nf=1, m=2`) | Outer `VSS`-tied dummy isolation fingers |
| `amp_stg_1` | `XM3` | `nfet_03v3` | `32u / 1.4u` (`nf=4`) | `30 µA` tail current sink |
| `amp_stg_1` | `XM4`, `XM5` | `nfet_03v3` | `16u / 2.0u` (`nf=4`) | NMOS cascode stack |
| `amp_stg_1` | `XM2`, `XM8`, `XM9`, `XM10` | `pfet_03v3` | `28u / 2.0u` (`nf=4`) | PMOS cascodes & active load mirror |
| `amp_bias` | `XM1` / `XM3` | `nfet_03v3` | `32u / 1.4u` / `8u / 1.4u` | `30 µA` input mirror & `7.5 µA` (`4:1`) leg |
| `amp_bias` | `XM4`, `XM5` | `pfet_03v3` | `1u / 1.4u` (`nf=1`) | PMOS mirror & `vbias_1` reference |
| `amp_bias` | `XM8` / `XM7` | `nfet_03v3` | `8u / 1.4u` / `1u / 9.0u` | `vbias_2` diode + deep-triode headroom shifter |

</details>

**Pinout (`info.yaml`):** `ua[0]` = `vin_p` (`IN+`), `ua[1]` = `vin_n` (`IN-`), `ua[2]` = `vout`, `ua[3]` = `vbias_in` (`30 µA` in), `VDPWR` = `3.3 V`, `VGND` = `0 V`.

---

## 4. Physical Layout & Sign-Off (`Magic` & `KLayout`)

![Full Chip 1x2 Layout Overview](docs/images/layout_overview.png)
![Op-Amp Core Layout Zoom](docs/images/layout_core.png)

| Sign-Off Check | Result |
| :--- | :--- |
| **Magic Full DRC (`drc(full)`)** | **`0` errors** across all subcells and top-level macro |
| **KLayout Sign-Off DRC + Antenna (`gf180mcu.drc`)** | **`0` non-density / antenna violations** (`Metal5` completely empty) |
| **Netgen LVS** | **`Circuits match uniquely`** (hierarchy + full-chip `29/29` pins, `0` rail shorts) |

---

## 5. Verification Dashboards (`ngspice`)

![Testbench Simulation Dashboard](docs/images/testbench_dashboard.png)
![PVT and 100-Run Monte Carlo Dashboard](docs/images/transient_mfg_dashboard.png)

| PVT Corner | Rise / Fall (`50 mV`) | `1%` Settle | Slew Rate (R / F) |
| :--- | :---: | :---: | :---: |
| **`TT` (`3.3 V, 27 °C`)** | `14.16 / 14.09 ns` | `28.65 ns` | `11.87 / 10.77 V/µs` |
| **`SS` (`3.0 V, 125 °C`)** | `17.69 / 17.52 ns` | `35.85 ns` | `10.26 / 9.32 V/µs` |
| **`FF` (`3.6 V, -40 °C`)** | `11.80 / 11.80 ns` | `23.75 ns` | `12.63 / 11.41 V/µs` |
| **`FS` / `SF` (`3.3 V, 27 °C`)** | `13.8 / 14.5 ns` | `27.5 / 29.7 ns` | `12.0 / 11.7 V/µs` |

---

## 6. Quick Start (`iic-osic-tools` + `gf180mcuD`)

- **Schematics:** `xschem --rcfile $PDK_ROOT/gf180mcuD/libs.tech/xschem/xschemrc xschem/amp_single_stage.sch`
- **Layout:** `magic -rcfile $PDK_ROOT/gf180mcuD/libs.tech/magic/gf180mcuD.magicrc mag/tt_um_ece298_analog_op_amp.mag`
