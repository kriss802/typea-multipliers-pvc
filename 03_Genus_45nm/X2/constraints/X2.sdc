# -----------------------------------------------------------------------------
# X2.sdc - constraints for Optimized_LUT_Apx_Comp_Multiplier (Optimized LUT multiplier with approximate compressor x2)
#
# Paths: d_a/d_b -> compressor tree -> D_FF -> product_s
#   in -> reg  : input delay + reduction tree must fit in one period
#   reg -> out : clk-to-q + output delay
# Knobs come from scripts/setup.tcl (overridable from the shell).
# Units follow the loaded .lib (gsclib045: ns / pF).
# -----------------------------------------------------------------------------

set CLK_PERIOD $::env(CLK_PERIOD)
set IO_DELAY   [expr {$CLK_PERIOD * $::env(IO_DELAY_PCT)}]
set OUT_LOAD   $::env(OUT_LOAD)
set DRIVE_CELL $::env(DRIVE_CELL)

# ---- Clock ------------------------------------------------------------------
create_clock -name clk -period $CLK_PERIOD [get_ports clk]
set_clock_uncertainty -setup [expr {$CLK_PERIOD * 0.05}] [get_clocks clk]
set_clock_uncertainty -hold  0.05                        [get_clocks clk]
set_clock_transition  0.10                               [get_clocks clk]

# ---- Inputs -----------------------------------------------------------------
set data_inputs [get_ports {d_a[*] d_b[*]}]
set_input_delay  -max $IO_DELAY -clock clk $data_inputs
set_input_delay  -min 0.0       -clock clk $data_inputs
set_input_transition 0.10 $data_inputs
if {$DRIVE_CELL ne ""} {
    set_driving_cell -lib_cell $DRIVE_CELL $data_inputs
}

# Asynchronous active-low reset: not timed in synthesis
set_false_path -from [get_ports reset]

# ---- Outputs ----------------------------------------------------------------
set_output_delay -max $IO_DELAY -clock clk [get_ports {product_s[*]}]
set_output_delay -min 0.0       -clock clk [get_ports {product_s[*]}]
set_load $OUT_LOAD [get_ports {product_s[*]}]

# ---- Design rules -----------------------------------------------------------
set_max_fanout     16  [current_design]
set_max_transition 0.5 [current_design]
