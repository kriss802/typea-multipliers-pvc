"""Table 4 hardware columns and Fig. 3 from reproducible runs only.

Zynq: multiplier-instance power ("u") from the Vivado 2023.2 re-run of all seven
designs (code repo: 01_RTL_and_Verification/vivado_2023.2_check/*.power.rpt).
45 nm: Yosys/ABC + Nangate 45 nm, zero-delay power on all 65,536 operand pairs in
random order (results/power_shuf.json), path from the same netlists.
Run from 04_Open_Source_Flow_and_Analysis: python table4_fig3.py
"""
import json, re, sys
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

VIV = sys.argv[1] if len(sys.argv) > 1 else '../01_RTL_and_Verification/vivado_2023.2_check'
OUT = sys.argv[2] if len(sys.argv) > 2 else 'results'
D = ['AA', 'X1', 'X2', 'X3', 'VK', 'PAC1', 'PAC2']
NG = {'AA': 'Exact_compressor'}
NMED = {'AA': 0, 'X1': 4.05e-3, 'X2': 1.01e-3, 'X3': 2.53e-4,
        'VK': 9.37e-3, 'PAC1': 1.91e-2, 'PAC2': 2.41e-2}
sh = json.load(open('results/power_shuf.json'))

rows = {}
for d in D:
    txt = open(f'{VIV}/{d}.power.rpt').read()
    u = float(re.search(r'^\|\s+u\s+\|\s+([\d.]+)', txt, re.M).group(1))
    lut = int(re.search(r'Slice LUTs\s*\|\s*(\d+)', open(f'{VIV}/{d}.util.rpt').read()).group(1))
    s = sh[NG.get(d, d)]
    rows[d] = dict(lut=lut, zynq_mW=u / 1000, area=s['area'], p_uW=s['shuffled'],
                   path_ns=s['path'], pdp_fJ=s['shuffled'] * s['path'])
    r = rows[d]
    print(f"{d:5s} LUT {lut:3d}  Zynq {r['zynq_mW']:.3f} mW  area {r['area']:.2f}  "
          f"P {r['p_uW']:.2f} uW  path {r['path_ns']:.3f} ns  PDP {r['pdp_fJ']:.1f} fJ")
json.dump(rows, open(f'{OUT}/table4_values.json', 'w'), indent=1)

plt.rcParams.update({'font.size': 10, 'axes.spines.top': False, 'axes.spines.right': False})
fig, ax = plt.subplots(1, 2, figsize=(10, 3.9))
lab = {'AA': 'Exact'}
for a, key, yl, ttl in [(ax[0], 'zynq_mW', 'Multiplier power (mW)',
                         '(a) Zynq-7020: multiplier power at 100 MHz'),
                        (ax[1], 'pdp_fJ', 'Power-delay product (fJ)',
                         '(b) 45 nm (Nangate, Yosys/ABC): PDP')]:
    for d in D:
        x = NMED[d] or 1e-4
        y = rows[d][key]
        c, m = ('#333333', 's') if d == 'AA' else (('#c44e52', 'o') if d.startswith('X') else ('#8172b3', 'o'))
        a.scatter(x, y, s=70, c=c, marker=m, zorder=3)
        a.annotate(lab.get(d, d), (x, y), xytext=(7, 6), textcoords='offset points', fontsize=10)
    a.set_xscale('log'); a.set_xlim(7e-5, 3.5e-2)
    a.grid(True, color='#dddddd', lw=0.8); a.set_axisbelow(True)
    a.set_xlabel('NMED (exact plotted at $10^{-4}$)'); a.set_ylabel(yl); a.set_title(ttl, fontsize=10)
ax[0].set_ylim(0.8, 1.8); ax[1].set_ylim(55, 110)
fig.tight_layout()
fig.savefig(f'{OUT}/Figure_3.png', dpi=300)
print('saved')
