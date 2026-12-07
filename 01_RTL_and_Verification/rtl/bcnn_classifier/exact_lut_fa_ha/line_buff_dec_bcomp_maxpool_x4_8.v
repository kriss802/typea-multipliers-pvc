
`timescale 1 ns / 1 ps

module line_buff_dec_bcomp_maxpool_x4_8 (
	input              clk,
	input              reset,
	input              px_enb,
	input       [7:0]  pixel_data1,
	input       [7:0]  pixel_data2,
	output wire        wr_enb,
	output wire  [5:0] wr_addr,
	output reg   [7:0] wr_data,
	output reg         dense_enb,
	output reg         dense_data
);

parameter K_ADDR_R1 = 8;

reg  [5:0] addr;
reg  [5:0] waddr;
reg        px1;
integer    cnt;
reg        flag;
reg        w1;
reg        w2;
reg        wr_fe;
reg        wr_enable;
integer    wr_cnt;

assign wr_addr = waddr;
assign wr_enb  = wr_enable;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr       <= 'b0;
		waddr      <= 'b0;
		px1        <= 'b0;
		wr_enable  <= 'b0;
		wr_data    <= 'b0;
		cnt        <=   0;
		flag       <= 'b0;
		w1         <= 'b0;
		w2         <= 'b0;
		wr_fe      <= 'b0;
		wr_cnt     <=   0;
		dense_enb  <= 'b0;
		dense_data <= 'b0;
	end
	else begin


		wr_enable  <= 1'b0;
		dense_enb  <= 1'b0;

		w1         <= wr_enable;
		w2         <= w1;
		wr_fe      <= (~w1) & w2;

		px1        <= px_enb;

		if (px_enb == 1'b1) begin
			dense_enb  <= 1'b1;
			wr_enable  <= 1'b1;
			wr_data    <= pixel_data1;
			if (pixel_data1 == 8'hEF) begin
				dense_data  <= 1'b1;
			end
			else begin 
				dense_data <= 1'b0;
			end				
			waddr      <= addr;
		end

	        if (px1 == 1'b1) begin
			dense_enb  <= 1'b1;
		        wr_enable  <= 1'b1;
			wr_data    <= pixel_data2;
			if (pixel_data2 == 8'hEF) begin
				dense_data  <= 1'b1;
			end
			else begin 
				dense_data <= 1'b0;
			end				
			waddr      <= addr + K_ADDR_R1;
			addr       <= addr + 1'b1;
		end

		if (wr_fe == 1'b1) begin
			if (wr_cnt < K_ADDR_R1-1) begin
				wr_cnt <= wr_cnt + 1;
			end
			else begin 
				wr_cnt <= 0;
			        addr   <= addr + K_ADDR_R1;
			end
		end


	end
end


endmodule







