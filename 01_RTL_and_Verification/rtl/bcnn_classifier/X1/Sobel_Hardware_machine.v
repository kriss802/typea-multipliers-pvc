
`timescale 1 ns / 1 ps

module Sobel_Hardware_machine (
	input       [7:0]  p0,
	input       [7:0]  p1,
	input       [7:0]  p2,
	input       [7:0]  p3,
	input       [7:0]  p4,
	input       [7:0]  p5,
	input       [7:0]  p6,
	input       [7:0]  p7,
	input       [7:0]  p8,
	input       [7:0]  Threshold,
	output wire [7:0]  Edge_Data
);

parameter [7:0] KERNEL_dx1 =  3;
parameter [7:0] KERNEL_dx2 =  10;
parameter [7:0] KERNEL_dx3 =  3;

parameter [7:0] KERNEL_dx4 =  0;
parameter [7:0] KERNEL_dx5 =  0;
parameter [7:0] KERNEL_dx6 =  0;

parameter [7:0] KERNEL_dx7 = -3;
parameter [7:0] KERNEL_dx8 = -10;
parameter [7:0] KERNEL_dx9 = -3;

wire  [7:0] ps0;
wire  [7:0] ps1;
wire  [7:0] ps2;
wire  [7:0] ps3;
wire  [7:0] ps5;
wire  [7:0] ps6;
wire  [7:0] ps7;
wire  [7:0] ps8;
wire  [7:0] a0;
wire  [7:0] a1;
wire  [7:0] a2;
wire  [7:0] a3;
wire  [7:0] r9;
wire  [7:0] r10;
wire  [7:0] r11;
wire  [7:0] r12;
wire  [7:0] g1;
wire  [7:0] g2;
wire  [7:0] g3;
wire  [7:0] g4;
wire        c2;
wire        c6;
wire        c3;
wire        c4;
wire  [7:0] f14;
wire  [7:0] f13;
wire  [7:0] t0;
wire  [7:0] t1;
wire        x;
wire [15:0] kx_d1;
wire [15:0] kx_d2;
wire [15:0] kx_d3;
wire [15:0] kx_d4;
wire [15:0] kx_d5;
wire [15:0] kx_d6;
wire [15:0] kx_d7;
wire [15:0] kx_d8;
wire [15:0] kx_d9;

Optimized_LUT_Apx_Comp_Multiplier extx1 ( .d_a (p0), .d_b (KERNEL_dx1), .product (kx_d1) ); 
Optimized_LUT_Apx_Comp_Multiplier extx2 ( .d_a (p1), .d_b (KERNEL_dx2), .product (kx_d2) ); 
Optimized_LUT_Apx_Comp_Multiplier extx3 ( .d_a (p2), .d_b (KERNEL_dx3), .product (kx_d3) ); 

Optimized_LUT_Apx_Comp_Multiplier extx4 ( .d_a (p3), .d_b (KERNEL_dx4), .product (kx_d4) ); 
Optimized_LUT_Apx_Comp_Multiplier extx5 ( .d_a (p4), .d_b (KERNEL_dx5), .product (kx_d5) ); 
Optimized_LUT_Apx_Comp_Multiplier extx6 ( .d_a (p5), .d_b (KERNEL_dx6), .product (kx_d6) ); 

Optimized_LUT_Apx_Comp_Multiplier extx7 ( .d_a (p6), .d_b (KERNEL_dx7), .product (kx_d7) ); 
Optimized_LUT_Apx_Comp_Multiplier extx8 ( .d_a (p7), .d_b (KERNEL_dx8), .product (kx_d8) ); 
Optimized_LUT_Apx_Comp_Multiplier extx9 ( .d_a (p8), .d_b (KERNEL_dx9), .product (kx_d9) ); 

Shifter_2Bit s1 ( .a (kx_d1[15:8]), .y (ps0) );
Shifter_1Bit s2 ( .a (kx_d2[15:8]), .y (ps1) );
Shifter_2Bit s3 ( .a (kx_d3[15:8]), .y (ps2) );
Shifter_1Bit s4 ( .a (kx_d4[15:8]), .y (ps3) );
Shifter_1Bit s5 ( .a (kx_d5[15:8]), .y (ps5) );
Shifter_2Bit s6 ( .a (kx_d6[15:8]), .y (ps6) );
Shifter_1Bit s7 ( .a (kx_d7[15:8]), .y (ps7) );
Shifter_2Bit s8 ( .a (kx_d8[15:8]), .y (ps8) );

RCA_8_Bit rca1 ( .a (ps7), .b (ps5), .sum (a0) );
RCA_8_Bit rca2 ( .a (ps0), .b (ps1), .sum (a1) );
RCA_8_Bit rca3 ( .a (ps3), .b (ps6), .sum (a2) );
RCA_8_Bit rca4 ( .a (ps1), .b (ps2), .sum (a3) );

RCA_8_Bit rca5 ( .a (a0 ), .b (ps8), .sum (r9 ) );
RCA_8_Bit rca6 ( .a (a1 ), .b (ps3), .sum (r10) );
RCA_8_Bit rca7 ( .a (a3 ), .b (ps5), .sum (r11) );
RCA_8_Bit rca8 ( .a (a2 ), .b (ps7), .sum (r12) );
 
RBS_8_Bit rbs1 ( .a (r10), .b (r9 ), .diff (g1), .borrow (  ) );
RBS_8_Bit rbs2 ( .a (r11), .b (r12), .diff (g2), .borrow (c2) );
RBS_8_Bit rbs3 ( .a (r11), .b (r12), .diff (g3), .borrow (  ) );
RBS_8_Bit rbs4 ( .a (r10), .b (r9 ), .diff (g4), .borrow (c6) );

Mux_2_1 mx1 ( .a (g2), .b (g3), .sel (c2), .x (f14) );
Mux_2_1 mx2 ( .a (g4), .b (g1), .sel (c6), .x (f13) );

RBS_8_Bit rbs5 ( .a (f14), .b (Threshold), .diff (t0), .borrow (c3) );
RBS_8_Bit rbs6 ( .a (f13), .b (Threshold), .diff (t1), .borrow (c4) );

assign x = c4;
assign Edge_Data = (x == 1'b1)? 8'b0000_0000 : 8'hEF; //t1;

endmodule

