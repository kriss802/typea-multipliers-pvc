
`timescale 1 ns / 1 ps

module tb_Binarized_CNN_ECG_Classifier ();

reg         clk;
reg         reset;
wire [15:0] img_write_addr;
wire [7:0]  img_write_data;
wire        img_wr_enb;
wire        hsync;
wire        vsync;
wire        start;
wire [15:0] rd_addr;
wire [7:0]  rd_data;
wire [13:0] qpo_rd_addr_128;
wire [7:0]  qpo_rd_data_128;
wire [22:0] write_128;
wire [20:0] write_64;
wire [18:0] write_32;
wire [16:0] write_16;
wire [14:0] write_8;
wire [24:0] write_sobel;
wire [15:0] qpo_rd_addr_sobel;
wire [7:0]  qpo_rd_data_sobel;
wire [11:0] qpo_rd_addr_64;
wire [7:0]  qpo_rd_data_64;
wire [9:0]  qpo_rd_addr_32;
wire [7:0]  qpo_rd_data_32;
wire [7:0]  qpo_rd_addr_16;
wire [7:0]  qpo_rd_data_16;
wire [5:0]  qpo_rd_addr_8;
wire [7:0]  qpo_rd_data_8;
wire        na_done;
wire        normal_Abnormal;
reg  [95:0] NORMAL_Abnormal_Status;

initial
begin
	clk            <= 1'b0;
	reset          <= 1'b0;
	#10 reset      <= 1'b1;
	forever #5 clk <= ~clk;
end

always @ (posedge clk or negedge reset)
begin
	if (reset == 1'b0) begin
		NORMAL_Abnormal_Status <= 'b0;
	end
	else begin
		if (na_done == 1'b1) begin
			if (normal_Abnormal == 1'b1) begin
				NORMAL_Abnormal_Status <= 96'h41424E4F524D414C20454347;  // Abnormal ECG
			end
			else begin
				NORMAL_Abnormal_Status <= 96'h4E4F524D414C20454347;  // Normal ECG
			end
		end
	end
end

file_reading_65536x8 f1 (
	   .clk                  (clk), 
	   .reset                (reset),      
	   .img_write_addr       (img_write_addr),
	   .img_write_data       (img_write_data),
	   .img_wr_enb           (img_wr_enb),
	   .hsync                (hsync),
	   .vsync                (vsync),
	   .start                (start)
	);

Memory_65536x8 mb1 (
	   .clk                  (clk),
	   .wr_enb               (img_wr_enb),
	   .wr_addr              (img_write_addr),
	   .wr_data              (img_write_data),
	   .rd_addr              (rd_addr),
	   .rd_data              (rd_data)
);

Binarized_CNN_ECG_Classifier SED (
	.clk                     (clk),
	.reset                   (reset),
	.start                   (start),
	.image_data              (rd_data),
	.rd_addr                 (rd_addr),
	.write_sobel             (write_sobel),
	.write_128               (write_128),
	.write_64                (write_64),
	.write_32                (write_32),
	.write_16                (write_16),
	.write_8                 (write_8),
	.na_done                 (na_done),
	.normal_Abnormal         (normal_Abnormal)
);


Memory_65536x8 mb2 (
	   .clk                  (clk),
	   .wr_enb               (write_sobel[0]),
	   .wr_addr              (write_sobel[24:9]),
	   .wr_data              (write_sobel[8:1]),
	   .rd_addr              (qpo_rd_addr_sobel),
	   .rd_data              (qpo_rd_data_sobel)
);

Memory_16384x8 mb3 (
	   .clk                  (clk),
	   .wr_enb               (write_128[0]),
	   .wr_addr              (write_128[22:9]),
	   .wr_data              (write_128[8:1]),
	   .rd_addr              (qpo_rd_addr_128),
	   .rd_data              (qpo_rd_data_128)
);

Memory_4096x8 mb4 (
	   .clk                  (clk),
	   .wr_enb               (write_64[0]),
	   .wr_addr              (write_64[20:9]),
	   .wr_data              (write_64[8:1]),
	   .rd_addr              (qpo_rd_addr_64),
	   .rd_data              (qpo_rd_data_64)
);

Memory_1024x8 mb5 (
	   .clk                  (clk),
	   .wr_enb               (write_32[0]),
	   .wr_addr              (write_32[18:9]),
	   .wr_data              (write_32[8:1]),
	   .rd_addr              (qpo_rd_addr_32),
	   .rd_data              (qpo_rd_data_32)
);

Memory_256x8 mb6 (
	   .clk                  (clk),
	   .wr_enb               (write_16[0]),
	   .wr_addr              (write_16[16:9]),
	   .wr_data              (write_16[8:1]),
	   .rd_addr              (qpo_rd_addr_16),
	   .rd_data              (qpo_rd_data_16)
);

Memory_64x8 mb7 (
	   .clk                  (clk),
	   .wr_enb               (write_8[0]),
	   .wr_addr              (write_8[14:9]),
	   .wr_data              (write_8[8:1]),
	   .rd_addr              (qpo_rd_addr_8),
	   .rd_data              (qpo_rd_data_8)
);

file_writing_sobel fw 
	(
	   .clk                  (clk),       
	   .reset                (reset),     
	   .done                 (na_done),      
     	   .qpo_rd_addr          (qpo_rd_addr_sobel),
	   .qpo_rd_data          (qpo_rd_data_sobel) 
	);

file_writing_128 fw1 
	(
	   .clk                  (clk),       
	   .reset                (reset),     
	   .done                 (na_done),      
     	   .qpo_rd_addr          (qpo_rd_addr_128),
	   .qpo_rd_data          (qpo_rd_data_128) 
	);

file_writing_64 fw2 
	(
	   .clk                  (clk),       
	   .reset                (reset),     
	   .done                 (na_done),      
     	   .qpo_rd_addr          (qpo_rd_addr_64),
	   .qpo_rd_data          (qpo_rd_data_64) 
	);	

file_writing_32 fw3 
	(
	   .clk                  (clk),       
	   .reset                (reset),     
	   .done                 (na_done),      
     	   .qpo_rd_addr          (qpo_rd_addr_32),
	   .qpo_rd_data          (qpo_rd_data_32) 
	);	

file_writing_16 fw4 
	(
	   .clk                  (clk),       
	   .reset                (reset),     
	   .done                 (na_done),      
     	   .qpo_rd_addr          (qpo_rd_addr_16),
	   .qpo_rd_data          (qpo_rd_data_16) 
	);	

file_writing_8 fw5 
	(
	   .clk                  (clk),       
	   .reset                (reset),     
	   .done                 (na_done),      
     	   .qpo_rd_addr          (qpo_rd_addr_8),
	   .qpo_rd_data          (qpo_rd_data_8) 
	);	

endmodule

