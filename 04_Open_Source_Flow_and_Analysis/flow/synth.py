import os
import subprocess, sys, re, shutil
D = {'Star': ('Star.v', 'Star_Multiplier')}
for n in ['Exact_LUT', 'Exact_compressor', 'X1', 'X2', 'X3', 'VK', 'PAC1', 'PAC2']:
    top = 'Exact_LUT_AA_Multiplier' if n == 'Exact_LUT' else 'Optimized_LUT_Apx_Comp_Multiplier'
    shutil.copy(f'../rtl/{n}.v', f'{n}.v'); D[n] = (f'{n}.v', top)
shutil.copy('../rtl/Star.v', 'Star.v')
yo = shutil.which('yowasp-yosys')
for n, (v, top) in D.items():
    open(f'{n}.ys', 'w').write(f'''read_verilog {v}
hierarchy -top {top}
synth -top {top} -flatten
dfflibmap -liberty ng45.lib
abc -liberty ng45.lib -D 6950
opt_clean -purge
stat -liberty ng45.lib
write_verilog -noattr {n}.plain.v
write_json {n}.plain.json
''')
    r = subprocess.run([yo, '-q', '-l', f'{n}.log', '-s', f'{n}.ys'], capture_output=True, text=True)
    a = re.findall(r'Chip area for (?:top )?module.*?:\s*([\d.]+)', open(f'{n}.log').read())
    print(n, 'rc', r.returncode, 'area', a[-1] if a else '?', r.stderr[-300:])
