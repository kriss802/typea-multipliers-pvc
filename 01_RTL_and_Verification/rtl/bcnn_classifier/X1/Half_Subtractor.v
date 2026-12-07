
`timescale 1 ns / 1 ps

module Half_Subtractor (
	input              a,
	input              b,
	output wire        Difference,
	output wire        Borrow
);

assign Difference   =   a  ^ b;
assign Borrow       = (~a) & b;

endmodule


