
`timescale 1 ns / 1 ps

module RCA_8_Bit (
	input       [7:0] a,
	input       [7:0] b,
	output wire [7:0] sum
);

wire c1;
wire c2;
wire c3;
wire c4;
wire c5;
wire c6;
wire c7;
wire c8;

Full_Adder f1 ( .a (a[0]), .b (b[0]), .c (1'b0), .sum (sum[0]), .carry (c1) );
Full_Adder f2 ( .a (a[1]), .b (b[1]), .c (c1  ), .sum (sum[1]), .carry (c2) );
Full_Adder f3 ( .a (a[2]), .b (b[2]), .c (c2  ), .sum (sum[2]), .carry (c3) );
Full_Adder f4 ( .a (a[3]), .b (b[3]), .c (c3  ), .sum (sum[3]), .carry (c4) );

Full_Adder f5 ( .a (a[4]), .b (b[4]), .c (c4  ), .sum (sum[4]), .carry (c5) );
Full_Adder f6 ( .a (a[5]), .b (b[5]), .c (c5  ), .sum (sum[5]), .carry (c6) );
Full_Adder f7 ( .a (a[6]), .b (b[6]), .c (c6  ), .sum (sum[6]), .carry (c7) );
Full_Adder f8 ( .a (a[7]), .b (b[7]), .c (c7  ), .sum (sum[7]), .carry (c8) );

endmodule

