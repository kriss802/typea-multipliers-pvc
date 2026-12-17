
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

module Optimized_LUT_Apx_Comp_Multiplier (
	input              clk,
	input              reset,
	input        [7:0] d_a,
	input        [7:0] d_b,
	output wire [15:0] product_s
);

wire  [9:0] l;
wire [17:0] s;
wire [17:0] c;
wire [11:0] m;
wire [12:0] x;
wire [12:0] y;
wire [12:0] n;
wire        a0b0;
wire        a4b0;
wire        a7b3;
wire        a7b7;
wire [15:0] product;


D_FF dffx1 ( .clk (clk), .reset (reset), .data_in (product), .data_out (product_s));


Type_A_HA         thx1  ( .a0 (d_a[0]), .a1 (d_a[1]),                             .b1 (d_b[1]), .b0 (d_b[0]),                                                        .sum (s[ 0]), .carry (c[ 0]) );
Type_A_FA         tfx1  ( .a0 (d_a[0]), .a1 (d_a[1]), .a2 (d_a[2]),               .b2 (d_b[2]), .b1 (d_b[1]), .b0 (d_b[0]),                                          .sum (s[ 1]), .carry (c[ 1]) );
Type_A_Compressor tcx1  ( .a0 (d_a[0]), .a1 (d_a[1]), .a2 (d_a[2]), .a3 (d_a[3]), .b3 (d_b[3]), .b2 (d_b[2]), .b1 (d_b[1]), .b0 (d_b[0]), .cin (1'b0), .cout (l[0]), .sum (s[ 2]), .carry (c[ 2]) );
Type_A_Compressor tcx2  ( .a0 (d_a[0]), .a1 (d_a[1]), .a2 (d_a[2]), .a3 (d_a[3]), .b3 (d_b[4]), .b2 (d_b[3]), .b1 (d_b[2]), .b0 (d_b[1]), .cin (l[0]), .cout (l[1]), .sum (s[ 3]), .carry (c[ 3]) );
Type_A_Compressor tcx3  ( .a0 (d_a[0]), .a1 (d_a[1]), .a2 (d_a[2]), .a3 (d_a[3]), .b3 (d_b[5]), .b2 (d_b[4]), .b1 (d_b[3]), .b0 (d_b[2]), .cin (l[1]), .cout (l[2]), .sum (s[ 4]), .carry (c[ 4]) );
Type_A_Compressor tcx4  ( .a0 (d_a[0]), .a1 (d_a[1]), .a2 (d_a[2]), .a3 (d_a[3]), .b3 (d_b[6]), .b2 (d_b[5]), .b1 (d_b[4]), .b0 (d_b[3]), .cin (l[2]), .cout (l[3]), .sum (s[ 5]), .carry (c[ 5]) );
Type_A_Compressor tcx5  ( .a0 (d_a[0]), .a1 (d_a[1]), .a2 (d_a[2]), .a3 (d_a[3]), .b3 (d_b[7]), .b2 (d_b[6]), .b1 (d_b[5]), .b0 (d_b[4]), .cin (l[3]), .cout (l[4]), .sum (s[ 6]), .carry (c[ 6]) );
Type_A_Compressor tcx6  ( .a0 (d_a[1]), .a1 (d_a[2]), .a2 (d_a[3]), .a3 (d_a[4]), .b3 (d_b[7]), .b2 (d_b[6]), .b1 (d_b[5]), .b0 (d_b[4]), .cin (l[4]), .cout (l[5]), .sum (s[ 7]), .carry (c[ 7]) );
Type_A_Compressor tcx7  ( .a0 (d_a[2]), .a1 (d_a[3]), .a2 (d_a[4]), .a3 (d_a[5]), .b3 (d_b[7]), .b2 (d_b[6]), .b1 (d_b[5]), .b0 (d_b[4]), .cin (l[5]), .cout (l[6]), .sum (s[ 8]), .carry (c[ 8]) );
Type_A_Compressor tcx8  ( .a0 (d_a[3]), .a1 (d_a[4]), .a2 (d_a[5]), .a3 (d_a[6]), .b3 (d_b[7]), .b2 (d_b[6]), .b1 (d_b[5]), .b0 (d_b[4]), .cin (l[6]), .cout (l[7]), .sum (s[ 9]), .carry (c[ 9]) );
Type_A_Compressor tcx9  ( .a0 (d_a[4]), .a1 (d_a[5]), .a2 (d_a[6]), .a3 (d_a[7]), .b3 (d_b[7]), .b2 (d_b[6]), .b1 (d_b[5]), .b0 (d_b[4]), .cin (l[7]), .cout (l[8]), .sum (s[10]), .carry (c[10]) );
Type_A_FA         tfx2  ( .a0 (d_a[5]), .a1 (d_a[6]), .a2 (d_a[7]),               .b2 (d_b[7]), .b1 (d_b[6]), .b0 (d_b[5]),                                          .sum (s[11]), .carry (c[11]) );
Type_A_HA         thx2  ( .a0 (d_a[6]), .a1 (d_a[7]),                             .b1 (d_b[7]), .b0 (d_b[6]),                                                        .sum (s[12]), .carry (c[12]) );

Type_A_HA         thx3  ( .a0 (d_a[4]), .a1 (d_a[5]),                             .b1 (d_b[1]), .b0 (d_b[0]),                                                        .sum (s[13]), .carry (c[13]) );
Type_A_FA         tfx3  ( .a0 (d_a[4]), .a1 (d_a[5]), .a2 (d_a[6]),               .b2 (d_b[2]), .b1 (d_b[1]), .b0 (d_b[0]),                                          .sum (s[14]), .carry (c[14]) );
Type_A_Compressor tcx10 ( .a0 (d_a[4]), .a1 (d_a[5]), .a2 (d_a[6]), .a3 (d_a[7]), .b3 (d_b[3]), .b2 (d_b[2]), .b1 (d_b[1]), .b0 (d_b[0]), .cin (1'b0), .cout (l[9]), .sum (s[15]), .carry (c[15]) );
Type_A_FA         tfx4  ( .a0 (d_a[5]), .a1 (d_a[6]), .a2 (d_a[7]),               .b2 (d_b[3]), .b1 (d_b[2]), .b0 (d_b[1]),                                          .sum (s[16]), .carry (c[16]) );
Type_A_HA         thx4  ( .a0 (d_a[6]), .a1 (d_a[7]),                             .b1 (d_b[3]), .b0 (d_b[2]),                                                        .sum (s[17]), .carry (c[17]) );

//------------- Stage 1----------------------

assign a0b0 = d_a[0] & d_b[0];
assign a4b0 = d_a[4] & d_b[0];
assign a7b3 = d_a[7] & d_b[3];
assign a7b7 = d_a[7] & d_b[7];

Half_Adder           hax1 ( .a  (s[ 1]), .b  (c[ 0]),                                                      .sum (x[ 0]), .carry (y[ 0]));
Half_Adder           hax2 ( .a  (s[ 2]), .b  (c[ 1]),                                                      .sum (x[ 1]), .carry (y[ 1]));
Full_Adder           fax1 ( .a  (s[ 3]), .b  (c[ 2]), .c  ( a4b0),                                         .sum (x[ 2]), .carry (y[ 2]));
Full_Adder           fax2 ( .a  (s[ 4]), .b  (c[ 3]), .c  (s[13]),                                         .sum (x[ 3]), .carry (y[ 3]));
Exact_4_2_Compressor exx1 ( .x1 (s[ 5]), .x2 (c[ 4]), .x3 (s[14]), .x4 (c[13]), .Tin (1'b0), .Tout (m[0]), .S   (x[ 4]), .C     (y[ 4]));
Exact_4_2_Compressor exx2 ( .x1 (s[ 6]), .x2 (c[ 5]), .x3 (s[15]), .x4 (c[14]), .Tin (m[0]), .Tout (m[1]), .S   (x[ 5]), .C     (y[ 5]));
Exact_4_2_Compressor exx3 ( .x1 (s[ 7]), .x2 (c[ 6]), .x3 (s[16]), .x4 (c[15]), .Tin (m[1]), .Tout (m[2]), .S   (x[ 6]), .C     (y[ 6]));
Exact_4_2_Compressor exx4 ( .x1 (s[ 8]), .x2 (c[ 7]), .x3 (s[17]), .x4 (c[16]), .Tin (m[2]), .Tout (m[3]), .S   (x[ 7]), .C     (y[ 7]));
Exact_4_2_Compressor exx5 ( .x1 (s[ 9]), .x2 (c[ 8]), .x3 ( a7b3), .x4 (c[17]), .Tin (m[3]), .Tout (m[4]), .S   (x[ 8]), .C     (y[ 8]));
Full_Adder           fax3 ( .a  (s[10]), .b  (c[ 9]), .c  ( m[4]),                                         .sum (x[ 9]), .carry (y[ 9]));
Full_Adder           fax4 ( .a  (s[11]), .b  (c[10]), .c  ( l[8]),                                         .sum (x[10]), .carry (y[10]));
Half_Adder           hax3 ( .a  (s[12]), .b  (c[11]),                                                      .sum (x[11]), .carry (y[11]));
Half_Adder           hax4 ( .a  ( a7b7), .b  (c[12]),                                                      .sum (x[12]), .carry (y[12]));

//------------- Stage 2----------------------

assign product[0] = a0b0;
assign product[1] = s[0];
assign product[2] = x[0];

Half_Adder           hax5  ( .a  (x[ 1]), .b  (y[ 0]),                                                         .sum (product[ 3]), .carry (n[ 0]));
Full_Adder           fax5  ( .a  (x[ 2]), .b  (y[ 1]), .c  ( n[ 0]),                                           .sum (product[ 4]), .carry (n[ 1]));
Full_Adder           fax6  ( .a  (x[ 3]), .b  (y[ 2]), .c  ( n[ 1]),                                           .sum (product[ 5]), .carry (n[ 2]));
Full_Adder           fax7  ( .a  (x[ 4]), .b  (y[ 3]), .c  ( n[ 2]),                                           .sum (product[ 6]), .carry (n[ 3]));
Full_Adder           fax8  ( .a  (x[ 5]), .b  (y[ 4]), .c  ( n[ 3]),                                           .sum (product[ 7]), .carry (n[ 4]));
Exact_4_2_Compressor exx6  ( .x1 (x[ 6]), .x2 (y[ 5]), .x3 ( n[ 4]), .x4 (l[9 ]), .Tin (1'b0), .Tout (m[5 ] ), .S   (product[ 8]), .C     (n[ 5]));
Exact_4_2_Compressor exx7  ( .x1 (x[ 7]), .x2 (y[ 6]), .x3 ( n[ 5]), .x4 (m[5 ]), .Tin (1'b0), .Tout (m[6 ] ), .S   (product[ 9]), .C     (n[ 6]));
Exact_4_2_Compressor exx8  ( .x1 (x[ 8]), .x2 (y[ 7]), .x3 ( n[ 6]), .x4 (m[6 ]), .Tin (1'b0), .Tout (m[7 ] ), .S   (product[10]), .C     (n[ 7]));
Exact_4_2_Compressor exx9  ( .x1 (x[ 9]), .x2 (y[ 8]), .x3 ( n[ 7]), .x4 (m[7 ]), .Tin (1'b0), .Tout (m[8 ] ), .S   (product[11]), .C     (n[ 8]));
Exact_4_2_Compressor exx10 ( .x1 (x[10]), .x2 (y[ 9]), .x3 ( n[ 8]), .x4 (m[8 ]), .Tin (1'b0), .Tout (m[9 ] ), .S   (product[12]), .C     (n[ 9]));
Exact_4_2_Compressor exx11 ( .x1 (x[11]), .x2 (y[10]), .x3 ( n[ 9]), .x4 (m[9 ]), .Tin (1'b0), .Tout (m[10] ), .S   (product[13]), .C     (n[10]));
Exact_4_2_Compressor exx12 ( .x1 (x[12]), .x2 (y[11]), .x3 ( n[10]), .x4 (m[10]), .Tin (1'b0), .Tout (m[11] ), .S   (product[14]), .C     (n[11]));
Full_Adder           fax9  ( .a  (y[12]), .b  (n[11]), .c  ( m[11]),                                           .sum (product[15]), .carry (n[12]));

endmodule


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


