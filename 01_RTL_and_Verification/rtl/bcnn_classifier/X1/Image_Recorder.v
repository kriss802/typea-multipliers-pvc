
`timescale 1 ns / 1 ps

module Image_Recorder (
	input              clk,
	input              reset,
	input              vsync,
	input              data_enb,
	input       [7:0]  image_data,
	output wire [15:0] wr_addr,
	output wire [7:0]  wr_data,
	output wire        wr_enb,
	output wire        done
);

reg [15:0] addr;

assign wr_addr = addr;
assign wr_data = image_data;
assign wr_enb  = data_enb;
assign done    = vsync;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		addr     <= 'b0;
	end
	else begin
		if (data_enb == 1'b1) begin
			addr <= addr + 1'b1;
		end
	end
end

endmodule

