"""Beat-to-beat spread of the CNN-operand power saving (Table 9 netlists).

For each of the 22 DS2 beats in ops.npz, power of each design on that beat's
17,064 products alone; saving against the Exact-compressor design per beat.
Run inside flow/ after power_ab.py (needs ng45.lib, the *.plain.json netlists and ops.npz): python power_perbeat.py
"""
import json, sys, time
import numpy as np, liberty, sta_power as sp
import os
sys.path.insert(0, os.environ.get('RTPVC', '../../02_RealTime_PVC_Framework'))
from rtpvc.multipliers import product_table
sp.UNC = 0.5
lib = liberty.load('ng45.lib'); P = 10.0; N = 17064
M = {'Exact_compressor': 'AA', 'X1': 'X1', 'X2': 'X2', 'X3': 'X3', 'VK': 'VK', 'PAC1': 'PAC1', 'PAC2': 'PAC2'}
z = np.load('ops.npz'); W, A = z['w'][:-1], z['a'][:-1]; nb = len(W) // N
res = {}
for d, m in M.items():
    t0 = time.time()
    js = json.load(open(d + '.plain.json')); top = [k for k in js['modules'] if 'Multiplier' in k][0]
    pt = js['modules'][top]['ports']
    for n in 'ab': pt[n] = pt.pop('d_' + n if 'd_' + n in pt else 'data_' + n)
    q = [k for k in pt if k.startswith('product')][0]; pt['p'] = pt.pop(q)
    nl = sp.Netlist(js, top, lib); nl.timing(P); T = product_table(m).astype(int); pw = []
    for k in range(nb):
        a = np.append(W[k * N:(k + 1) * N], 0); b = np.append(A[k * N:(k + 1) * N], 0)
        nl.simulate(a, b); assert (nl.output_word('p')[1:] == T[a, b][:-1]).all()
        pw.append(nl.power(P)['total'] * 1e6)
    res[d] = pw; print(d, 'done %.0f s' % (time.time() - t0), flush=True)
E = np.array(res['Exact_compressor']); out = {'beats': nb, 'power_uW': res, 'saving': {}}
for d in M:
    if d == 'Exact_compressor': continue
    s = 100 * (1 - np.array(res[d]) / E)
    out['saving'][d] = dict(mean=s.mean(), sd=s.std(ddof=1), min=s.min(), max=s.max(),
                            pooled=100 * (1 - sum(res[d]) / sum(E)))
    print('%-5s saving per beat %.1f %% (SD %.1f, range %.1f to %.1f)' % (d, s.mean(), s.std(ddof=1), s.min(), s.max()))
json.dump(out, open('power_perbeat.json', 'w'), indent=1, default=float)
