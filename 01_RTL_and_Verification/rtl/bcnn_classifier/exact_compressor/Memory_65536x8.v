
`timescale 1 ns / 1 ps

module Memory_65536x8 
(
	input                clk,
	input                wr_enb,
	input       [15:0]   wr_addr,
	input       [7:0]    wr_data,
	input       [15:0]   rd_addr,
	output wire [7:0]    rd_data
);

wire [0:0] wea;

assign wea[0] = wr_enb;

blk_mem_65kx8 b1 (
  .clka              (clk),
  .wea               (wea),
  .addra             (wr_addr),
  .dina              (wr_data),
  .clkb              (clk),
  .addrb             (rd_addr),
  .doutb             (rd_data)
);

endmodule



`timescale 1 ns / 1 ps

module Memory_16384x8 
(
	input                clk,
	input                wr_enb,
	input       [13:0]   wr_addr,
	input       [7:0]    wr_data,
	input       [13:0]   rd_addr,
	output wire [7:0]    rd_data
);

wire [0:0] wea;

assign wea[0] = wr_enb;

dist_mem_16kx8 d1 (
  .a                 (wr_addr),
  .d                 (wr_data),
  .dpra              (rd_addr),
  .clk               (clk),
  .we                (wr_enb),
  .qdpo_clk          (clk),
  .qdpo              (rd_data)
);

endmodule



`timescale 1 ns / 1 ps

module Memory_4096x8 
(
	input                clk,
	input                wr_enb,
	input       [11:0]   wr_addr,
	input       [7:0]    wr_data,
	input       [11:0]   rd_addr,
	output wire [7:0]    rd_data
);

wire [0:0] wea;

assign wea[0] = wr_enb;

dist_mem_4kx8 d1 (
  .a                 (wr_addr),
  .d                 (wr_data),
  .dpra              (rd_addr),
  .clk               (clk),
  .we                (wr_enb),
  .qdpo_clk          (clk),
  .qdpo              (rd_data)
);

endmodule




`timescale 1 ns / 1 ps

module Memory_1024x8 
(
	input                clk,
	input                wr_enb,
	input       [9:0]    wr_addr,
	input       [7:0]    wr_data,
	input       [9:0]    rd_addr,
	output wire [7:0]    rd_data
);

wire [0:0] wea;

assign wea[0] = wr_enb;

dist_mem_2kx8 d1 (
  .a                 (wr_addr),
  .d                 (wr_data),
  .dpra              (rd_addr),
  .clk               (clk),
  .we                (wr_enb),
  .qdpo_clk          (clk),
  .qdpo              (rd_data)
);

endmodule




`timescale 1 ns / 1 ps

module Memory_256x8 
(
	input               clk,
	input               wr_enb,
	input       [7:0]   wr_addr,
	input       [7:0]   wr_data,
	input       [7:0]   rd_addr,
	output wire [7:0]   rd_data
);

wire [0:0] wea;

assign wea[0] = wr_enb;

dist_mem_256x8 d1 (
  .a                 (wr_addr),
  .d                 (wr_data),
  .dpra              (rd_addr),
  .clk               (clk),
  .we                (wr_enb),
  .qdpo_clk          (clk),
  .qdpo              (rd_data)
);

endmodule




`timescale 1 ns / 1 ps

module Memory_64x8 
(
	input               clk,
	input               wr_enb,
	input       [5:0]   wr_addr,
	input       [7:0]   wr_data,
	input       [5:0]   rd_addr,
	output wire [7:0]   rd_data
);

wire [0:0] wea;

assign wea[0] = wr_enb;

dist_mem_64x8 d1 (
  .a                 (wr_addr),
  .d                 (wr_data),
  .dpra              (rd_addr),
  .clk               (clk),
  .we                (wr_enb),
  .qdpo_clk          (clk),
  .qdpo              (rd_data)
);

endmodule



`timescale 1 ns / 1 ps

module Memory_16x8 
(
	input               clk,
	input               wr_enb,
	input       [3:0]   wr_addr,
	input       [7:0]   wr_data,
	input       [3:0]   rd_addr,
	output wire [7:0]   rd_data
);

wire [0:0] wea;

assign wea[0] = wr_enb;

dist_mem_16x8 d1 (
  .a                 (wr_addr),
  .d                 (wr_data),
  .dpra              (rd_addr),
  .clk               (clk),
  .we                (wr_enb),
  .qdpo_clk          (clk),
  .qdpo              (rd_data)
);

endmodule

