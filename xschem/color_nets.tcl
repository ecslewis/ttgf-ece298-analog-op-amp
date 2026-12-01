# Color-code op-amp nets in Xschem UI (non-invasive, preserves LVS/netlisting)
# Usage inside Xschem Tcl console:   source color_nets.tcl
# Usage from CLI:                    xschem --rcfile xschem/xschemrc xschem/amp_stg_1.sch
#
# Palette indices (light_colors, offset +7):
#   0 -> #ff0000 (Red)         : VDD power rail
#   5 -> #0000cc (Deep Blue)   : VSS ground rail
#   7 -> #557755 (Forest Green): Non-inverting input (vp / vin_p)
#   2 -> #00aaaa (Teal)        : Inverting input (vn / vin_n)
#  11 -> #ce0097 (Magenta)     : Output (vout)
#  13 -> #ef6158 (Coral)       : PMOS cascode bias (vbias_1)
#   6 -> #666600 (Amber/Olive) : NMOS cascode bias (vbias_2)
#  14 -> #fdb200 (Gold/Orange) : External / tail bias (vbias_in / vbias_tail)

proc color_opamp_nets {} {
    xschem unhilight
    xschem set incr_hilight 0

    proc _try_hl {color_idx net} {
        xschem set hilight_color $color_idx
        catch { xschem hilight_netname $net }
    }

    # Power rails
    _try_hl 0  VDD
    _try_hl 5  VSS

    # Differential inputs
    _try_hl 7  vp
    _try_hl 7  vin_p
    _try_hl 2  vn
    _try_hl 2  vin_n

    # Output
    _try_hl 11 vout

    # Bias network
    _try_hl 14 vbias_in
    _try_hl 14 vbias_tail
    _try_hl 13 vbias_1
    _try_hl 6  vbias_2

    # Top-level amp_single_stage internal bias wires (#net1 = vbias_1, #net2 = vbias_2)
    set cur_sch [file tail [xschem get current_name]]
    if {$cur_sch eq "amp_single_stage.sch"} {
        _try_hl 13 "#net1"
        _try_hl 6  "#net2"
    }

    xschem redraw
}

color_opamp_nets
