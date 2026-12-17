
`timescale 1 ns / 1 ps

module D_FF (
	input             clk,
	input             reset,
	input      [15:0] data_in,
	output reg [15:0] data_out
);

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		data_out <= 'b0;
	end
	else begin
		data_out <= data_in;
	end
end

endmodule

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


`timescale 1 ns / 1 ps

module Exact_LUT_AA_Multiplier (
	input              clk,
	input              reset,
	input        [7:0] data_a,
	input        [7:0] data_b,
	output wire [15:0] product_s
); 

wire [20:0] s;
wire [20:0] c;
wire        a0b0;
wire        a3b0;
wire        a6b0;
wire        a7b1;
wire        a7b4;
wire        a7b7;
wire [13:0] x;
wire [13:0] y;
wire [11:0] u;
wire [11:0] v;
wire [11:0] m;
wire  [6:0] l;
wire [15:0] product;


D_FF dffx1 ( .clk (clk), .reset (reset), .data_in (product), .data_out (product_s));

//----------------------State 1 -------------------

Type_A_HA thax1  ( .a0 (data_a[0]), .a1 (data_a[1]),                                   .b1 (data_b[1]), .b0 (data_b[0]), .sum (s[ 0]), .carry (c[ 0]) );
Type_A_FA tfax1  ( .a0 (data_a[0]), .a1 (data_a[1]), .a2 (data_a[2]), .b2 (data_b[2]), .b1 (data_b[1]), .b0 (data_b[0]), .sum (s[ 1]), .carry (c[ 1]) );
Type_A_FA tfax2  ( .a0 (data_a[0]), .a1 (data_a[1]), .a2 (data_a[2]), .b2 (data_b[3]), .b1 (data_b[2]), .b0 (data_b[1]), .sum (s[ 2]), .carry (c[ 2]) );
Type_A_FA tfax3  ( .a0 (data_a[0]), .a1 (data_a[1]), .a2 (data_a[2]), .b2 (data_b[4]), .b1 (data_b[3]), .b0 (data_b[2]), .sum (s[ 3]), .carry (c[ 3]) );
Type_A_FA tfax4  ( .a0 (data_a[0]), .a1 (data_a[1]), .a2 (data_a[2]), .b2 (data_b[5]), .b1 (data_b[4]), .b0 (data_b[3]), .sum (s[ 4]), .carry (c[ 4]) );
Type_A_FA tfax5  ( .a0 (data_a[0]), .a1 (data_a[1]), .a2 (data_a[2]), .b2 (data_b[6]), .b1 (data_b[5]), .b0 (data_b[4]), .sum (s[ 5]), .carry (c[ 5]) );
Type_A_FA tfax6  ( .a0 (data_a[0]), .a1 (data_a[1]), .a2 (data_a[2]), .b2 (data_b[7]), .b1 (data_b[6]), .b0 (data_b[5]), .sum (s[ 6]), .carry (c[ 6]) );
Type_A_FA tfax7  ( .a0 (data_a[1]), .a1 (data_a[2]), .a2 (data_a[3]), .b2 (data_b[7]), .b1 (data_b[6]), .b0 (data_b[5]), .sum (s[ 7]), .carry (c[ 7]) );
Type_A_FA tfax8  ( .a0 (data_a[2]), .a1 (data_a[3]), .a2 (data_a[4]), .b2 (data_b[7]), .b1 (data_b[6]), .b0 (data_b[5]), .sum (s[ 8]), .carry (c[ 8]) );
Type_A_FA tfax9  ( .a0 (data_a[3]), .a1 (data_a[4]), .a2 (data_a[5]), .b2 (data_b[7]), .b1 (data_b[6]), .b0 (data_b[5]), .sum (s[ 9]), .carry (c[ 9]) );
Type_A_FA tfax10 ( .a0 (data_a[4]), .a1 (data_a[5]), .a2 (data_a[6]), .b2 (data_b[7]), .b1 (data_b[6]), .b0 (data_b[5]), .sum (s[10]), .carry (c[10]) );
Type_A_FA tfax11 ( .a0 (data_a[5]), .a1 (data_a[6]), .a2 (data_a[7]), .b2 (data_b[7]), .b1 (data_b[6]), .b0 (data_b[5]), .sum (s[11]), .carry (c[11]) );
Type_A_HA thax2  ( .a0 (data_a[6]), .a1 (data_a[7]),                                   .b1 (data_b[7]), .b0 (data_b[6]), .sum (s[12]), .carry (c[12]) );

Type_A_HA thax3  ( .a0 (data_a[3]), .a1 (data_a[4]),                                   .b1 (data_b[1]), .b0 (data_b[0]), .sum (s[13]), .carry (c[13]) );
Type_A_FA tfax12 ( .a0 (data_a[3]), .a1 (data_a[4]), .a2 (data_a[5]), .b2 (data_b[2]), .b1 (data_b[1]), .b0 (data_b[0]), .sum (s[14]), .carry (c[14]) );
Type_A_FA tfax13 ( .a0 (data_a[3]), .a1 (data_a[4]), .a2 (data_a[5]), .b2 (data_b[3]), .b1 (data_b[2]), .b0 (data_b[1]), .sum (s[15]), .carry (c[15]) );
Type_A_FA tfax14 ( .a0 (data_a[3]), .a1 (data_a[4]), .a2 (data_a[5]), .b2 (data_b[4]), .b1 (data_b[3]), .b0 (data_b[2]), .sum (s[16]), .carry (c[16]) );
Type_A_FA tfax15 ( .a0 (data_a[4]), .a1 (data_a[5]), .a2 (data_a[6]), .b2 (data_b[4]), .b1 (data_b[3]), .b0 (data_b[2]), .sum (s[17]), .carry (c[17]) );
Type_A_FA tfax16 ( .a0 (data_a[5]), .a1 (data_a[6]), .a2 (data_a[7]), .b2 (data_b[4]), .b1 (data_b[3]), .b0 (data_b[2]), .sum (s[18]), .carry (c[18]) );
Type_A_HA thax4  ( .a0 (data_a[6]), .a1 (data_a[7]),                                   .b1 (data_b[4]), .b0 (data_b[3]), .sum (s[19]), .carry (c[19]) );

Type_A_HA thax5  ( .a0 (data_a[6]), .a1 (data_a[7]),                                   .b1 (data_b[1]), .b0 (data_b[0]), .sum (s[20]), .carry (c[20]) );

//----------------------State 2 -------------------

assign a0b0 = data_a[0] & data_b[0];
assign a3b0 = data_a[3] & data_b[0];
assign a6b0 = data_a[6] & data_b[0];
assign a7b1 = data_a[7] & data_b[1];
assign a7b4 = data_a[7] & data_b[4];
assign a7b7 = data_a[7] & data_b[7];

Half_Adder           hax1 ( .a  (s[ 1]), .b  (c[ 0]),                                                      .sum (x[ 0]), .carry (y[ 0]));
Full_Adder           fax1 ( .a  (s[ 2]), .b  (c[ 1]), .c  ( a3b0),                                         .sum (x[ 1]), .carry (y[ 1]));
Full_Adder           fax2 ( .a  (s[ 3]), .b  (c[ 2]), .c  (s[13]),                                         .sum (x[ 2]), .carry (y[ 2]));
Exact_4_2_Compressor exx1 ( .x1 (s[ 4]), .x2 (c[ 3]), .x3 (s[14]), .x4 (c[13]), .Tin (1'b0), .Tout (l[0]), .S   (x[ 3]), .C     (y[ 3]));
Exact_4_2_Compressor exx2 ( .x1 (s[ 5]), .x2 (c[ 4]), .x3 (s[15]), .x4 (c[14]), .Tin (l[0]), .Tout (l[1]), .S   (x[ 4]), .C     (y[ 4]));
Exact_4_2_Compressor exx3 ( .x1 (s[ 6]), .x2 (c[ 5]), .x3 (s[16]), .x4 (c[15]), .Tin (l[1]), .Tout (l[2]), .S   (x[ 5]), .C     (y[ 5]));
Exact_4_2_Compressor exx4 ( .x1 (s[ 7]), .x2 (c[ 6]), .x3 (s[17]), .x4 (c[16]), .Tin (l[2]), .Tout (l[3]), .S   (x[ 6]), .C     (y[ 6]));
Exact_4_2_Compressor exx5 ( .x1 (s[ 8]), .x2 (c[ 7]), .x3 (s[18]), .x4 (c[17]), .Tin (l[3]), .Tout (l[4]), .S   (x[ 7]), .C     (y[ 7]));
Exact_4_2_Compressor exx6 ( .x1 (s[ 9]), .x2 (c[ 8]), .x3 (s[19]), .x4 (c[18]), .Tin (l[4]), .Tout (l[5]), .S   (x[ 8]), .C     (y[ 8]));
Exact_4_2_Compressor exx7 ( .x1 (s[10]), .x2 (c[ 9]), .x3 ( a7b4), .x4 (c[19]), .Tin (l[5]), .Tout (l[6]), .S   (x[ 9]), .C     (y[ 9]));
Full_Adder           fax8 ( .a  (s[11]), .b  (c[10]), .c  ( l[6]),                                         .sum (x[10]), .carry (y[10]));
Half_Adder           hax2 ( .a  (s[12]), .b  (c[11]),                                                      .sum (x[11]), .carry (y[11]));
Half_Adder           hax3 ( .a  ( a7b7), .b  (c[12]),                                                      .sum (x[12]), .carry (y[12]));

Half_Adder           hax4 ( .a  (a7b1 ), .b  (c[20]),                                                      .sum (x[13]), .carry (y[13]));

//----------------------State 3 -------------------

Half_Adder           hax5  ( .a  (x[ 1]), .b  (y[ 0]),                                                      .sum (u[ 0]), .carry (v[ 0]));
Half_Adder           hax6  ( .a  (x[ 2]), .b  (y[ 1]),                                                      .sum (u[ 1]), .carry (v[ 1]));
Half_Adder           hax7  ( .a  (x[ 3]), .b  (y[ 2]),                                                      .sum (u[ 2]), .carry (v[ 2]));
Full_Adder           fax9  ( .a  (x[ 4]), .b  (y[ 3]), .c  ( a6b0),                                         .sum (u[ 3]), .carry (v[ 3]));
Full_Adder           fax10 ( .a  (x[ 5]), .b  (y[ 4]), .c  (s[20]),                                         .sum (u[ 4]), .carry (v[ 4]));
Full_Adder           fax11 ( .a  (x[ 6]), .b  (y[ 5]), .c  (x[13]),                                         .sum (u[ 5]), .carry (v[ 5]));
Full_Adder           fax12 ( .a  (x[ 7]), .b  (y[ 6]), .c  (y[13]),                                         .sum (u[ 6]), .carry (v[ 6]));
Half_Adder           hax8  ( .a  (x[ 8]), .b  (y[ 7]),                                                      .sum (u[ 7]), .carry (v[ 7]));
Half_Adder           hax9  ( .a  (x[ 9]), .b  (y[ 8]),                                                      .sum (u[ 8]), .carry (v[ 8]));
Half_Adder           hax10 ( .a  (x[10]), .b  (y[ 9]),                                                      .sum (u[ 9]), .carry (v[ 9]));
Half_Adder           hax11 ( .a  (x[11]), .b  (y[10]),                                                      .sum (u[10]), .carry (v[10]));
Half_Adder           hax12 ( .a  (x[12]), .b  (y[11]),                                                      .sum (u[11]), .carry (v[11]));

//----------------------State 4 -------------------

assign product[0] = a0b0;
assign product[1] = s[0];
assign product[2] = x[0];
assign product[3] = u[0];
Half_Adder           hax13 ( .a  (u[ 1]), .b  (v[ 0]),                                                      .sum (product[ 4]), .carry (m[0]));
Full_Adder           fax13 ( .a  (u[ 2]), .b  (v[ 1]), .c  (m[ 0]),                                         .sum (product[ 5]), .carry (m[1]));
Full_Adder           fax14 ( .a  (u[ 3]), .b  (v[ 2]), .c  (m[ 1]),                                         .sum (product[ 6]), .carry (m[2]));
Full_Adder           fax15 ( .a  (u[ 4]), .b  (v[ 3]), .c  (m[ 2]),                                         .sum (product[ 7]), .carry (m[3]));
Full_Adder           fax16 ( .a  (u[ 5]), .b  (v[ 4]), .c  (m[ 3]),                                         .sum (product[ 8]), .carry (m[4]));
Full_Adder           fax17 ( .a  (u[ 6]), .b  (v[ 5]), .c  (m[ 4]),                                         .sum (product[ 9]), .carry (m[5]));
Full_Adder           fax18 ( .a  (u[ 7]), .b  (v[ 6]), .c  (m[ 5]),                                         .sum (product[10]), .carry (m[6]));
Full_Adder           fax19 ( .a  (u[ 8]), .b  (v[ 7]), .c  (m[ 6]),                                         .sum (product[11]), .carry (m[7]));
Full_Adder           fax20 ( .a  (u[ 9]), .b  (v[ 8]), .c  (m[ 7]),                                         .sum (product[12]), .carry (m[8]));

Full_Adder           fax21 ( .a  (u[10]), .b  (v[ 9]), .c  (m[ 8]),                                         .sum (product[13]), .carry (m[9]));

Full_Adder           fax22 ( .a  (u[11]), .b  (v[10]), .c  (m[ 9]),                                         .sum (product[14]), .carry (m[10]));
Full_Adder           fax23 ( .a  (y[12]), .b  (v[11]), .c  (m[10]),                                         .sum (product[15]), .carry (m[11]));

endmodule


`timescale 1 ns / 1 ps

module Full_Adder (
	input         a,
	input         b,
	input         c,
	output wire   sum,
	output wire   carry
);

wire s1;
wire c1;
wire c2;

Half_Adder h1 ( .a (a),  .b (b), .sum (s1),  .carry (c1) );
Half_Adder h2 ( .a (s1), .b (c), .sum (sum), .carry (c2) );

assign carry = c1 | c2;


endmodule


`timescale 1 ns / 1 ps

module Half_Adder (
	input         a,
	input         b,
	output wire   sum,
	output wire   carry
);

assign sum   = a ^ b;
assign carry = a & b;


endmodule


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


