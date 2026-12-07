
`timescale 1 ns / 1 ps

module DFF_8bit (
	input            clk,
	input            reset,
	input      [7:0] data_in,
	output reg [7:0] data_out
);

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		data_out <= 'b0;
	end
	else begin
		data_out <=  data_in;
	end
end

endmodule
