
`timescale 1 ns / 1 ps

module Image_Line_Buffer_6x6_16 (
	input              clk,
	input              reset,
	input              start,
	input       [7:0]  image_data,
	output wire [9:0]  rd_addr,
	output reg         px_enb,
	output reg  [7:0]  pixel_data1,
	output reg  [7:0]  pixel_data2,
	output reg  [7:0]  pixel_data3,
	output reg  [7:0]  pixel_data4,
	output reg  [7:0]  pixel_data5,
	output reg  [7:0]  pixel_data6,
	output reg         hsync,
	output wire        vsync,
	output reg         done
);

parameter K_H_SYNC    = 32;
parameter K_V_SYNC    = 32;

wire [7:0] pixel_data;
wire       pixel_enb;
reg        px1;
reg        px2;
reg        px3;
reg        px4;
reg        px5;
reg        px6;
wire [7:0] fdata1;
wire [7:0] fdata2;
wire [7:0] fdata3;
wire [7:0] fdata4;
wire [7:0] fdata5;
wire [7:0] fdata6;
wire [8:0] d1;
wire [8:0] d2;
wire [8:0] d3;
wire [8:0] d4;
wire [8:0] d5;
wire [8:0] d6;
reg        px1_samp;
reg        px2_samp;
reg        px3_samp;
reg        px4_samp;
reg        px5_samp;
reg        px_latch1;
reg        px_latch2;
reg        px_latch3;
reg        px_latch4;
reg        px_latch5;
reg        px_latch6;
reg        d_enb;
integer    hcnt;
integer    vcnt;
reg        v1;
reg        v2;
reg        v3;
reg        v4;
reg        v5;
reg        v6;
reg        Maxpool_enb;
integer    K_MAXPOOL;
reg        flag;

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
		px4           <= 1'b0;
		px5           <= 1'b0;
		px6           <= 1'b0;
		px1_samp      <= 1'b0;
		px2_samp      <= 1'b0;
		px3_samp      <= 1'b0;
		px4_samp      <= 1'b0;
		px5_samp      <= 1'b0;
		px_latch1     <= 1'b0;
		px_latch2     <= 1'b0;
		px_latch3     <= 1'b0;
		px_latch4     <= 1'b0;
		px_latch5     <= 1'b0;
		px_latch6     <= 1'b0;
		pixel_data1   <=  'b0;
		pixel_data2   <=  'b0;
		pixel_data3   <=  'b0;
		pixel_data4   <=  'b0;
		pixel_data5   <=  'b0;
		pixel_data6   <=  'b0;
		px_enb        <=  'b0;
		d_enb         <=  'b0;
		hcnt          <=    0;
		hsync         <= 1'b0;
		vcnt          <=    0;
		v1            <= 1'b0;
		v2            <= 1'b0;
		v3            <= 1'b0;
		v4            <= 1'b0;
		v5            <= 1'b0;
		v6            <= 1'b0;
		Maxpool_enb   <= 1'b1;
		flag          <= 1'b0;
		K_MAXPOOL     <=    1;
	end
	else begin

		v2    <= v1;
		v3    <= v2;
		v4    <= v3;
		v5    <= v4;
		v6    <= v5;
		done  <= v6; //(~v3) & v2;

		d_enb <= px1 & px2 & px3 & px4 & px5 & px6;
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
		if (d4 == K_H_SYNC-3) begin
			px_latch4    <= 1'b1;
		end
		if (d5 == K_H_SYNC-3) begin
			px_latch5    <= 1'b1;
		end
		if (d6 == K_H_SYNC-3) begin
			px_latch6    <= 1'b1;
		end

		px1           <= px_latch1 & pixel_enb;
		px2           <= px_latch2 & pixel_enb;
		px3           <= px_latch3 & pixel_enb;
		px4           <= px_latch4 & pixel_enb;
		px5           <= px_latch5 & pixel_enb;
		px6           <= px_latch6 & pixel_enb;
		px1_samp      <= px1;
		px2_samp      <= px2;
		px3_samp      <= px3;
		px4_samp      <= px4;
		px5_samp      <= px5;

		if ( hsync == 1'b1 ) begin
			if (vcnt == K_MAXPOOL) begin
				if (flag == 1'b0) begin
					K_MAXPOOL   <= K_MAXPOOL + 5;
					flag        <= 1'b1;
					Maxpool_enb <= 1'b0;
				end
				else begin
					K_MAXPOOL   <= K_MAXPOOL + 6;
				        Maxpool_enb <= 1'b1;
				end
			end
			else if (vcnt == K_V_SYNC-6) begin
				Maxpool_enb <= 1'b0;
			end
			else begin
				Maxpool_enb <= 1'b0;
			end
		end


		if (px_latch1 == 1'b1 && px_latch2 == 1'b1 && px_latch3 == 1'b1 && px_latch4 == 1'b1 && px_latch5 == 1'b1 && px_latch6 == 1'b1) begin

			if (d_enb == 1'b1) begin    // px1 && px2 && px3
				if (Maxpool_enb == 1'b1) begin
					pixel_data1 <= fdata6;
					pixel_data2 <= fdata5;
					pixel_data3 <= fdata4;
					pixel_data4 <= fdata3;
					pixel_data5 <= fdata2;
					pixel_data6 <= fdata1;
					px_enb      <= 1'b1;
				end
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

		if (vcnt == K_V_SYNC-5) begin
			v1   <= 1'b1;
			vcnt <= 'b0;
		end
		else if (vcnt == 1'b0) begin
			v1   <= 1'b0;
		end
	end
end

controller_16 cx1 ( 
	         .clk            ( clk ), 
	         .reset          ( reset ), 
		 .start          ( start ), 
		 .ctrl           ( px_latch6 ),
		 .image_data     ( image_data ), 
		 .rd_addr        ( rd_addr ), 
		 .pixel_data     ( pixel_data ), 
		 .pixel_enb      ( pixel_enb )
	 );

FIFO_256x8 f1 (.clk (clk), .reset (reset), .data_wr_in (pixel_data), .data_wr_enb (pixel_enb), .data_rd_enb (px1), .data_rd_out (fdata1), .data_count (d1) );
FIFO_256x8 f2 (.clk (clk), .reset (reset), .data_wr_in (fdata1    ), .data_wr_enb (px1_samp ), .data_rd_enb (px2), .data_rd_out (fdata2), .data_count (d2) );
FIFO_256x8 f3 (.clk (clk), .reset (reset), .data_wr_in (fdata2    ), .data_wr_enb (px2_samp ), .data_rd_enb (px3), .data_rd_out (fdata3), .data_count (d3) );
FIFO_256x8 f4 (.clk (clk), .reset (reset), .data_wr_in (fdata3    ), .data_wr_enb (px3_samp ), .data_rd_enb (px4), .data_rd_out (fdata4), .data_count (d4) );
FIFO_256x8 f5 (.clk (clk), .reset (reset), .data_wr_in (fdata4    ), .data_wr_enb (px4_samp ), .data_rd_enb (px5), .data_rd_out (fdata5), .data_count (d5) );
FIFO_256x8 f6 (.clk (clk), .reset (reset), .data_wr_in (fdata5    ), .data_wr_enb (px5_samp ), .data_rd_enb (px6), .data_rd_out (fdata6), .data_count (d6) );

endmodule




