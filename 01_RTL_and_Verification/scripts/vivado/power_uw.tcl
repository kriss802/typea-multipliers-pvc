# Run from scripts/vivado after run_mult2.tcl.
foreach v {EXACT AA X1 X2 X3} {
  open_checkpoint reports/mult2_$v/routed.dcp
  set_units -power uW
  set_switching_activity -default_toggle_rate 25 -default_static_probability 0.5
  report_power -hierarchical_depth 2 -file reports/mult2_$v/power_uW.rpt
  close_design
}
