"""Train the 1-D CNN on DS1 beats produced by the *same* streaming detector and featurizer used at test time,
quantise it to int8, and choose integer thresholds per multiplier on the four DS1 validation records.

    python scripts/train.py --mitdb "G:/.../Datasets/MIT-BIH/mitbih_database"
"""
import argparse, json, os, sys, time
import numpy as np
import torch
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from rtpvc import data
from rtpvc.pipeline import run_record
from rtpvc.metrics import match
from rtpvc.model import PVCNet, quantize, IntEngine, save_params
from rtpvc.multipliers import DESIGNS

ap = argparse.ArgumentParser()
ap.add_argument('--mitdb', default=data.DEFAULT_MITDB)
ap.add_argument('--out', default=os.path.join(os.path.dirname(__file__), '..', 'artifacts'))
ap.add_argument('--epochs', type=int, default=40)
args = ap.parse_args()
os.makedirs(args.out, exist_ok=True)
torch.manual_seed(42); np.random.seed(42)


def beats_of(records):
    X, R, Y, REC = [], [], [], []
    for rec in records:
        sig, s, l = data.load_record(args.mitdb, rec)
        _, p = run_record(sig)                                  # detector + featurizer only, no classifier
        rs = np.array([f[0] for f in p.features]); m = match(rs, s)
        for (r, beat, rr), k in zip(p.features, m):
            if k < 0:                                           # false detection: not used for training
                continue
            X.append(beat); R.append(rr); Y.append(1 if l[k] == 'V' else 0); REC.append(rec)
        print(f'  {rec}: {len(p.features)} beats, V={sum(1 for k in m if k >= 0 and l[k] == "V")}', flush=True)
    return np.array(X), np.array(R), np.array(Y), np.array(REC)


t0 = time.time()
print('Extracting DS1 training beats (streaming detector)...'); Xtr, Rtr, Ytr, _ = beats_of(data.TRAIN)
print('Extracting DS1 validation beats...'); Xva, Rva, Yva, _ = beats_of(data.VALIDATION)
print(f'train {len(Ytr)} beats ({Ytr.sum()} V), val {len(Yva)} ({Yva.sum()} V), {time.time()-t0:.0f}s')

model = PVCNet(); opt = torch.optim.Adam(model.parameters(), lr=2e-3, weight_decay=1e-4)
xb = torch.tensor(Xtr / 127.0, dtype=torch.float32); rb = torch.tensor(Rtr / 255.0, dtype=torch.float32)
yb = torch.tensor(Ytr, dtype=torch.float32)
lossf = torch.nn.BCEWithLogitsLoss(pos_weight=torch.tensor((len(Ytr) - Ytr.sum()) / max(Ytr.sum(), 1)))
for ep in range(args.epochs):
    model.train(); perm = torch.randperm(len(yb))
    for i in range(0, len(yb), 256):
        idx = perm[i:i + 256]; opt.zero_grad()
        loss = lossf(model(xb[idx], rb[idx]), yb[idx]); loss.backward(); opt.step()
    if ep % 10 == 9:
        print(f'  epoch {ep+1}: loss {loss.item():.4f}')
torch.save(model.state_dict(), os.path.join(args.out, 'pvcnet_float.pt'))

P = quantize(model, Xtr[np.random.choice(len(Xtr), min(5000, len(Xtr)), replace=False)],
             Rtr[np.random.choice(len(Rtr), min(5000, len(Rtr)), replace=False)])
save_params(os.path.join(args.out, 'pvcnet_int8.npz'), P)


def pick_thresholds(scores, y):
    """F1-optimal threshold, and the most specific threshold with sensitivity >= 80% (as in the paper)."""
    order = np.unique(scores); best = (-1, None); se80 = None
    for t in order:
        pv = scores > t; tp = (pv & (y == 1)).sum(); fp = (pv & (y == 0)).sum(); fn = ((~pv) & (y == 1)).sum()
        se = tp / max(tp + fn, 1); pp = tp / max(tp + fp, 1); f1 = 2 * se * pp / max(se + pp, 1e-9)
        if f1 > best[0]: best = (f1, int(t))
        if se >= 0.80: se80 = int(t)
    return {'F1': best[1], 'Se80': se80}


thr = {}
for d in DESIGNS:
    eng = IntEngine(P, d)
    s = np.array([eng.score(b, r) for b, r in zip(Xva, Rva)])
    thr[d] = pick_thresholds(s, Yva)
    print(f'  {d}: thresholds {thr[d]}')
json.dump(thr, open(os.path.join(args.out, 'thresholds.json'), 'w'), indent=1)
print(f'done in {time.time()-t0:.0f}s -> {os.path.abspath(args.out)}')
