
`timescale 1 ns / 1 ps

module Maxpool_6x6 (
	input             clk,
	input             reset,
	input             px_enb,
	input       [7:0] pixel_data1,
	input       [7:0] pixel_data2,
	input       [7:0] pixel_data3,
	input       [7:0] pixel_data4,
	input       [7:0] pixel_data5,
	input       [7:0] pixel_data6,
	output reg        mx_enb,
	output reg  [7:0] mx_data1,
	output reg  [7:0] mx_data2,
	output reg  [7:0] mx_data3
);

reg  [1:0] px_cnt;
reg  [7:0] x_reg0;
reg  [7:0] x_reg1;
reg  [7:0] x_reg2;
reg  [7:0] x_reg3;
reg  [7:0] x_reg4;
reg  [7:0] x_reg5;
wire [7:0] max01;
wire [7:0] max11;
wire [7:0] max21;
wire [7:0] max02;
wire [7:0] max12;
wire [7:0] max22;
wire [7:0] max_val0;
wire [7:0] max_val1;
wire [7:0] max_val2;

assign max01    = (x_reg0 > x_reg1)? x_reg0 : x_reg1;
assign max02    = (pixel_data1 > pixel_data2)? pixel_data1 : pixel_data2;
assign max_val0 = (max01 > max02)? max01 : max02;

assign max11    = (x_reg2 > x_reg3)? x_reg2 : x_reg3;
assign max12    = (pixel_data3 > pixel_data4)? pixel_data3 : pixel_data4;
assign max_val1 = (max11 > max12)? max11 : max12;

assign max21    = (x_reg4 > x_reg5)? x_reg4 : x_reg5;
assign max22    = (pixel_data5 > pixel_data6)? pixel_data5 : pixel_data6;
assign max_val2 = (max21 > max22)? max21 : max22;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		px_cnt     <= 'b0;
		x_reg0     <= 'b0;
		x_reg1     <= 'b0;
		x_reg2     <= 'b0;
		x_reg3     <= 'b0;
		x_reg4     <= 'b0;
		x_reg5     <= 'b0;
		mx_enb     <= 'b0;
		mx_data1   <= 'b0;
		mx_data2   <= 'b0;
		mx_data3   <= 'b0;
	end
	else begin

		mx_enb   <= 1'b0;

		if (px_enb == 1'b1) begin
			if (px_cnt == 2'b00) begin
				px_cnt    <= 2'b01;
				x_reg0    <= pixel_data1;
				x_reg1    <= pixel_data2;
				x_reg2    <= pixel_data3;
				x_reg3    <= pixel_data4;
				x_reg4    <= pixel_data5;
				x_reg5    <= pixel_data6;
			end
			else if (px_cnt == 2'b01) begin
				mx_enb    <= 1'b1;
				mx_data1  <= max_val0;   // 0 
				mx_data2  <= max_val1;   // 128
				mx_data3  <= max_val2;   // 256
				px_cnt    <= 2'b00;
			end
		end
	end
end

endmodule

