
`timescale  1 ns / 1 ps

module file_writing_128
	(
	       input              clk,       
	       input              reset,     
	       input              done,      
     	       output wire [13:0] qpo_rd_addr,
	       input       [7:0]  qpo_rd_data 
	);

	parameter K_IMG_OUTPUT = 16384;

	reg         done_s;
	reg         flag;
	reg  [13:0] read_addr;
	wire [7:0]  outimg_read_data;
        integer     read_file;
	reg         lflag;
	reg         lxflag;
	reg         done_latch;

	assign qpo_rd_addr      = read_addr;
	assign outimg_read_data = qpo_rd_data;

	initial begin
               read_file   <= $fopen("outimg_128.hex","w");
        end
       always @ (posedge clk or negedge reset)

	begin
		if (reset == 1'b0) begin

			read_addr  <= 'b0;
			done_s     <= 1'b0;
			flag       <= 1'b0;
			lflag      <= 1'b0;
			lxflag     <= 1'b0;
			done_latch <= 1'b0;

		end
		else begin

			done_s <= done;

			if ( done == 1'b1) begin
				done_latch <= 1'b1;
			end

			if ((done_latch == 1'b1) || (done_s == 1'b1)) begin

				if (flag == 1'b0) begin
					flag      <= 1'b1;
					read_addr <= read_addr + 1'b1;
				end
				else if (read_addr < K_IMG_OUTPUT-1) begin
					read_addr <= read_addr + 1'b1;
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
				end
				else if (read_addr == K_IMG_OUTPUT-1 && lflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lflag <= 1'b1;
				end
				else if (lflag == 1'b1 && lxflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lxflag <= 1'b1;
				end
			end

		end

	end

endmodule






`timescale  1 ns / 1 ps

module file_writing_sobel
	(
	       input              clk,       
	       input              reset,     
	       input              done,      
     	       output wire [15:0] qpo_rd_addr,
	       input       [7:0]  qpo_rd_data 
	);

	parameter K_IMG_OUTPUT = 65536;

	reg         done_s;
	reg         flag;
	reg  [15:0] read_addr;
	wire [7:0]  outimg_read_data;
        integer     read_file;
	reg         lflag;
	reg         lxflag;
	reg         done_latch;

	assign qpo_rd_addr      = read_addr;
	assign outimg_read_data = qpo_rd_data;

	initial begin
               read_file   <= $fopen("outimg_sobel.hex","w");
        end
       always @ (posedge clk or negedge reset)

	begin
		if (reset == 1'b0) begin

			read_addr  <= 'b0;
			done_s     <= 1'b0;
			flag       <= 1'b0;
			lflag      <= 1'b0;
			lxflag     <= 1'b0;
			done_latch <= 1'b0;

		end
		else begin

			done_s <= done;

			if ( done == 1'b1) begin
				done_latch <= 1'b1;
			end

			if ((done_latch == 1'b1) || (done_s == 1'b1)) begin

				if (flag == 1'b0) begin
					flag      <= 1'b1;
					read_addr <= read_addr + 1'b1;
				end
				else if (read_addr < K_IMG_OUTPUT-1) begin
					read_addr <= read_addr + 1'b1;
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
				end
				else if (read_addr == K_IMG_OUTPUT-1 && lflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lflag <= 1'b1;
				end
				else if (lflag == 1'b1 && lxflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lxflag <= 1'b1;
				end
			end

		end

	end

endmodule







`timescale  1 ns / 1 ps

module file_writing_64
	(
	       input              clk,       
	       input              reset,     
	       input              done,      
     	       output wire [11:0] qpo_rd_addr,
	       input       [7:0]  qpo_rd_data 
	);

	parameter K_IMG_OUTPUT = 4096;

	reg         done_s;
	reg         flag;
	reg  [11:0] read_addr;
	wire [7:0]  outimg_read_data;
        integer     read_file;
	reg         lflag;
	reg         lxflag;
	reg         done_latch;

	assign qpo_rd_addr      = read_addr;
	assign outimg_read_data = qpo_rd_data;

	initial begin
               read_file   <= $fopen("outimg_64.hex","w");
        end
       always @ (posedge clk or negedge reset)

	begin
		if (reset == 1'b0) begin

			read_addr  <= 'b0;
			done_s     <= 1'b0;
			flag       <= 1'b0;
			lflag      <= 1'b0;
			lxflag     <= 1'b0;
			done_latch <= 1'b0;

		end
		else begin

			done_s <= done;

			if ( done == 1'b1) begin
				done_latch <= 1'b1;
			end

			if ((done_latch == 1'b1) || (done_s == 1'b1)) begin

				if (flag == 1'b0) begin
					flag      <= 1'b1;
					read_addr <= read_addr + 1'b1;
				end
				else if (read_addr < K_IMG_OUTPUT-1) begin
					read_addr <= read_addr + 1'b1;
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
				end
				else if (read_addr == K_IMG_OUTPUT-1 && lflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lflag <= 1'b1;
				end
				else if (lflag == 1'b1 && lxflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lxflag <= 1'b1;
				end
			end

		end

	end

endmodule






`timescale  1 ns / 1 ps

module file_writing_32
	(
	       input              clk,       
	       input              reset,     
	       input              done,      
     	       output wire  [9:0] qpo_rd_addr,
	       input        [7:0] qpo_rd_data 
	);

	parameter K_IMG_OUTPUT = 1024;

	reg         done_s;
	reg         flag;
	reg   [9:0] read_addr;
	wire  [7:0] outimg_read_data;
        integer     read_file;
	reg         lflag;
	reg         lxflag;
	reg         done_latch;

	assign qpo_rd_addr      = read_addr;
	assign outimg_read_data = qpo_rd_data;

	initial begin
               read_file   <= $fopen("outimg_32.hex","w");
        end
       always @ (posedge clk or negedge reset)

	begin
		if (reset == 1'b0) begin

			read_addr  <= 'b0;
			done_s     <= 1'b0;
			flag       <= 1'b0;
			lflag      <= 1'b0;
			lxflag     <= 1'b0;
			done_latch <= 1'b0;

		end
		else begin

			done_s <= done;

			if ( done == 1'b1) begin
				done_latch <= 1'b1;
			end

			if ((done_latch == 1'b1) || (done_s == 1'b1)) begin

				if (flag == 1'b0) begin
					flag      <= 1'b1;
					read_addr <= read_addr + 1'b1;
				end
				else if (read_addr < K_IMG_OUTPUT-1) begin
					read_addr <= read_addr + 1'b1;
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
				end
				else if (read_addr == K_IMG_OUTPUT-1 && lflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lflag <= 1'b1;
				end
				else if (lflag == 1'b1 && lxflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lxflag <= 1'b1;
				end
			end

		end

	end

endmodule






`timescale  1 ns / 1 ps

module file_writing_16
	(
	       input              clk,       
	       input              reset,     
	       input              done,      
     	       output wire  [7:0] qpo_rd_addr,
	       input        [7:0] qpo_rd_data 
	);

	parameter K_IMG_OUTPUT = 256;

	reg         done_s;
	reg         flag;
	reg   [7:0] read_addr;
	wire  [7:0] outimg_read_data;
        integer     read_file;
	reg         lflag;
	reg         lxflag;
	reg         done_latch;

	assign qpo_rd_addr      = read_addr;
	assign outimg_read_data = qpo_rd_data;

	initial begin
               read_file   <= $fopen("outimg_16.hex","w");
        end
       always @ (posedge clk or negedge reset)

	begin
		if (reset == 1'b0) begin

			read_addr  <= 'b0;
			done_s     <= 1'b0;
			flag       <= 1'b0;
			lflag      <= 1'b0;
			lxflag     <= 1'b0;
			done_latch <= 1'b0;

		end
		else begin

			done_s <= done;

			if ( done == 1'b1) begin
				done_latch <= 1'b1;
			end

			if ((done_latch == 1'b1) || (done_s == 1'b1)) begin

				if (flag == 1'b0) begin
					flag      <= 1'b1;
					read_addr <= read_addr + 1'b1;
				end
				else if (read_addr < K_IMG_OUTPUT-1) begin
					read_addr <= read_addr + 1'b1;
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
				end
				else if (read_addr == K_IMG_OUTPUT-1 && lflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lflag <= 1'b1;
				end
				else if (lflag == 1'b1 && lxflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lxflag <= 1'b1;
				end
			end

		end

	end

endmodule



`timescale  1 ns / 1 ps

module file_writing_8
	(
	       input              clk,       
	       input              reset,     
	       input              done,      
     	       output wire  [5:0] qpo_rd_addr,
	       input        [7:0] qpo_rd_data 
	);

	parameter K_IMG_OUTPUT = 64;

	reg         done_s;
	reg         flag;
	reg   [5:0] read_addr;
	wire  [7:0] outimg_read_data;
        integer     read_file;
	reg         lflag;
	reg         lxflag;
	reg         done_latch;

	assign qpo_rd_addr      = read_addr;
	assign outimg_read_data = qpo_rd_data;

	initial begin
               read_file   <= $fopen("outimg_8.hex","w");
        end
       always @ (posedge clk or negedge reset)

	begin
		if (reset == 1'b0) begin

			read_addr  <= 'b0;
			done_s     <= 1'b0;
			flag       <= 1'b0;
			lflag      <= 1'b0;
			lxflag     <= 1'b0;
			done_latch <= 1'b0;

		end
		else begin

			done_s <= done;

			if ( done == 1'b1) begin
				done_latch <= 1'b1;
			end

			if ((done_latch == 1'b1) || (done_s == 1'b1)) begin

				if (flag == 1'b0) begin
					flag      <= 1'b1;
					read_addr <= read_addr + 1'b1;
				end
				else if (read_addr < K_IMG_OUTPUT-1) begin
					read_addr <= read_addr + 1'b1;
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
				end
				else if (read_addr == K_IMG_OUTPUT-1 && lflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lflag <= 1'b1;
				end
				else if (lflag == 1'b1 && lxflag == 1'b0) begin
				        $fwrite(read_file,"%h\n" ,outimg_read_data); 
					lxflag <= 1'b1;
				end
			end

		end

	end

endmodule

