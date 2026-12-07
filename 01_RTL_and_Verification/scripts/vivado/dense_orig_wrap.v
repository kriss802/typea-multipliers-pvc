// Measurement wrapper: the original Dense-1 (2 neurons) feeding Dense-2 (AND rule).
module Dense_orig (input clk, input reset, input dense_enb, input dense_data, output na_done, output normal_Abnormal);
  wire [1:0] d; wire e;
  Dense_1_bTanH d1 (.clk(clk), .reset(reset), .dense_enb(dense_enb), .dense_data(dense_data), .dense_out(d), .enb(e));
  Dense_2_Sigmoid d2 (.clk(clk), .reset(reset), .dense_enb(e), .dense_data(d), .na_done(na_done), .normal_Abnormal(normal_Abnormal));
endmodule
