
`timescale 1 ns / 1 ps

module Exact_4_2_Compressor (
	input              x1,
	input              x2,
	input              x3,
	input              x4,
	input              Tin,
	output wire        Tout,
	output wire        C,
	output wire        S
);

wire s1;


Full_Adder f1 ( .a (x4), .b (x3), .c (x2),  .sum (s1), .carry (Tout) );

Full_Adder f2 ( .a (x1), .b (s1), .c (Tin), .sum (S),  .carry (C) );


endmodule

