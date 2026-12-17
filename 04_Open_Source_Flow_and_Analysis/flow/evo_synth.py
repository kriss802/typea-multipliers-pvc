import subprocess, re, shutil
yo = shutil.which('yowasp-yosys')
for c in ['1JFF','Y48','LM7','150Q','2AC','185Q','FTA','13QR','E9R']:
    n = 'Evo_' + c
    open(f'{n}.v','w').write(open(f'evoapprox/mul8u_{c}.v').read() + f'''
module D_FF (input clk, input reset, input [15:0] data_in, output reg [15:0] data_out);
always @ (posedge clk or negedge reset)
  if (reset == 1'b0) data_out <= 'b0; else data_out <= data_in;
endmodule
module Evo_Multiplier (input clk, input reset, input [7:0] data_a, input [7:0] data_b, output wire [15:0] product_s);
wire [15:0] product;
mul8u_{c} u (.A(data_a), .B(data_b), .O(product));
D_FF dffx1 (.clk(clk), .reset(reset), .data_in(product), .data_out(product_s));
endmodule
''')
    open(f'{n}.ys','w').write(f'''read_verilog {n}.v
hierarchy -top Evo_Multiplier
synth -top Evo_Multiplier -flatten
dfflibmap -liberty ng45.lib
abc -liberty ng45.lib -D 6950
opt_clean -purge
stat -liberty ng45.lib
write_verilog -noattr {n}.plain.v
write_json {n}.plain.json
''')
    r = subprocess.run([yo,'-q','-l',f'{n}.log','-s',f'{n}.ys'],capture_output=True,text=True)
    a = re.findall(r'Chip area for (?:top )?module.*?:\s*([\d.]+)', open(f'{n}.log').read())
    print(n,'rc',r.returncode,'area',a[-1] if a else '?',r.stderr[-200:])
