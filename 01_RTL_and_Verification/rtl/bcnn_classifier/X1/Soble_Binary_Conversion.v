
`timescale 1 ns / 1 ps

module Sobel_Binary_Conversion (
	input              clk,
	input              reset,
	input              start,
	input       [7:0]  image_data,
	output wire [15:0] rd_addr,
	output wire [15:0] wr_addr,
	output wire [7:0]  wr_data,
	output wire        wr_enb,
	output wire        done
);

parameter [7:0] K_TH = 250 ;

wire        px_enb;
wire  [7:0] pixel_data1;
wire  [7:0] pixel_data2;
wire  [7:0] pixel_data3;
wire        hsync;
wire        vsync;
wire        se_enb;
wire  [7:0] p0;
wire  [7:0] p1;
wire  [7:0] p2;
wire  [7:0] p3;
wire  [7:0] p4;
wire  [7:0] p5;
wire  [7:0] p6;
wire  [7:0] p7;
wire  [7:0] p8;
wire  [7:0] Edge_Data;
wire  [7:0] Edge_samp1;
wire  [7:0] Edge_samp2;
wire  [7:0] Edge_samp3;
wire  [7:0] Edge_samp4;
wire  [7:0] Edge_samp5;
wire  [7:0] Edge_samp6;
wire  [7:0] avg;

assign avg = (Edge_samp1 + Edge_samp2 + Edge_samp3 + Edge_samp4 )/4; // & Edge_samp5;

DFF_8bit DFF1 ( .clk (clk), .reset (reset), .data_in (Edge_Data ), .data_out (Edge_samp1) );
DFF_8bit DFF2 ( .clk (clk), .reset (reset), .data_in (Edge_samp1), .data_out (Edge_samp2) );
DFF_8bit DFF3 ( .clk (clk), .reset (reset), .data_in (Edge_samp2), .data_out (Edge_samp3) );
DFF_8bit DFF4 ( .clk (clk), .reset (reset), .data_in (Edge_samp3), .data_out (Edge_samp4) );
DFF_8bit DFF5 ( .clk (clk), .reset (reset), .data_in (Edge_samp4), .data_out (Edge_samp5) );
DFF_8bit DFF6 ( .clk (clk), .reset (reset), .data_in (Edge_samp5), .data_out (Edge_samp6) );

Image_Line_Buffer_3x3 ILB1 (
	.clk               (clk),
	.reset             (reset),
	.start             (start),
	.image_data        (image_data),
	.rd_addr           (rd_addr),
	.px_enb            (px_enb),
	.pixel_data1       (pixel_data1),
	.pixel_data2       (pixel_data2),
	.pixel_data3       (pixel_data3),
	.hsync             (hsync),
	.vsync             (vsync),
	.done              (     )
);

Image_Convolution IC1 (
	.clk               (clk),
	.reset             (reset),
	.hsync             (hsync),
	.px_enb            (px_enb),
	.pixel_data1       (pixel_data1),
	.pixel_data2       (pixel_data2),
	.pixel_data3       (pixel_data3),
	.se_enb            (se_enb),
	.p0                (p0),
	.p1                (p1),
	.p2                (p2),
	.p3                (p3),
	.p4                (p4),
	.p5                (p5),
	.p6                (p6),
	.p7                (p7),
	.p8                (p8)
);

Sobel_Hardware_machine SHM1 (
	.p0                (p0),
	.p1                (p1),
	.p2                (p2),
	.p3                (p3),
	.p4                (p4),
	.p5                (p5),
	.p6                (p6),
	.p7                (p7),
	.p8                (p8),
	.Threshold         (K_TH),
	.Edge_Data         (Edge_Data)
);

Image_Recorder IR1 (
	.clk               (clk),
	.reset             (reset),
	.vsync             (vsync),
	.data_enb          (se_enb),
	.image_data        (avg),
	.wr_addr           (wr_addr),
	.wr_data           (wr_data),
	.wr_enb            (wr_enb),
	.done              (done)
);


endmodule


