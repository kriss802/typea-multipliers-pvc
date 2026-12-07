
`timescale 1 ns / 1 ps

module RBS_8_Bit (
	input       [7:0] a,
	input       [7:0] b,
	output wire [7:0] diff,
	output wire       borrow
);

wire c1;
wire c2;
wire c3;
wire c4;
wire c5;
wire c6;
wire c7;

Full_Subtractor f1 ( .a (a[0]), .b (b[0]), .c (1'b0), .Difference (diff[0]), .Borrow (c1) );
Full_Subtractor f2 ( .a (a[1]), .b (b[1]), .c (c1  ), .Difference (diff[1]), .Borrow (c2) );
Full_Subtractor f3 ( .a (a[2]), .b (b[2]), .c (c2  ), .Difference (diff[2]), .Borrow (c3) );
Full_Subtractor f4 ( .a (a[3]), .b (b[3]), .c (c3  ), .Difference (diff[3]), .Borrow (c4) );

Full_Subtractor f5 ( .a (a[4]), .b (b[4]), .c (c4  ), .Difference (diff[4]), .Borrow (c5) );
Full_Subtractor f6 ( .a (a[5]), .b (b[5]), .c (c5  ), .Difference (diff[5]), .Borrow (c6) );
Full_Subtractor f7 ( .a (a[6]), .b (b[6]), .c (c6  ), .Difference (diff[6]), .Borrow (c7) );
Full_Subtractor f8 ( .a (a[7]), .b (b[7]), .c (c7  ), .Difference (diff[7]), .Borrow (borrow) );

endmodule


