
`timescale 1 ns / 1 ps

module Image_Line_Buffer_3x3 (
	input              clk,
	input              reset,
	input              start,
	input       [7:0]  image_data,
	output wire [15:0] rd_addr,
	output reg         px_enb,
	output reg  [7:0]  pixel_data1,
	output reg  [7:0]  pixel_data2,
	output reg  [7:0]  pixel_data3,
	output reg         hsync,
	output wire        vsync,
	output reg         done
);

parameter K_H_SYNC    = 256;
parameter K_V_SYNC    = 256;

wire [7:0] pixel_data;
wire       pixel_enb;
reg        px1;
reg        px2;
reg        px3;
wire [7:0] fdata1;
wire [7:0] fdata2;
wire [7:0] fdata3;
wire [8:0] d1;
wire [8:0] d2;
wire [8:0] d3;
reg        px1_samp;
reg        px2_samp;
reg        px_latch1;
reg        px_latch2;
reg        px_latch3;
reg        d_enb;
integer    hcnt;
integer    vcnt;
reg        v1;
reg        v2;
reg        v3;

assign vsync = v1;

//  |              |
//  |    3440 ns   | Difference Pixel data 1st cycle to 2nd cycle
//  |              |

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		px1           <= 1'b0;
		px2           <= 1'b0;
		px3           <= 1'b0;
		px1_samp      <= 1'b0;
		px2_samp      <= 1'b0;
		px_latch1     <= 1'b0;
		px_latch2     <= 1'b0;
		px_latch3     <= 1'b0;
		pixel_data1   <= 'b0;
		pixel_data2   <= 'b0;
		pixel_data3   <= 'b0;
		px_enb        <= 'b0;
		d_enb         <= 'b0;
		hcnt          <=  0;
		hsync         <= 1'b0;
		vcnt          <= 0;
		v1            <= 1'b0;
		v2            <= 1'b0;
		v3            <= 1'b0;
	end
	else begin

		v2    <= v1;
		v3    <= v2;
		done  <= v3; //(~v3) & v2;

		d_enb <= px1 & px2 & px3 ;
		hsync <= 1'b0;

		if (d1 == K_H_SYNC-1) begin
			px_latch1    <= 1'b1;
		end
		if (d2 == K_H_SYNC-2) begin
			px_latch2    <= 1'b1;
		end
		if (d3 == K_H_SYNC-3) begin
			px_latch3    <= 1'b1;
		end

		px1           <= px_latch1 & pixel_enb;
		px2           <= px_latch2 & pixel_enb;
		px3           <= px_latch3 & pixel_enb;
		px1_samp      <= px1;
		px2_samp      <= px2;

		if (px_latch1 == 1'b1 && px_latch2 == 1'b1 && px_latch3 == 1'b1) begin

			if (d_enb == 1'b1) begin    // px1 && px2 && px3
				pixel_data1 <= fdata3;
				pixel_data2 <= fdata2;
				pixel_data3 <= fdata1;
				px_enb      <= 1'b1;
				if (hcnt < K_H_SYNC-1 ) begin
					hcnt <= hcnt + 1;
				end
				else begin
					hcnt  <= 0;
					hsync <= 1'b1;
					vcnt  <= vcnt + 1;
				end
			end
			else begin
				px_enb      <= 1'b0;
			end
		end

		if (vcnt == K_V_SYNC-2) begin
			v1   <= 1'b1;
			vcnt <= 'b0;
		end
		else if (vcnt == 1'b0) begin
			v1   <= 1'b0;
		end
	end
end

controller_x cx1 ( .clk            ( clk ), 
	         .reset          ( reset ), 
		 .start          ( start ), 
		 .ctrl           ( px_latch3 ),
		 .image_data     ( image_data ), 
		 .rd_addr        ( rd_addr ), 
		 .pixel_data     ( pixel_data ), 
		 .pixel_enb      ( pixel_enb )
	 );

FIFO_256x8 f1 (.clk (clk), .reset (reset), .data_wr_in (pixel_data), .data_wr_enb (pixel_enb), .data_rd_enb (px1), .data_rd_out (fdata1), .data_count (d1) );
FIFO_256x8 f2 (.clk (clk), .reset (reset), .data_wr_in (fdata1    ), .data_wr_enb (px1_samp ), .data_rd_enb (px2), .data_rd_out (fdata2), .data_count (d2) );
FIFO_256x8 f3 (.clk (clk), .reset (reset), .data_wr_in (fdata2    ), .data_wr_enb (px2_samp ), .data_rd_enb (px3), .data_rd_out (fdata3), .data_count (d3) );


endmodule
