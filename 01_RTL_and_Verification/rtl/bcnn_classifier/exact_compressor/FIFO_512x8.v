
`timescale 1 ns / 1 ps

module FIFO_512x8 (
	input             clk,
	input             reset,
	input       [7:0] data_wr_in,
        input             data_wr_enb,
        input             data_rd_enb,	
	output wire [7:0] data_rd_out,
	output wire [8:0] data_count
);

wire rst;
wire full;
wire empty;
wire almost_full;
wire almost_empty;

assign rst = ~ reset;

fifo_generator_256x8 fifo1 (
  .clk                    (clk),
  .rst                    (reset),
  .din                    (data_wr_in),
  .wr_en                  (data_wr_enb),
  .rd_en                  (data_rd_enb),
  .dout                   (data_rd_out),
  .full                   (full),
  .almost_full            (almost_full),
  .empty                  (empty),
  .almost_empty           (almost_empty),
  .data_count             (data_count)
);

endmodule

