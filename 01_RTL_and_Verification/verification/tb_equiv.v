// Exhaustive 8x8 sweep: writes "a b product" for all 65,536 operand pairs.
`timescale 1ns/1ps
module tb_equiv;
  reg clk = 0, reset = 0; reg [7:0] a, b; wire [15:0] p;
  integer i, j, f;
`ifdef EXACT
  Exact_LUT_AA_Multiplier dut (.clk(clk), .reset(reset), .data_a(a), .data_b(b), .product_s(p));
`else
  Optimized_LUT_Apx_Comp_Multiplier dut (.clk(clk), .reset(reset), .d_a(a), .d_b(b), .product_s(p));
`endif
  always #5 clk = ~clk;
  initial begin
    f = $fopen("out.txt", "w");
    a = 0; b = 0; #12 reset = 1;
    for (i = 0; i < 256; i = i + 1) for (j = 0; j < 256; j = j + 1) begin
      @(negedge clk); a = i; b = j; @(posedge clk); #1 $fwrite(f, "%0d %0d %0d\n", i, j, p);
    end
    $fclose(f); $finish;
  end
endmodule
