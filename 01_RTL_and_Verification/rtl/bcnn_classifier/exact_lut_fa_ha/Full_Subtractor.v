
`timescale 1 ns / 1 ps

module Full_Subtractor (
	input            a,
	input            b,
	input            c,
	output wire      Difference,
	output wire      Borrow
);

wire d1;
wire b1;
wire b2;

assign Borrow = b1 | b2;

Half_Subtractor h1 ( .a ( a  ), .b ( b ), .Difference ( d1 ), .Borrow ( b1 ) );

Half_Subtractor h2 ( .a ( d1 ), .b ( c ), .Difference (Difference), .Borrow ( b2 ) );


endmodule



