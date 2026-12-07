# Requires the Vivado project of each build (PAR_VIVADO, not included: it holds
# Xilinx IP). Recreate it from rtl/bcnn_classifier/<variant> and the IP list in README.md.
# usage: vivado -mode batch -source run_bcnn.tcl -tclargs <variant>
set v [lindex $argv 0]
set root [file normalize [file dirname [info script]]]
set rpt $root/reports/bcnn_$v
file mkdir $rpt
open_project $root/bcnn/$v/PAR_VIVADO/PAR_VIVADO.xpr
upgrade_ip [get_ips]
generate_target all [get_ips]
reset_run synth_1
launch_runs impl_1 -jobs 4
wait_on_run impl_1
open_run impl_1
report_utilization -file $rpt/utilization_placed.rpt
report_timing_summary -file $rpt/timing_summary_routed.rpt
report_power -file $rpt/power_routed.rpt
puts "DONE $v [version -short]"
close_project
