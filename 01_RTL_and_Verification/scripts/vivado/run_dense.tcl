# Out-of-context implementation of the original decision stage (Dense-1 + Dense-2)
# on XC7Z020-1 with a 10 ns clock.
# usage: vivado -mode batch -source run_dense.tcl
set root [file normalize [file dirname [info script]]]
set rtl  [file normalize $root/../../rtl/bcnn_classifier/exact_lut_fa_ha]
set rpt  $root/reports/dense_original
file mkdir $rpt
foreach f [list $rtl/Dense_1_bTanH.v $rtl/Dense_2_Sigmoid.v $root/dense_orig_wrap.v] { read_verilog $f }
synth_design -top Dense_orig -part xc7z020clg484-1 -mode out_of_context
create_clock -period 10.000 -name clk [get_ports clk]
opt_design; place_design; route_design
set_units -power uW
set_switching_activity -default_toggle_rate 25 -default_static_probability 0.5
report_utilization -file $rpt/utilization.rpt
report_timing_summary -file $rpt/timing.rpt
report_power -hierarchical_depth 2 -file $rpt/power_uW.rpt
puts "DONE original"
