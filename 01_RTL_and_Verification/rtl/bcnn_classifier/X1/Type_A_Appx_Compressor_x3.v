
`timescale 1 ns / 1 ps

module Type_A_Compressor_x3 (
	input         a0,
	input         a1,
	input         a2,
	input         a3,
	input         b0,
	input         b1,
	input         b2,
	input         b3,
	output wire   sum,
	output wire   carry
);

wire x0;
wire x1;
wire x2;
wire x3;
wire s0;
wire w0;
wire w1;
wire w2;

assign x0 = a0 & b3;
assign x1 = a1 & b2;
assign x2 = a2 & b1;
assign x3 = a3 & b0;

assign w0 = x0 | x1;
assign w1 = (x0 & x1) | x2;
assign w2 = ((x0 & x1) & x2) | x3;

assign sum   = w0 ^ w1 ^ w2;
assign carry = (w0 & w1) | ((w0 ^ w1) & w2);

endmodule




