"""INCART paired bootstrap resampling patients (32) instead of records (75).

Same counts, thresholds (Se80) and seed as ana.py; records are grouped by the
'# patient N' field of their PhysioNet header. Run from results/:
python ../rtpvc_analysis/ana_incart_patient.py <INCART_DIR>
"""
import sys, json, re, os
import numpy as np
R = os.environ.get('RTPVC', '../../02_RealTime_PVC_Framework')
THR = json.load(open(R + '/artifacts/thresholds.json'))
INC = sys.argv[1]


def rates(c):
    tp, fp, nv = c[..., 0], c[..., 1], c[..., 2]
    se = tp / nv; pp = tp / (tp + fp)
    return 100 * se, 100 * pp, 100 * 2 * se * pp / (se + pp)


z = np.load('incart.npz'); NV = json.load(open('incart.json'))
S, L, RE, D = z['S'], z['L'], z['R'], list(z['D']); recs = list(NV)
pat = {}
for r in recs:
    m = re.search(r'patient\s+(\d+)', open(os.path.join(INC, r + '.hea')).read())
    pat.setdefault(int(m.group(1)), []).append(r)
P = sorted(pat); print(len(recs), 'records,', len(P), 'patients')
cnt = {}
for j, d in enumerate(D):
    pv = S[:, j] > THR[d]['Se80']
    rc = {r: [((L == 'V') & pv & (RE == r)).sum(), ((L != 'V') & pv & (RE == r)).sum(), NV[r][0]] for r in recs}
    cnt[d] = np.array([np.sum([rc[r] for r in pat[p]], 0) for p in P], float)
rng = np.random.default_rng(42); idx = rng.integers(0, len(P), (10000, len(P)))
bs = {d: rates(cnt[d][idx].sum(1)) for d in D}; pt = {d: rates(cnt[d].sum(0)) for d in D}
out = {'patients': len(P), 'records': len(recs)}
for d in D:
    o = dict(pt=pt[d], ci=[np.nanpercentile(b, [2.5, 97.5]).tolist() for b in bs[d]])
    if d != 'AA':
        o['dpt'] = [a - b for a, b in zip(pt[d], pt['AA'])]
        o['dci'] = [np.nanpercentile(b - a, [2.5, 97.5]).tolist() for b, a in zip(bs[d], bs['AA'])]
        print('%-5s dSe %+.2f [%+.2f, %+.2f]  d+P %+.2f [%+.2f, %+.2f]' % (
            d, o['dpt'][0], *o['dci'][0], o['dpt'][1], *o['dci'][1]))
    else:
        print('AA    Se %.1f [%.1f, %.1f]  +P %.1f [%.1f, %.1f]' % (pt[d][0], *o['ci'][0], pt[d][1], *o['ci'][1]))
    out[d] = o
json.dump(out, open('ana_incart_patient.json', 'w'), default=float)
