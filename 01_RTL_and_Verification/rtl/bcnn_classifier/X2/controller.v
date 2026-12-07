
`timescale 1 ns / 1 ps

module controller_x (
	input              clk,
	input              reset,
	input              start,
	input              ctrl,
	input       [7:0]  image_data,
	output wire [15:0] rd_addr,
	output wire [7:0]  pixel_data,
	output reg         pixel_enb
);


parameter K_IMG_INPUT = 65536 ;
parameter K_H_SYNC    = 256;

reg [16:0]  addr;
reg         start_latch;
reg         xidf;
integer     hcnt;
integer     cnt3;

assign rd_addr    = addr[15:0];
assign pixel_data = (addr[16]==1'b0)? image_data : 'b0 ;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr          <= 'b0;
		pixel_enb     <= 'b0;
		hcnt          <= 0;
		start_latch   <= 'b0;
		cnt3          <= 0;
		xidf          <= 'b0;
	end
	else begin

		if (start == 1'b1) begin
			start_latch    <= 1'b1;
		end

		if (ctrl == 1'b1) begin
			if (cnt3 < 3) begin
				cnt3 <= cnt3 + 1;
			end
			else begin
				cnt3 <= 0;
			end
		end

		if (start_latch == 1'b1 && ( ((cnt3 == 1) && ctrl == 1'b1) || ctrl == 1'b0) ) begin

			if (hcnt < K_H_SYNC) begin
				hcnt       <= hcnt + 1;
				pixel_enb  <= 1'b1;

				if (addr < K_IMG_INPUT-1) begin
					addr <= addr + 1'b1;
				end
				else begin 
					addr <= 'b0;
					xidf <= 1'b1;
				end
				if ((xidf == 1'b1) && (addr > K_H_SYNC-2)) begin
					start_latch <= 1'b0;
				end
			end
			else begin
				hcnt      <= 0;
				pixel_enb <= 1'b0;
			end
		end
		else begin
			pixel_enb <= 1'b0;
		end
	end
end

endmodule





`timescale 1 ns / 1 ps

module controller (
	input              clk,
	input              reset,
	input              start,
	input              ctrl,
	input       [7:0]  image_data,
	output wire [15:0] rd_addr,
	output wire [7:0]  pixel_data,
	output reg         pixel_enb
);


parameter K_IMG_INPUT = 65536;
parameter K_H_SYNC    = 256;
parameter K_V_SYNC    = 256; 

reg [16:0]  addr;
reg         start_latch;
reg         xidf;
integer     hcnt;
integer     cnt5;

assign rd_addr    = addr[15:0];
assign pixel_data = (addr[16]==1'b0)? image_data : 'b0 ;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr          <= 'b0;
		pixel_enb     <= 'b0;
		hcnt          <=   0;
		start_latch   <= 'b0;
		cnt5          <=   0;
		xidf          <= 'b0;
	end
	else begin

		if (start == 1'b1) begin
			start_latch    <= 1'b1;
		end

		if (ctrl == 1'b1) begin
			if (cnt5 < 5) begin
				cnt5 <= cnt5 + 1;
			end
			else begin
				cnt5 <= 0;
			end
		end

		if (start_latch == 1'b1 && ( ((cnt5 == 1) && ctrl == 1'b1) || ctrl == 1'b0) ) begin

			if (hcnt < K_H_SYNC) begin
				hcnt       <= hcnt + 1;
				pixel_enb  <= 1'b1;

				if (addr < K_IMG_INPUT-1) begin
					addr <= addr + 1'b1;
				end
				else begin
					addr <= 'b0;
					xidf <= 1'b1; 
				end

				if ((xidf == 1'b1) && (addr > K_H_SYNC-2) ) begin
					start_latch <= 1'b0;
				end
			end
			else begin
				hcnt      <= 0;
				pixel_enb <= 1'b0;
			end
		end
		else begin
			pixel_enb <= 1'b0;
		end
	end
end

endmodule





`timescale 1 ns / 1 ps

module controller_64 (
	input              clk,
	input              reset,
	input              start,
	input              ctrl,
	input       [7:0]  image_data,
	output wire [13:0] rd_addr,
	output wire [7:0]  pixel_data,
	output reg         pixel_enb
);


parameter K_IMG_INPUT = 16384;
parameter K_H_SYNC    = 128;
parameter K_V_SYNC    = 128; 

reg [14:0]  addr;
reg         start_latch;
reg         xidf;
integer     hcnt;
integer     cnt5;

assign rd_addr    = addr[13:0];
assign pixel_data = (addr[14]==1'b0)? image_data : 'b0 ;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr          <= 'b0;
		pixel_enb     <= 'b0;
		hcnt          <=   0;
		start_latch   <= 'b0;
		cnt5          <=   0;
		xidf          <= 'b0;
	end
	else begin

		if (start == 1'b1) begin
			start_latch    <= 1'b1;
		end

		if (ctrl == 1'b1) begin
			if (cnt5 < 5) begin
				cnt5 <= cnt5 + 1;
			end
			else begin
				cnt5 <= 0;
			end
		end

		if (start_latch == 1'b1 && ( ((cnt5 == 1) && ctrl == 1'b1) || ctrl == 1'b0) ) begin

			if (hcnt < K_H_SYNC) begin
				hcnt       <= hcnt + 1;
				pixel_enb  <= 1'b1;

				if (addr < K_IMG_INPUT-1) begin
					addr <= addr + 1'b1;
				end
				else begin
					addr <= 'b0;
					xidf <= 1'b1; 
				end

				if ((xidf == 1'b1) && (addr > K_H_SYNC-2) ) begin
					start_latch <= 1'b0;
				end
			end
			else begin
				hcnt      <= 0;
				pixel_enb <= 1'b0;
			end
		end
		else begin
			pixel_enb <= 1'b0;
		end
	end
end

endmodule








`timescale 1 ns / 1 ps

module controller_32 (
	input              clk,
	input              reset,
	input              start,
	input              ctrl,
	input       [7:0]  image_data,
	output wire [11:0] rd_addr,
	output wire [7:0]  pixel_data,
	output reg         pixel_enb
);


parameter K_IMG_INPUT = 4096;
parameter K_H_SYNC    = 64;
parameter K_V_SYNC    = 64; 

reg [12:0]  addr;
reg         start_latch;
reg         xidf;
integer     hcnt;
integer     cnt5;

assign rd_addr    = addr[11:0];
assign pixel_data = (addr[12]==1'b0)? image_data : 'b0 ;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr          <= 'b0;
		pixel_enb     <= 'b0;
		hcnt          <=   0;
		start_latch   <= 'b0;
		cnt5          <=   0;
		xidf          <= 'b0;
	end
	else begin

		if (start == 1'b1) begin
			start_latch    <= 1'b1;
		end

		if (ctrl == 1'b1) begin
			if (cnt5 < 5) begin
				cnt5 <= cnt5 + 1;
			end
			else begin
				cnt5 <= 0;
			end
		end

		if (start_latch == 1'b1 && ( ((cnt5 == 1) && ctrl == 1'b1) || ctrl == 1'b0) ) begin

			if (hcnt < K_H_SYNC) begin
				hcnt       <= hcnt + 1;
				pixel_enb  <= 1'b1;

				if (addr < K_IMG_INPUT-1) begin
					addr <= addr + 1'b1;
				end
				else begin
					addr <= 'b0;
					xidf <= 1'b1; 
				end

				if ((xidf == 1'b1) && (addr > K_H_SYNC-2) ) begin
					start_latch <= 1'b0;
				end
			end
			else begin
				hcnt      <= 0;
				pixel_enb <= 1'b0;
			end
		end
		else begin
			pixel_enb <= 1'b0;
		end
	end
end

endmodule






`timescale 1 ns / 1 ps

module controller_16 (
	input              clk,
	input              reset,
	input              start,
	input              ctrl,
	input       [7:0]  image_data,
	output wire [9:0]  rd_addr,
	output wire [7:0]  pixel_data,
	output reg         pixel_enb
);


parameter K_IMG_INPUT = 1024;
parameter K_H_SYNC    = 32;
parameter K_V_SYNC    = 32; 

reg [10:0]  addr;
reg         start_latch;
reg         xidf;
integer     hcnt;
integer     cnt5;

assign rd_addr    = addr[9:0];
assign pixel_data = (addr[10]==1'b0)? image_data : 'b0 ;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr          <= 'b0;
		pixel_enb     <= 'b0;
		hcnt          <=   0;
		start_latch   <= 'b0;
		cnt5          <=   0;
		xidf          <= 'b0;
	end
	else begin

		if (start == 1'b1) begin
			start_latch    <= 1'b1;
		end

		if (ctrl == 1'b1) begin
			if (cnt5 < 5) begin
				cnt5 <= cnt5 + 1;
			end
			else begin
				cnt5 <= 0;
			end
		end

		if (start_latch == 1'b1 && ( ((cnt5 == 1) && ctrl == 1'b1) || ctrl == 1'b0) ) begin

			if (hcnt < K_H_SYNC) begin
				hcnt       <= hcnt + 1;
				pixel_enb  <= 1'b1;

				if (addr < K_IMG_INPUT-1) begin
					addr <= addr + 1'b1;
				end
				else begin
					addr <= 'b0;
					xidf <= 1'b1; 
				end

				if ((xidf == 1'b1) && (addr > K_H_SYNC-2) ) begin
					start_latch <= 1'b0;
				end
			end
			else begin
				hcnt      <= 0;
				pixel_enb <= 1'b0;
			end
		end
		else begin
			pixel_enb <= 1'b0;
		end
	end
end

endmodule





`timescale 1 ns / 1 ps

module controller_8 (
	input              clk,
	input              reset,
	input              start,
	input              ctrl,
	input       [7:0]  image_data,
	output wire [7:0]  rd_addr,
	output wire [7:0]  pixel_data,
	output reg         pixel_enb
);


parameter K_IMG_INPUT = 256;
parameter K_H_SYNC    = 16;
parameter K_V_SYNC    = 16; 

reg [8:0]  addr;
reg         start_latch;
reg         xidf;
integer     hcnt;
integer     cnt3;

assign rd_addr    = addr[7:0];
assign pixel_data = (addr[8]==1'b0)? image_data : 'b0 ;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr          <= 'b0;
		pixel_enb     <= 'b0;
		hcnt          <=   0;
		start_latch   <= 'b0;
		cnt3          <=   0;
		xidf          <= 'b0;
	end
	else begin

		if (start == 1'b1) begin
			start_latch    <= 1'b1;
		end

		if (ctrl == 1'b1) begin
			if (cnt3 < 3) begin
				cnt3 <= cnt3 + 1;
			end
			else begin
				cnt3 <= 0;
			end
		end

		if (start_latch == 1'b1 && ( ((cnt3 == 1) && ctrl == 1'b1) || ctrl == 1'b0) ) begin

			if (hcnt < K_H_SYNC) begin
				hcnt       <= hcnt + 1;
				pixel_enb  <= 1'b1;

				if (addr < K_IMG_INPUT-1) begin
					addr <= addr + 1'b1;
				end
				else begin
					addr <= 'b0;
					xidf <= 1'b1; 
				end

				if ((xidf == 1'b1) && (addr > K_H_SYNC-2) ) begin
					start_latch <= 1'b0;
				end
			end
			else begin
				hcnt      <= 0;
				pixel_enb <= 1'b0;
			end
		end
		else begin
			pixel_enb <= 1'b0;
		end
	end
end

endmodule

