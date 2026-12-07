
`timescale 1 ns / 1 ps

module Dense_2_Sigmoid (
	input             clk,
	input             reset,
        input             dense_enb,
        input      [1:0]  dense_data,
	output reg        na_done,
	output reg        normal_Abnormal
);

parameter [1:0] K_Sigmoid =  2'b11;

reg    x0;
reg    x1;
reg    dense_samp;

always @ (posedge clk or negedge reset)
begin 
       if (reset == 1'b0) begin
	       normal_Abnormal     <= 1'b0;
	       x0                  <= 1'b0;
	       x1                  <= 1'b0;
	       dense_samp          <= 1'b0;
	       na_done             <= 1'b0;
       end
       else begin 

	       dense_samp <= dense_enb;
	       na_done    <= dense_samp;

	       if (dense_enb == 1'b1) begin
		       x0 <= dense_data[0] ~^ K_Sigmoid[0];
		       x1 <= dense_data[1] ~^ K_Sigmoid[1];
	       end

	       if (dense_samp == 1'b1) begin
		       if (x0 == 1'b1 && x1 == 1'b1) begin
			       normal_Abnormal <= 1'b0;
		       end
		       else begin 
			       normal_Abnormal <= 1'b1;
		       end
	       end		       
       end
end

endmodule

