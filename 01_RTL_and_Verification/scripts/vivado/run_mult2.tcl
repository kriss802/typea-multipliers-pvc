# usage: vivado -mode batch -source run_mult.tcl -tclargs <EXACT|AA|X1|X2|X3>
set v [lindex $argv 0]
set root [file normalize [file dirname [info script]]]
array set dirs {EXACT exact_lut_fa_ha AA exact_compressor X1 X1 X2 X2 X3 X3}
set src [file normalize $root/../../rtl/multipliers/$dirs($v)]
set rpt $root/reports/mult2_$v
file mkdir $rpt
foreach f [glob $src/*.v] { read_verilog $f }
if {$v eq "EXACT"} { read_verilog $root/wrap_exact.v } else { read_verilog $root/wrap_opt.v }
synth_design -top mult_wrap -part xc7z020clg484-1 -mode out_of_context -flatten_hierarchy rebuilt
create_clock -period 10.000 -name clk [get_ports clk]
opt_design; place_design; route_design
set_switching_activity -default_toggle_rate 25 -default_static_probability 0.5
report_utilization -file $rpt/utilization.rpt
report_timing_summary -max_paths 5 -file $rpt/timing.rpt
report_power -file $rpt/power.rpt
report_power -format xml -file $rpt/power.xml
report_power -hierarchical_depth 2 -file $rpt/power_hier.rpt
write_checkpoint -force $rpt/routed.dcp
puts "DONE $v [version -short]"
