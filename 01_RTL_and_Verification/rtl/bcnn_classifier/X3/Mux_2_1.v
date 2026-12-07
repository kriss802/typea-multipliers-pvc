
`timescale 1 ns / 1 ps

module Mux_2_1 (
	input       [7:0] a,
	input       [7:0] b,
	input             sel,
	output wire [7:0] x
);

assign x = (sel == 1'b0)? a : b;

endmodule

