
`timescale 1 ns / 1 ps

module Type_A_FA (
	input       a0,
	input       a1,
	input       a2,
	input       b0,
	input       b1,
	input       b2,
	output wire sum,
	output wire carry
);

wire x0;
wire x1;
wire x2;

assign x0 = a0 & b2;
assign x1 = a1 & b1;
assign x2 = a2 & b0;

assign sum   = x0 ^ x1 ^ x2;
assign carry = (x0 & x1) | ((x0 ^ x1) & x2);

endmodule 



