// Output stage identical to the X1-X3 designs: product registered by D_FF.
module Optimized_LUT_Apx_Comp_Multiplier (input clk, input reset, input [7:0] d_a, input [7:0] d_b, output wire [15:0] product_s);
  wire [15:0] product;
  mul8u_150Q m (.A(d_a), .B(d_b), .O(product));
  D_FF dffx1 (.clk(clk), .reset(reset), .data_in(product), .data_out(product_s));
endmodule
