set root [file normalize [file dirname [info script]]]
foreach v {Y48 LM7 150Q 2AC 185Q FTA 13QR} {
 foreach f [glob $root/$v/*.v] { read_verilog [list $f] }
 read_verilog [list $root/D_FF.v]
 read_verilog [list $root/wrap_opt.v]
 synth_design -top mult_wrap -part xc7z020clg484-1 -mode out_of_context -flatten_hierarchy rebuilt
 create_clock -period 10.000 -name clk [get_ports clk]
 opt_design; place_design; route_design
 set_units -power uW
 set_switching_activity -default_toggle_rate 25 -default_static_probability 0.5
 report_utilization -file "$root/$v.util.rpt"
 report_timing_summary -max_paths 1 -file "$root/$v.timing.rpt"
 report_power -hierarchical_depth 2 -file "$root/$v.power.rpt"
 puts "DONE $v"
 close_project
}
