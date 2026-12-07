
`timescale 1 ns / 1 ps

module Image_Line_Buffer_Decoder_6x6 (
	input              clk,
	input              reset,
	input              px_enb,
	input       [7:0]  pixel_data1,
	input       [7:0]  pixel_data2,
	input       [7:0]  pixel_data3,
	input       [7:0]  pixel_data4,
	input       [7:0]  pixel_data5,
	input       [7:0]  pixel_data6,
	output reg         wr_enb,
	output wire [15:0] wr_addr,
	output reg  [7:0]  wr_data
);

parameter K_ADDR_R1 = 256;
parameter K_ADDR_R2 = 512;
parameter K_ADDR_R3 = 768;
parameter K_ADDR_R4 = 1024;
parameter K_ADDR_R5 = 1280;

reg [15:0] addr;
reg [15:0] waddr;
reg        px1;
reg        px2;
reg        px3;
reg        px4;
reg        px5;

assign wr_addr = waddr;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr       <= 'b0;
		waddr      <= 'b0;
		px1        <= 'b0;
		px2        <= 'b0;
		px3        <= 'b0;
		px4        <= 'b0;
		px5        <= 'b0;
		wr_enb     <= 'b0;
		wr_data    <= 'b0;
	end
	else begin

		px1        <= px_enb;
		px2        <= px1;
		px3        <= px2;
		px4        <= px3;
		px5        <= px4;

		if (px_enb == 1'b1) begin
			wr_enb  <= 1'b1;
			wr_data <= pixel_data1;
			waddr   <= addr;
		end

	        if (px1 == 1'b1) begin
		        wr_enb  <= 1'b1;
		        wr_data <= pixel_data2;
			waddr   <= addr + K_ADDR_R1;
		end

	        if (px2 == 1'b1) begin
		        wr_enb  <= 1'b1;
		        wr_data <= pixel_data3;
			waddr   <= addr + K_ADDR_R2;
		end 

	        if (px3 == 1'b1) begin
		        wr_enb  <= 1'b1;
		        wr_data <= pixel_data4;
			waddr   <= addr + K_ADDR_R3;
		end 	

	        if (px4 == 1'b1) begin
		        wr_enb  <= 1'b1;
		        wr_data <= pixel_data5;
			waddr   <= addr + K_ADDR_R4;
		end 	

	        if (px5 == 1'b1) begin
		        wr_enb  <= 1'b1;
		        wr_data <= pixel_data6;
			waddr   <= addr + K_ADDR_R5;
			addr    <= addr + 1'b1;
		end 	

	end
end


endmodule

