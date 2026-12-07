
`timescale 1 ns / 1 ps

module Type_A_HA (
	input       a0,
	input       a1,
	input       b0,
	input       b1,
	output wire sum,
	output wire carry
);

wire x0;
wire x1;

assign x0 = a0 & b1;
assign x1 = a1 & b0;

assign carry = x0 & x1;
assign sum   = x0 ^ x1;

endmodule 


