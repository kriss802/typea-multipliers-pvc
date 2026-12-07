
`timescale 1 ns / 1 ps

module bComp_Maxpool_8 (
	input              clk,
	input              reset,
	input              start,
	input        [7:0] rd_data,
	output wire        wr_enb,
	output wire  [5:0] wr_addr,
	output wire  [7:0] wr_data,
        output wire  [7:0] rd_addr,
	output wire        dense_enb,
	output wire        dense_data,
	output wire        done
);

wire       px_enb;
wire [7:0] pixel_data1;
wire [7:0] pixel_data2;
wire [7:0] pixel_data3;
wire [7:0] pixel_data4;
wire       hsync;
wire       vsync;
wire       mx_enb;
wire [7:0] mx_data1;
wire [7:0] mx_data2;

Image_Line_Buffer_4x4_8 Ilbx1 (
	.clk              (clk),
	.reset            (reset),
	.start            (start),
	.image_data       (rd_data),
	.rd_addr          (rd_addr),
	.px_enb           (px_enb),
	.pixel_data1      (pixel_data1),
	.pixel_data2      (pixel_data2),
	.pixel_data3      (pixel_data3),
	.pixel_data4      (pixel_data4),
	.hsync            (hsync),
	.vsync            (vsync),
	.done             (done)
);

Maxpool_4x4 mx8 (
	.clk              (clk),
	.reset            (reset),
	.px_enb           (px_enb),
	.pixel_data1      (pixel_data1),
	.pixel_data2      (pixel_data2),
	.pixel_data3      (pixel_data3),
	.pixel_data4      (pixel_data4),
	.mx_enb           (mx_enb),
	.mx_data1         (mx_data1),
	.mx_data2         (mx_data2)
);

line_buff_dec_bcomp_maxpool_x4_8 lbuff_x8 (
	.clk              (clk),
	.reset            (reset),
	.px_enb           (mx_enb),
	.pixel_data1      (mx_data1),
	.pixel_data2      (mx_data2),
	.wr_enb           (wr_enb),
	.wr_addr          (wr_addr),
	.wr_data          (wr_data),
	.dense_enb        (dense_enb),
	.dense_data       (dense_data)
);

endmodule





