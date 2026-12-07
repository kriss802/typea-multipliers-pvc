"""Add multiplier designs to an already trained model: same int8 weights, thresholds chosen on the same four
DS1 validation records (F1 optimum and Se >= 80%), appended to artifacts/thresholds.json.

    python scripts/add_designs.py VK PAC1 PAC2
"""
import json, os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from rtpvc import data
from rtpvc.pipeline import run_record
from rtpvc.metrics import match
from rtpvc.model import IntEngine, load_params

ART = os.path.join(os.path.dirname(__file__), '..', 'artifacts')
designs = sys.argv[1:] or ['VK', 'PAC1', 'PAC2']
P = load_params(os.path.join(ART, 'pvcnet_int8.npz'))
thr = json.load(open(os.path.join(ART, 'thresholds.json')))

X, R, Y = [], [], []
for rec in data.VALIDATION:
    sig, s, l = data.load_record(data.DEFAULT_MITDB, rec)
    _, p = run_record(sig); m = match([f[0] for f in p.features], s)
    for (r, beat, rr), k in zip(p.features, m):
        if k >= 0:
            X.append(beat); R.append(rr); Y.append(1 if l[k] == 'V' else 0)
Y = np.array(Y)


def pick(scores, y):
    best = (-1, None); se80 = None
    for t in np.unique(scores):
        pv = scores > t; tp = (pv & (y == 1)).sum(); fp = (pv & (y == 0)).sum(); fn = ((~pv) & (y == 1)).sum()
        se = tp / max(tp + fn, 1); pp = tp / max(tp + fp, 1); f1 = 2 * se * pp / max(se + pp, 1e-9)
        if f1 > best[0]: best = (f1, int(t))
        if se >= 0.80: se80 = int(t)
    return {'F1': best[1], 'Se80': se80}


# consistency check: the existing AA threshold must be reproduced from the same validation beats
s_aa = np.array([IntEngine(P, 'AA').score(b, r) for b, r in zip(X, R)])
assert pick(s_aa, Y) == thr['AA'], (pick(s_aa, Y), thr['AA'])
for d in designs:
    eng = IntEngine(P, d)
    thr[d] = pick(np.array([eng.score(b, r) for b, r in zip(X, R)]), Y)
    print(d, thr[d])
json.dump(thr, open(os.path.join(ART, 'thresholds.json'), 'w'), indent=1)
