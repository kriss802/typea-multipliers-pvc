
`timescale 1 ns / 1 ps

module Binarized_CNN_ECG_Classifier (
	input              clk,
	input              reset,
	input              start,
	input       [7:0]  image_data,
	output wire [15:0] rd_addr,
	output wire [24:0] write_sobel,
	output wire [22:0] write_128,
	output wire [20:0] write_64,
	output wire [18:0] write_32,
	output wire [16:0] write_16,
	output wire [14:0] write_8,
	output wire        na_done,
	output wire        normal_Abnormal
);

wire        sobel_wr_enb;
wire [15:0] sobel_wr_addr;
wire  [7:0] sobel_wr_data;

wire        wr_enb_bcomp_128;
wire [13:0] wr_addr_bcomp_128;
wire  [7:0] wr_data_bcomp_128;
wire [15:0] rd_addr_bcomp_128;
wire  [7:0] rd_data_bcomp_128;

wire        wr_enb_bcomp_64;
wire [11:0] wr_addr_bcomp_64;
wire  [7:0] wr_data_bcomp_64;
wire [13:0] rd_addr_bcomp_64;
wire  [7:0] rd_data_bcomp_64;

wire        wr_enb_bcomp_32;
wire  [9:0] wr_addr_bcomp_32;
wire  [7:0] wr_data_bcomp_32;
wire [11:0] rd_addr_bcomp_32;
wire  [7:0] rd_data_bcomp_32;

wire        wr_enb_bcomp_16;
wire  [7:0] wr_addr_bcomp_16;
wire  [7:0] wr_data_bcomp_16;
wire  [9:0] rd_addr_bcomp_16;
wire  [7:0] rd_data_bcomp_16;

wire  [7:0] rd_addr_bcomp_8;
wire  [7:0] rd_data_bcomp_8;

wire        dense_data;
wire  [1:0] dense_out;
wire        dense_enb;

wire        done256;
wire        done128;
wire        done64;
wire        done32;
wire        done16;
wire        done8;
wire        enb;

Sobel_Binary_Conversion Sbcx1 (
	.clk            (clk),
	.reset          (reset),
	.start          (start),
	.image_data     (image_data),
	.rd_addr        (rd_addr),
	.wr_addr        (sobel_wr_addr),
	.wr_data        (sobel_wr_data),
	.wr_enb         (sobel_wr_enb),
	.done           (done256)
);

assign write_sobel[24:9] = sobel_wr_addr;
assign write_sobel[8:1]  = sobel_wr_data;
assign write_sobel[0]    = sobel_wr_enb;

Memory_65536x8 mb1 (
	.clk            (clk),
	.wr_enb         (sobel_wr_enb),
	.wr_addr        (sobel_wr_addr),
	.wr_data        (sobel_wr_data),
	.rd_addr        (rd_addr_bcomp_128),
	.rd_data        (rd_data_bcomp_128)
);

//-----------------------------------------------------------------------

bComp_Maxpool_128 bcomp_x128 (
	.clk            (clk),
	.reset          (reset),
	.start          (done256),
	.rd_data        (rd_data_bcomp_128),
	.wr_enb         (wr_enb_bcomp_128),
	.wr_addr        (wr_addr_bcomp_128),
	.wr_data        (wr_data_bcomp_128),
        .rd_addr        (rd_addr_bcomp_128),
	.done           (done128)
);

assign write_128[22:9] = wr_addr_bcomp_128;
assign write_128[8:1]  = wr_data_bcomp_128;
assign write_128[0]    = wr_enb_bcomp_128;

Memory_16384x8 mb2 (
	.clk            (clk),
	.wr_enb         (wr_enb_bcomp_128),
	.wr_addr        (wr_addr_bcomp_128),
	.wr_data        (wr_data_bcomp_128),
	.rd_addr        (rd_addr_bcomp_64),
	.rd_data        (rd_data_bcomp_64)
);

//-----------------------------------------------------------------------

bComp_Maxpool_64 bcomp_x64 (
	.clk            (clk),
	.reset          (reset),
	.start          (done128),
	.rd_data        (rd_data_bcomp_64),
	.wr_enb         (wr_enb_bcomp_64),
	.wr_addr        (wr_addr_bcomp_64),
	.wr_data        (wr_data_bcomp_64),
        .rd_addr        (rd_addr_bcomp_64),
	.done           (done64)
);

assign write_64[20:9] = wr_addr_bcomp_64;
assign write_64[8:1]  = wr_data_bcomp_64;
assign write_64[0]    = wr_enb_bcomp_64;

Memory_4096x8 mb3 (
	.clk            (clk),
	.wr_enb         (wr_enb_bcomp_64),
	.wr_addr        (wr_addr_bcomp_64),
	.wr_data        (wr_data_bcomp_64),
	.rd_addr        (rd_addr_bcomp_32),
	.rd_data        (rd_data_bcomp_32)
);

//-----------------------------------------------------------------------

bComp_Maxpool_32 bcomp_x32 (
	.clk            (clk),
	.reset          (reset),
	.start          (done64),
	.rd_data        (rd_data_bcomp_32),
	.wr_enb         (wr_enb_bcomp_32),
	.wr_addr        (wr_addr_bcomp_32),
	.wr_data        (wr_data_bcomp_32),
        .rd_addr        (rd_addr_bcomp_32),
	.done           (done32)
);

assign write_32[18:9] = wr_addr_bcomp_32;
assign write_32[8:1]  = wr_data_bcomp_32;
assign write_32[0]    = wr_enb_bcomp_32;

Memory_1024x8 mb4 (
	.clk            (clk),
	.wr_enb         (wr_enb_bcomp_32),
	.wr_addr        (wr_addr_bcomp_32),
	.wr_data        (wr_data_bcomp_32),
	.rd_addr        (rd_addr_bcomp_16),
	.rd_data        (rd_data_bcomp_16)
);

//-----------------------------------------------------------------------

bComp_Maxpool_16 bcomp_x16 (
	.clk            (clk),
	.reset          (reset),
	.start          (done32),
	.rd_data        (rd_data_bcomp_16),
	.wr_enb         (wr_enb_bcomp_16),
	.wr_addr        (wr_addr_bcomp_16),
	.wr_data        (wr_data_bcomp_16),
        .rd_addr        (rd_addr_bcomp_16),
	.done           (done16)
);

assign write_16[16:9] = wr_addr_bcomp_16;
assign write_16[8:1]  = wr_data_bcomp_16;
assign write_16[0]    = wr_enb_bcomp_16;

Memory_256x8 mb5 (
	.clk            (clk),
	.wr_enb         (wr_enb_bcomp_16),
	.wr_addr        (wr_addr_bcomp_16),
	.wr_data        (wr_data_bcomp_16),
	.rd_addr        (rd_addr_bcomp_8),
	.rd_data        (rd_data_bcomp_8)
);

//-----------------------------------------------------------------------

bComp_Maxpool_8 bcomp_x8 (
	.clk            (clk),
	.reset          (reset),
	.start          (done16),
	.rd_data        (rd_data_bcomp_8),
	.wr_enb         (write_8[0]),
	.wr_addr        (write_8[14:9]),
	.wr_data        (write_8[8:1]),
        .rd_addr        (rd_addr_bcomp_8),
	.dense_enb      (dense_enb),
	.dense_data     (dense_data),
	.done           (done8)
);

Dense_1_bTanH denx1 (
	.clk            (clk),
	.reset          (reset),
        .dense_enb      (dense_enb),
        .dense_data     (dense_data),
        .dense_out      (dense_out),
	.enb            (enb)
);

Dense_2_Sigmoid denx2 (
	.clk              (clk),
	.reset            (reset),
        .dense_enb        (enb),
        .dense_data       (dense_out),
	.na_done          (na_done),
	.normal_Abnormal  (normal_Abnormal)
);



endmodule

