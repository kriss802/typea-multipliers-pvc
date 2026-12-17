`timescale 1 ns / 1 ps
// Baseline: tool-synthesised exact multiplier (a*b), same 16-bit output register as the other designs
module D_FF (input clk, input reset, input [15:0] data_in, output reg [15:0] data_out);
always @ (posedge clk or negedge reset)
  if (reset == 1'b0) data_out <= 'b0; else data_out <= data_in;
endmodule
module Star_Multiplier (input clk, input reset, input [7:0] data_a, input [7:0] data_b, output wire [15:0] product_s);
wire [15:0] product = data_a * data_b;
D_FF dffx1 (.clk(clk), .reset(reset), .data_in(product), .data_out(product_s));
endmodule
