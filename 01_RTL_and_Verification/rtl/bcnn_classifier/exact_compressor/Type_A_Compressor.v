
`timescale 1 ns / 1 ps

module Type_A_Compressor (
	input         a0,
	input         a1,
	input         a2,
	input         a3,
	input         b0,
	input         b1,
	input         b2,
	input         b3,
	input         cin,
	output wire   cout,
	output wire   sum,
	output wire   carry
);

wire x0;
wire x1;
wire x2;
wire x3;
wire s0;

assign x0 = a0 & b3;
assign x1 = a1 & b2;
assign x2 = a2 & b1;
assign x3 = a3 & b0;

assign s0   = x0 ^ x1 ^ x2;
assign cout = (x0 & x1) | ((x0 ^ x1) & x2);

assign sum   = s0 ^ x3 ^ cin;
assign carry = (s0 & x3) | ((s0 ^ x3) & cin);

endmodule

