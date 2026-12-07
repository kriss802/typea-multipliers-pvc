
`timescale 1 ns / 1 ps

module Shifter_1Bit (
	input       [7:0] a,
	output wire [7:0] y
);

assign y [7:0] = { 5'b00000, a[7:5] };

endmodule 


