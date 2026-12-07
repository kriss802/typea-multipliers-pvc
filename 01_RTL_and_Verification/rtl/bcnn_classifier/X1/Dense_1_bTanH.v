
`timescale 1 ns / 1 ps

module Dense_1_bTanH (
	input             clk,
	input             reset,
        input             dense_enb,
        input             dense_data,
        output reg  [1:0] dense_out,
	output reg        enb
);	

// 1 neuron = 64-bit

parameter K1_Trained_data = 64'b0000001100000000000000110000000001000111000000001010101110101010;
parameter K2_Trained_data = 64'b0000001100000000000000110000000000000111000000001010101101111010;
parameter K_btanH         = 55; // Threshold set by trainded data analysis 100 = 64, 101 = 60/64, 102 = 54, 104 = 38/36, 232 = 44.

reg [63:0] dense_reg;
reg [63:0] weight_trained_reg0;
reg [63:0] weight_trained_reg1;
reg        x0;
reg        x1;
reg        dense_x1;
reg        dense_x2;
reg [7:0]  acc_x0;
reg [7:0]  acc_x1;
reg        flag;
reg        dense_data_reg;
integer    cnt;

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		dense_reg           <= 'b0;
		dense_out           <= 'b0;
		weight_trained_reg0 <= K1_Trained_data;
		weight_trained_reg1 <= K2_Trained_data;
		x0                  <= 'b0;
		x1                  <= 'b0;
		dense_x1            <= 'b0;
		dense_x2            <= 'b0;
		enb                 <= 'b0;
		acc_x0              <= 'b0;
		acc_x1              <= 'b0;
		flag                <= 'b0;
		dense_data_reg      <= 'b0;
		cnt                 <=   0;
	end
	else begin

		dense_x1       <= dense_enb;
		dense_x2       <= dense_x1;
		enb            <= 1'b0;
		dense_data_reg <= dense_data;

		if (dense_enb == 1'b1) begin
			dense_reg           <= {dense_reg[62:0],dense_data};
			if (flag == 1'b0) begin
				flag                <= 1'b1;
			end
			else begin
				weight_trained_reg0 <= {weight_trained_reg0[62:0],1'b0};
				weight_trained_reg1 <= {weight_trained_reg1[62:0],1'b0};
			end
			x0                  <= dense_data_reg ~^ weight_trained_reg0[63];
			x1                  <= dense_data_reg ~^ weight_trained_reg1[63];
			cnt                 <= cnt + 1;
		end

		if (dense_x1 == 1'b1) begin
			if (x0 == 1'b1) begin
				acc_x0 <= acc_x0 + 1'b1;
			end
			if (x1 == 1'b1) begin
				acc_x1 <= acc_x1 + 1'b1;
			end
		end

		if (cnt == 63) begin
			enb   <= 1'b1;
			if (acc_x0 > K_btanH) begin
				dense_out[0] <= 1'b1;
			end
			else begin 
				dense_out[0] <= 1'b0;
			end

			if (acc_x1 > K_btanH) begin
				dense_out[1] <= 1'b1;
			end
			else begin 
				dense_out[1] <= 1'b0;
			end
		end
	end
end


endmodule
