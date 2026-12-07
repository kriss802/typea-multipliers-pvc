# Cadence Genus RTL Synthesis Script - X3 (Optimized_LUT_Apx_Comp_Multiplier)
# Run from the X3 folder in a NEW Genus session:   genus -files run.tcl
# (or start genus and type: source run.tcl)
set_db information_level 7

# ---- 45 nm library: EDIT THESE TWO LINES for your server ----
set LIB_PATH /home/install/FOUNDRY/digital/45nm/dig/lib
set LIB_FILE slow.lib

# ---- Cell area from the LEF -------------------------------------------------
# The 45 nm slow.lib has no "area" for its cells, so Genus reports only cell
# counts. The script copies the .lib to ./lib_area/ and adds each cell's LEF
# footprint (SIZE w BY h, um^2) as its area. The original .lib is not changed.
# Set LEF_FILE to the 45 nm standard-cell LEF (find it with:
#   find /home/install/FOUNDRY/digital/45nm -name "*.lef"   )
# Leave it "" to search $LIB_PATH/../lef automatically.
set LEF_FILE ""

proc lef_sizes {lef} {
    set sizes [dict create]; set m ""
    set fh [open $lef r]
    while {[gets $fh line] >= 0} {
        if {[regexp {^\s*MACRO\s+(\S+)} $line -> m]} { continue }
        if {$m ne "" && [regexp {^\s*SIZE\s+([0-9.eE+-]+)\s+BY\s+([0-9.eE+-]+)} $line -> w h]} {
            dict set sizes $m [expr {$w * $h}]; set m ""
        }
    }
    close $fh
    return $sizes
}
if {$LEF_FILE eq ""} {
    set best 0
    foreach f [glob -nocomplain [file join $LIB_PATH .. lef *.lef] [file join $LIB_PATH .. lef * *.lef]] {
        set n [dict size [lef_sizes $f]]
        if {$n > $best} { set best $n; set LEF_FILE $f }
    }
}
if {$LEF_FILE ne "" && [file readable $LEF_FILE]} {
    set sizes [lef_sizes $LEF_FILE]
    file mkdir lib_area
    set src [file join $LIB_PATH $LIB_FILE]
    set dst [file join [pwd] lib_area [file rootname $LIB_FILE]_area.lib]
    # cells that already have an area keep it
    set have [dict create]; set cur ""
    set fh [open $src r]
    while {[gets $fh line] >= 0} {
        if {[regexp {^\s*cell\s*\(\s*"?([^")\s]+)"?\s*\)} $line -> cur]} { continue }
        if {$cur ne "" && [regexp {^\s*area\s*:\s*([0-9.eE+-]+)} $line -> a] && $a > 0} { dict set have $cur 1 }
    }
    close $fh
    set in [open $src r]; set out [open $dst w]; set nadd 0; set ncell 0; set c ""
    while {[gets $in line] >= 0} {
        # drop the cell's own area line (0 in this slow.lib; Genus keeps the LAST
        # definition, so it would override the LEF area written above it)
        if {$c ne "" && [dict exists $sizes $c] && ![dict exists $have $c] &&
            [regexp {^\s*area\s*:} $line]} { continue }
        puts $out $line
        if {[regexp {^\s*cell\s*\(\s*"?([^")\s]+)"?\s*\)} $line -> c]} {
            incr ncell
            if {![dict exists $have $c] && [dict exists $sizes $c]} {
                puts $out "    area : [format %.4f [dict get $sizes $c]] ;"
                incr nadd
            }
        }
    }
    close $in; close $out
    puts "AREA: added LEF footprint area to $nadd of $ncell cells from $LEF_FILE ([dict size $sizes] LEF macros)"
    if {$nadd == 0} {
        puts "AREA: no cell names matched. First LEF macros: [lrange [dict keys $sizes] 0 5]"
    }
    set LIB_PATH [file dirname $dst]
    set LIB_FILE [file tail $dst]
} else {
    puts "AREA: no LEF found - area will be 0. Set LEF_FILE at the top of run.tcl."
}

set_db init_lib_search_path $LIB_PATH
set_db library $LIB_FILE

# Constraint values read by constraints/X3.sdc (same for all five designs)
set ::env(CLK_PERIOD)   10.0
set ::env(IO_DELAY_PCT) 0.2
set ::env(OUT_LOAD)     0.01
set ::env(DRIVE_CELL)   ""

# Read HDL & Build Generic Schematic
set_db init_hdl_search_path rtl
read_hdl -v2001 {D_FF.v Half_Adder.v Full_Adder.v Exact_4_2_Compressor.v Type_A_HA.v Type_A_FA.v Type_A_Appx_Compressor_x3.v OPtimized_LUT_Apx_Comp_Multiplier.v}
elaborate Optimized_LUT_Apx_Comp_Multiplier

# Apply SDC Constraints
read_sdc constraints/X3.sdc

# Optimization & Mapping (hierarchy flattened, as in the earlier runs)
set_db auto_ungroup both
set_db syn_generic_effort high
syn_generic
set_db syn_map_effort high
syn_map
set_db syn_opt_effort high
syn_opt

# Export Netlist & Gate-Level SDC
file mkdir outputs reports
write_hdl > outputs/Optimized_LUT_Apx_Comp_Multiplier_netlist.v
write_sdc > outputs/Optimized_LUT_Apx_Comp_Multiplier.sdc
write_sdf > outputs/Optimized_LUT_Apx_Comp_Multiplier.sdf

# Reports
report_area   > reports/area.rpt
report_timing > reports/timing.rpt
report_power  > reports/power.rpt
report_gates  > reports/gates.rpt
report_qor    > reports/qor.rpt

# Area of the mapped netlist from the LEF footprints (independent of the .lib):
# sum of SIZE w x h over all leaf instances, um^2.
if {[info exists sizes] && [dict size $sizes]} {
    set fh [open reports/area_lef.rpt w]
    set total 0.0; set missing {}; set count [dict create]
    foreach i [get_db insts] {
        set c [get_db $i .base_cell.base_name]
        dict incr count $c
        if {[dict exists $sizes $c]} { set total [expr {$total + [dict get $sizes $c]}] } else { lappend missing $c }
    }
    puts $fh "Cell area from LEF footprints ($LEF_FILE)"
    puts $fh [format "%-16s %6s %10s %12s" Cell Count "Area/cell" "Area(um2)"]
    foreach c [lsort [dict keys $count]] {
        set n [dict get $count $c]
        set a [expr {[dict exists $sizes $c] ? [dict get $sizes $c] : 0.0}]
        puts $fh [format "%-16s %6d %10.4f %12.4f" $c $n $a [expr {$n * $a}]]
    }
    puts $fh [format "TOTAL %d instances, cell area %.4f um2" [llength [get_db insts]] $total]
    if {[llength $missing]} { puts $fh "No LEF size for: [lsort -unique $missing]" }
    close $fh
    puts [format "AREA (LEF): %.4f um2 -> reports/area_lef.rpt" $total]
}

gui_show
