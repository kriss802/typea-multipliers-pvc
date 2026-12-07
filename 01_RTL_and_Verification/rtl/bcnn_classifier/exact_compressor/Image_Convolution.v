
`timescale 1 ns / 1 ps

module Image_Convolution (
	input             clk,
	input             reset,
	input             hsync,
	input             px_enb,
	input       [7:0] pixel_data1,
	input       [7:0] pixel_data2,
	input       [7:0] pixel_data3,
	output wire       se_enb,
	output wire [7:0] p0,
	output wire [7:0] p1,
	output wire [7:0] p2,
	output wire [7:0] p3,
	output wire [7:0] p4,
	output wire [7:0] p5,
	output wire [7:0] p6,
	output wire [7:0] p7,
	output wire [7:0] p8
);

integer pcnt;
reg [7:0] d0;
reg [7:0] d1;
reg [7:0] d2;
reg [7:0] d3;
reg [7:0] d4;
reg [7:0] d5;
reg [7:0] d6;
reg [7:0] d7;
reg [7:0] d8;
reg       flag;
reg       hsamp;
reg       h1;
reg       h2;
reg       h3;
reg       h4;
reg       h5;
reg       enb;

assign p0 = d0;
assign p1 = d1;
assign p2 = d2;
assign p3 = d3;
assign p4 = d4;
assign p5 = d5;
assign p6 = d6;
assign p7 = d7;
assign p8 = d8;

assign se_enb = enb | h3 | h5;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		enb             <= 'b0;
		d0              <= 'b0;
		d1              <= 'b0;
		d2              <= 'b0;
		d3              <= 'b0;
		d4              <= 'b0;
		d5              <= 'b0;
		d6              <= 'b0;
		d7              <= 'b0;
		d8              <= 'b0;
		pcnt            <= 0;
		flag            <= 1'b0;
		hsamp           <= 1'b0;
		h1              <= 1'b0;
		h2              <= 1'b0;
		h3              <= 1'b0;
		h4              <= 1'b0;
		h5              <= 1'b0;
	end
	else begin

		enb    <= 1'b0;
		h1     <= hsync;
		h2     <= h1;
		h3     <= h2;
		h4     <= h3;
		h5     <= h4;
		hsamp  <= h1;

		if (hsamp == 1'b1) begin
			enb             <= 'b0;
		        d0              <= 'hFF;
		        d1              <= 'hFF;
        		d2              <= 'hFF;
        		d3              <= 'hFF;
        		d4              <= 'hFF;
        		d5              <= 'hFF;
        		d6              <= 'hFF;
        		d7              <= 'hFF;
        		d8              <= 'hFF;
        		pcnt            <= 0;
        		flag            <= 1'b0;
        		hsamp           <= 1'b0;
        		h1              <= 1'b0;
		end

		if (px_enb == 1'b1) begin

			enb <= (flag == 1'b1)? 1'b1 : 1'b0;

			if ( pcnt < 2 ) begin
				pcnt <= pcnt + 1;
			end
			else begin
				pcnt <= 0;
				if (flag == 1'b0) begin
					enb    <= 1'b1;
					flag   <= 1'b1;
				end
			end
			        d2     <= pixel_data1;
			        d5     <= pixel_data2;
			        d8     <= pixel_data3;

				d1     <= d2;
			        d4     <= d5;
			        d7     <= d8;

				d0     <= d1;
				d3     <= d4;
				d6     <= d7;
		end	
	end
end

endmodule

