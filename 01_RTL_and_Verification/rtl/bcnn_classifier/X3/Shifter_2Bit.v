
`timescale 1 ns / 1 ps

module Shifter_2Bit (
	input       [7:0] a,
	output wire [7:0] y
);

assign y [7:0] = { 6'b000000, a[7:6] };

endmodule 

