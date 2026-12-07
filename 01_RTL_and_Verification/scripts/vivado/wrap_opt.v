// Measurement wrapper (not part of the design): registers the operands so the
// timed path is register -> multiplier -> product register.
module mult_wrap (input clk, input reset, input [7:0] a, input [7:0] b, output [15:0] p);
  reg [7:0] ra, rb;
  always @(posedge clk or negedge reset) if (!reset) begin ra <= 0; rb <= 0; end else begin ra <= a; rb <= b; end
  Optimized_LUT_Apx_Comp_Multiplier u (.clk(clk), .reset(reset), .d_a(ra), .d_b(rb), .product_s(p));
endmodule
