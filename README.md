![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# Telescopic Cascode Operational Amplifier (GF180MCU / TinyTapeout)

**Authors:** Qasim Ebsim & Ella Lewis · **Course:** ECE298A  
**Process:** GlobalFoundries 180 nm 3.3 V CMOS (`gf180mcuD`, `M1–M4`) · **Tile:** TinyTapeout `1 × 2` Analog (`346.64 µm × 325.36 µm`)

A low-power (`0.247 mW`), high-gain (`102 dB`) **single-stage telescopic cascode operational amplifier** designed for [TinyTapeout](https://tinytapeout.com/). It combines an interdigitized common-centroid amplifier core (`amp_stg_1`), an all-MOS self-biased cascode network (`amp_bias`), and `17.5 pF` of on-chip power decoupling, and uses the TinyTapeout analog pad/mux capacitance (`2–15 pF`) as its dominant compensation pole.

> **Full Datasheet & Bench Testing:** See [**`docs/info.md`**](docs/info.md) for the complete architecture walkthrough, post-layout specifications, schematic/PEX/Monte Carlo details, and hardware bring-up guide.

---

## TinyTapeout Links & Project Files

- **TinyTapeout:** [tinytapeout.com](https://tinytapeout.com/) · [TinyTapeout Analog Specification](https://tinytapeout.com/specs/analog/)
- **Project Datasheet & Bring-Up Guide:** [`docs/info.md`](docs/info.md)
- **Project Metadata & Pin Mapping:** [`info.yaml`](info.yaml)

| Path | Description |
| :--- | :--- |
| [`docs/info.md`](docs/info.md) | TinyTapeout datasheet, full post-layout specs, and lab testbench guide |
| [`info.yaml`](info.yaml) | TinyTapeout tile size, module name, and analog pin assignments |
| [`xschem/`](xschem/) | Schematics (`amp_single_stage.sch`, `amp_stg_1.sch`, `amp_bias.sch`) and PEX netlist |
| [`mag/`](mag/) | Magic layouts (`tt_um_ece298_analog_op_amp.mag`, `amp_single_stage.mag`, core subcells) |
| [`gds/`](gds/tt_um_ece298_analog_op_amp.gds), [`lef/`](lef/tt_um_ece298_analog_op_amp.lef) | Sign-off GDSII stream and LEF macro abstract |
| [`src/project.v`](src/project.v) | Top-level Verilog analog blackbox wrapper |
| [`run_pex_sim.sh`](run_pex_sim.sh), [`run_transient_mfg.sh`](run_transient_mfg.sh) | `ngspice` RC-PEX, PVT corner, and Monte Carlo verification scripts |

---

## At a Glance

![Full Chip 1x2 Layout Overview](docs/images/layout_overview.png)

| Pin / Metric | Value | Notes |
| :--- | :--- | :--- |
| **Analog Pinout** | `ua[0]` `IN+` · `ua[1]` `IN-` · `ua[2]` `VOUT` · `ua[3]` `IREF` | `VDPWR = 3.3 V`, `VGND = 0 V` (`ua[4..5]` unused) |
| **Open-Loop Gain / GBW** | `102.07 dB` / `16.99 MHz` (`17.10 MHz` core PEX) | Unloaded, `CL = 2 pF`, `Iref = 30 µA` |
| **Phase / Gain Margin** | `70.37°` / `35.64 dB` (`87.35°` at `CL = 15 pF`) | Unconditionally stable across pad/probe loads |
| **Supply / Power** | `74.84 µA` / `0.247 mW` | `44.84 µA` core + `30 µA` bias reference |
| **Sign-Off** | Magic DRC `0` · KLayout DRC/Antenna Clean · Netgen LVS Clean | `Metal5` unused (`0` polygons) |

---

## Quick Start (`iic-osic-tools` + `gf180mcuD`)

- **Open Schematic:** `xschem --rcfile xschem/xschemrc xschem/amp_single_stage.sch`
- **Open Layout:** `magic -rcfile $PDK_ROOT/gf180mcuD/libs.tech/magic/gf180mcuD.magicrc mag/tt_um_ece298_analog_op_amp.mag`
- **Run Verification:** `./run_pex_sim.sh` and `./run_transient_mfg.sh`
