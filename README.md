![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# Telescopic Cascode Operational Amplifier (GF180MCU / TinyTapeout)

**Authors:** Qasim Ebsim & Ella Lewis · **Course:** ECE298A  
**Process:** GlobalFoundries 180 nm 3.3 V CMOS (`gf180mcuD`, `M1–M4` only) · **Tile:** TinyTapeout `1 × 2` Analog (`346.64 µm × 325.36 µm`)

A low-power (`0.247 mW`), `102 dB` **single-stage telescopic cascode op-amp** (`amp_stg_1`) with an **all-MOS self-biased cascode network** (`amp_bias`), full **common-centroid interdigitization across all four matched transistor pairs**, `100%` mirror-symmetric `M3` core routing, and `17.5 pF` of on-chip power decoupling—verified across full-chip RC-PEX, PVT corners, and 100-run Monte Carlo mismatch.

- [TinyTapeout Datasheet & Bench Test Guide](docs/info.md) · [TinyTapeout Analog Spec](https://tinytapeout.com/specs/analog/)

---

## 1. Design Highlights

- **Naturally Stable on TinyTapeout Pads:** Uses off-chip analog mux + ESD pad + probe capacitance (`2–15 pF`) as its dominant pole—phase margin *improves* from **`70.4°` (`2 pF`) to `87.4°` (`15 pF`)** with `0.23%` step overshoot and zero internal compensation capacitor.
- **`102 dB` Gain in One Stage (`74.8 µA` Total):** Long-channel (`L = 2.0 µm`) NMOS/PMOS cascodes achieve `102.07 dB` unloaded gain in `0.247 mW` (`44.8 µA` core + `30 µA` reference).
- **Resistorless Self-Biasing (`amp_bias`):** A single external `30 µA` reference into `ua[3]` (or a single `100 kΩ` / `84.5 kΩ` external resistor to `VDPWR`) generates `vbias_1` and `vbias_2` via a deep-triode `1 µm / 9 µm` headroom shifter.
- **Full Common-Centroid Core & Mirror-Symmetric Routing:** All four matched pairs in `amp_stg_1` (input pair, NMOS cascodes, PMOS cascodes, PMOS active load) are laid out on solid common-centroid interdigitized FET arrays with rail-tied edge/center dummies and `100%` mirror-symmetric `M3` routing about `x = 62.93 µm` (`+0.08 mV` MC mean offset, `σ = 1.17 mV`, `+7.1 µV` systematic offset at TT).
- **Zero-`Metal5` Unified Power Grid & `17.5 pF` Decoupling:** Uniform `21.5 × 21.5 µm` (`26.0 µm` pitch, `8.0 µm` ties) `M4`/`M3` power mesh (`4.91 pF`) + `3×` 3.3 V NMOS decaps (`12.07 pF`) + `M1–M4` MOM decap (`0.52 pF`).

---

## 2. Post-Layout Performance (`3.3 V`, `27 °C`, `Iref = 30 µA`, `CL = 2 pF`)

| Metric | Ideal Schematic | Full-Chip RC-PEX | Notes |
| :--- | :---: | :---: | :--- |
| **DC Open-Loop Gain ($A_0$)** | `102.09 dB` | **`102.07 dB`** | Unloaded (`RL = open`, `126,800 V/V`) |
| **Unity-Gain Bandwidth ($\text{GBW}$)** | `17.33 MHz` | **`16.99 MHz`** | `2.37 MHz` at `CL = 15 pF` (`17.09 MHz` core PEX) |
| **Phase Margin ($\text{PM}$)** | `71.98°` | **`70.37°`** | `87.35°` at `15 pF` (critically damped) |
| **Gain Margin ($\text{GM}$)** | `35.64 dB` | **`35.64 dB`** | Unconditionally stable across load sweep |
| **CMRR / PSRR+ @ DC** | `107.1 / 104.1 dB` | **`107.1 / 104.1 dB`** | Full interdigitization + `17.5 pF` decap |
| **Input Offset ($V_{os}$, 100-Run MC)** | — | **`+0.08 mV` (`σ = 1.17 mV`)** | `±3σ = [-3.44, +3.60] mV`; systematic `+7.1 µV` (TT) |
| **Input Common-Mode Range (ICMR)** | — | **`0.26 – 2.35 V`** | Unity-gain `|err| ≤ 10 mV` (`0.22 – 2.44 V` at `25 mV`) |
| **Output Swing (Unloaded, `100 MΩ`)** | — | **`0.47 – 3.06 V`** | `2.59 Vpp` (`|err| ≤ 10 mV`, `Av = -1`) |
| **Input-Referred Noise (`1 kHz` / `1 MHz`)** | — | **`110.5 / 14.1 nV/√Hz`** | `325.5 µVrms` integrated (`1 Hz – 100 MHz`) |
| **Small-Signal `1%` Settle (`50 mV`)** | — | **`30.8 ns` (`0.23%` OS)** | `13.7 ns` rise (`1.20 V → 1.25 V` unity step) |
| **Large-Signal Slew Rate (R / F)** | — | **`11.97 / 10.78 V/µs`** | `0.90 V → 1.25 V` step (`CL = 2 pF`) |
| **Quiescent Current / Power** | `74.86 µA` | **`74.84 µA` (`0.247 mW`)** | `44.84 µA` core `VDPWR` + `30 µA` `Iref` |

---

## 3. Architecture & Color-Coded Schematics (`xschem`)

Net color legend (auto-applied in Xschem UI via [`xschem/color_nets.tcl`](xschem/color_nets.tcl) and [`xschem/xschemrc`](xschem/xschemrc)):  
`VDD` (**Red**) · `VSS` (**Blue**) · `vin_p/vp` (**Forest Green**) · `vin_n/vn` (**Teal**) · `vout` (**Magenta**) · `vbias_in/vbias_tail` (**Gold**) · `vbias_1` (**Coral**) · `vbias_2` (**Olive**)

![Top-Level Color-Coded Schematic](docs/images/sch_amp_single_stage.png)

<details>
<summary><b>View Color-Coded Core (<code>amp_stg_1</code>) &amp; Bias (<code>amp_bias</code>) Schematics and Full Transistor Table</b></summary>

![Amplifier Core Schematic](docs/images/sch_amp_stg_1.png)
![Bias Network Schematic](docs/images/sch_amp_bias.png)

| Block | Instance | Device | `W / L` (`nf`, `m`) | Role |
| :--- | :--- | :--- | :---: | :--- |
| `amp_stg_1` | `XM1`, `XM7` | `nfet_03v3` | `16u / 1.4u` (`nf=2, m=2` → `32u`) | Common-centroid interleaved input pair (`D-P-NN-PP-NN-P-D`) |
| `amp_stg_1` | `XMD` | `nfet_03v3` | `8u / 1.4u` (`nf=1, m=2`) | Input-pair outer `VSS`-tied dummy fingers |
| `amp_stg_1` | `XM3` | `nfet_03v3` | `32u / 1.4u` (`nf=4`) | `30 µA` tail current sink |
| `amp_stg_1` | `XM4`, `XM5` | `nfet_03v3` | `16u / 2.0u` (`nf=4`) | Interdigitized NMOS cascode pair (`nfet_03v3_casc_nf12`) |
| `amp_stg_1` | `XMDNE`, `XMDNC` | `nfet_03v3` | `4u / 2.0u` (`nf=1, m=2` each) | NMOS cascode outer & center `VSS`-tied dummies |
| `amp_stg_1` | `XM2`, `XM8` | `pfet_03v3` | `28u / 2.0u` (`nf=4`) | Interdigitized PMOS cascode pair (`pfet_03v3_casc_nf12`) |
| `amp_stg_1` | `XM9`, `XM10` | `pfet_03v3` | `28u / 2.0u` (`nf=4`) | Interdigitized PMOS active load mirror (`pfet_03v3_load_nf10`) |
| `amp_stg_1` | `XMDP1`, `XMDPC` | `pfet_03v3` | `7u / 2.0u` (`m=4` / `m=2`) | PMOS load/cascode outer & center `VDD`-tied dummies |
| `amp_bias` | `XM1` / `XM3` | `nfet_03v3` | `32u / 1.4u` / `8u / 1.4u` | `30 µA` input mirror & `7.5 µA` (`4:1`) leg |
| `amp_bias` | `XM4`, `XM5` | `pfet_03v3` | `1u / 1.4u` (`nf=1`) | PMOS mirror & `vbias_1` reference |
| `amp_bias` | `XM8` / `XM7` | `nfet_03v3` | `8u / 1.4u` / `1u / 9.0u` | `vbias_2` diode + deep-triode headroom shifter |

</details>

**Pinout ([`info.yaml`](info.yaml)):** `ua[0]` = `vin_p` (`IN+`), `ua[1]` = `vin_n` (`IN-`), `ua[2]` = `vout`, `ua[3]` = `vbias_in` (`30 µA` in), `VDPWR` = `3.3 V`, `VGND` = `0 V`.

---

## 4. Physical Layout & Sign-Off (`Magic` & `KLayout`)

![Full Chip 1x2 Layout Overview](docs/images/layout_overview.png)
![Interdigitized Op-Amp Core Layout Zoom](docs/images/layout_core.png)

| Sign-Off Check | Result |
| :--- | :--- |
| **Magic Full DRC (`drc catchup`)** | **`0` errors** across all subcells and top-level `tt_um_ece298_analog_op_amp` |
| **KLayout Sign-Off DRC + Antenna (`gf180mcu.drc`)** | **`0` non-density / antenna violations** (`Metal5` completely empty) |
| **Netgen LVS** | **`Circuits match uniquely`** (core hierarchy + full-chip pinout, `0` rail shorts) |

---

## 5. Verification Dashboards (`ngspice`)

![Testbench Simulation Dashboard](docs/images/testbench_dashboard.png)
![PVT and 100-Run Monte Carlo Dashboard](docs/images/transient_mfg_dashboard.png)

### PVT Corner Performance (`CL = 2 pF`, PEX Extracted)

| PVT Corner | `Iref = 30 µA` (`A0` / `GBW` / `PM`) | `Rext = 100 kΩ` (`Iref` / `A0` / `GBW`) | `1%` Settle (`30 µA`) | Slew Rate (R / F) |
| :--- | :---: | :---: | :---: | :---: |
| **`TT` (`3.3 V, 27 °C`)** | `102.07 dB` / `17.09 MHz` / `70.4°` | `25.3 µA` / `102.43 dB` / `15.11 MHz` | `30.8 ns` | `11.97 / 10.78 V/µs` |
| **`SS` (`3.3 V, 27 °C`)** | `102.11 dB` / `16.53 MHz` / `70.6°` | `24.2 µA` / `103.07 dB` / `14.17 MHz` | — | `11.79 / 9.85 V/µs` |
| **`SS` (`3.0 V, 125 °C`)** | `80.28 dB` / `13.72 MHz` / `70.8°` | `22.1 µA` / `99.54 dB` / `11.01 MHz` | `38.2 ns` | `10.34 / 9.35 V/µs` |
| **`FF` (`3.6 V, -40 °C`)** | `101.05 dB` / `20.61 MHz` / `70.0°` | `28.8 µA` / `100.50 dB` / `20.00 MHz` | `24.5 ns` | `12.74 / 11.44 V/µs` |
| **`FS` / `SF` (`3.3 V, 27 °C`)** | `101.50` / `102.18 dB` (`~70.4°`) | `~102 dB` | `~30 ns` | `12.1 / 11.8 V/µs` |

> **Biasing Tip:** A single external `100 kΩ` (`1%`) resistor from `VDPWR` to `ua[3]` provides automatic PVT negative feedback—lowering `Iref` to `22.1 µA` at hot/low-`VDD` (`99.5 dB` gain) while raising it to `28.8 µA` at cold/high-`VDD` (`100.5 dB` gain). Use `84.5 kΩ` (or a `30 µA` current source) for maximum `17 MHz` bandwidth and `12 V/µs` slew rate at nominal `3.3 V`.

---

## 6. Quick Start (`iic-osic-tools` + `gf180mcuD`)

- **Color-Coded Schematics (UI):** `xschem --rcfile xschem/xschemrc xschem/amp_single_stage.sch` *(or run `source color_nets.tcl` in the Xschem Tcl console)*
- **Layout:** `magic -rcfile $PDK_ROOT/gf180mcuD/libs.tech/magic/gf180mcuD.magicrc mag/tt_um_ece298_analog_op_amp.mag`
- **PEX & Monte Carlo Scripts:** `./run_pex_sim.sh` and `./run_transient_mfg.sh`
