"""Real-time case study: stream test records sample-chunk by sample-chunk through the pipeline with every
multiplier design in the loop, and report AAMI-style metrics, latency, compute time and multiplier energy.

    python scripts/run_realtime.py --dataset mitdb            # MIT-BIH DS2 (inter-patient test set)
    python scripts/run_realtime.py --dataset incart           # INCART cross-database test (no re-training)
    python scripts/run_realtime.py --dataset mitdb --records 208 --realtime   # live-speed demo, one record
"""
import argparse, csv, json, os, sys, time
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from rtpvc import data
from rtpvc.pipeline import run_record
from rtpvc.metrics import match, confusion, scores, bootstrap_ci
from rtpvc.model import IntEngine, load_params, mults_per_beat
from rtpvc.multipliers import DESIGNS as OWN, PUBLISHED

# Zynq-7020 post-route dynamic energy per multiplication (pJ), Table II of the manuscript (Vivado estimates)
PJ_PER_MULT = {'EXACT': 16.6, 'AA': 16.7, 'X1': 12.4, 'X2': 13.4, 'X3': 14.0,
               'VK': 12.4, 'PAC1': 9.6, 'PAC2': 8.9}   # Table VI dynamic power at 100 MHz / 100 MHz
NAMES = {'EXACT': 'Exact LUT (FA/HA)', 'AA': 'Exact-compressor', 'X1': 'X1', 'X2': 'X2', 'X3': 'X3',
         'VK': 'VK [26]', 'PAC1': 'PAC1 [29]', 'PAC2': 'PAC2 [29]'}

ap = argparse.ArgumentParser()
ap.add_argument('--dataset', choices=['mitdb', 'incart'], default='mitdb')
ap.add_argument('--mitdb', default=data.DEFAULT_MITDB)
ap.add_argument('--incart', default=data.DEFAULT_INCART)
ap.add_argument('--records', nargs='*')
ap.add_argument('--chunk', type=int, default=36, help='samples per push (36 = 100 ms)')
ap.add_argument('--realtime', action='store_true', help='pace input at 360 Hz (demo)')
ap.add_argument('--artifacts', default=os.path.join(os.path.dirname(__file__), '..', 'artifacts'))
ap.add_argument('--out', default=os.path.join(os.path.dirname(__file__), '..', 'results'))
args = ap.parse_args()
os.makedirs(args.out, exist_ok=True)

P = load_params(os.path.join(args.artifacts, 'pvcnet_int8.npz'))
THR = json.load(open(os.path.join(args.artifacts, 'thresholds.json')))
DESIGNS = [d for d in OWN + PUBLISHED if d in THR]
engines = {d: IntEngine(P, d) for d in DESIGNS}
if args.dataset == 'mitdb':
    records = [int(r) for r in args.records] if args.records else data.DS2
    loader = lambda r: data.load_record(args.mitdb, r)
else:
    records = args.records or data.INCART
    loader = lambda r: data.load_incart(args.incart, r)

ops = ['F1', 'Se80']
per_rec = {(d, o): [] for d in DESIGNS for o in ops}
changed = {d: 0 for d in DESIGNS}; changed_rethr = {d: 0 for d in DESIGNS}
qrs_tp = qrs_fp = qrs_fn = 0; lat = []; comp = []; n_beats = 0; rows = []
t_all = time.time(); audio_s = 0.0
for rec in records:
    sig, s, l = loader(rec); audio_s += len(sig) / 360
    t0 = time.time()
    dec, _ = run_record(sig, engines, {d: THR[d]['F1'] for d in DESIGNS}, chunk=args.chunk, realtime=args.realtime)
    wall = time.time() - t0
    r = np.array([x.r for x in dec]); m = match(r, s)
    det_all = match(r, s)
    qrs_tp += int((det_all >= 0).sum()); qrs_fp += int((det_all < 0).sum()); qrs_fn += len(s) - int((det_all >= 0).sum())
    nv = int((l == 'V').sum())
    lat += [x.latency_s for x in dec]; comp += [x.compute_s / len(DESIGNS) for x in dec]; n_beats += len(dec)
    sc = {d: np.array([x.scores[d] for x in dec]) for d in DESIGNS}
    ref_lab = sc['AA'] > THR['AA']['F1']
    for d in DESIGNS:
        changed[d] += int(((sc[d] > THR['AA']['F1']) != ref_lab).sum())          # same threshold as exact-compressor
        changed_rethr[d] += int(((sc[d] > THR[d]['F1']) != ref_lab).sum())      # own re-chosen threshold
        for o in ops:
            c = confusion(sc[d] > THR[d][o], l, m, nv); per_rec[(d, o)].append(c)
            rows.append(dict(record=rec, design=d, op=o, ref_beats=len(s), ref_V=nv, detections=len(dec), **c))
    print(f'{rec}: {len(s)} ref beats ({nv} V), {len(dec)} decisions, {wall:.1f}s for {len(sig)/360:.0f}s of ECG', flush=True)

summary = {'dataset': args.dataset, 'records': [str(r) for r in records], 'chunk_samples': args.chunk,
           'qrs': {'Se': qrs_tp / (qrs_tp + qrs_fn), 'PP': qrs_tp / (qrs_tp + qrs_fp), 'tp': qrs_tp, 'fp': qrs_fp, 'fn': qrs_fn},
           'latency_s': {'median': float(np.median(lat)), 'p95': float(np.percentile(lat, 95)), 'max': float(np.max(lat))},
           'compute_ms_per_beat_per_design': {'median': 1e3 * float(np.median(comp)), 'p95': 1e3 * float(np.percentile(comp, 95))},
           'real_time_factor': (time.time() - t_all) / audio_s,
           'mults_per_beat': mults_per_beat(), 'beats': n_beats, 'designs': {}}
for d in DESIGNS:
    e = {'name': NAMES[d], 'energy_nJ_per_beat': mults_per_beat() * PJ_PER_MULT[d] / 1e3,
         'decisions_changed_vs_exact_compressor_same_threshold': changed[d],
         'decisions_changed_vs_exact_compressor_own_threshold': changed_rethr[d], 'thresholds': THR[d]}
    for o in ops:
        tot = {k: sum(c[k] for c in per_rec[(d, o)]) for k in ('tp', 'fp', 'fn', 'tn')}
        e[o] = {**tot, **scores(tot), 'CI95': bootstrap_ci(per_rec[(d, o)])}
    summary['designs'][d] = e

tag = f'{args.dataset}' + ('_realtime' if args.realtime else '')
json.dump(summary, open(os.path.join(args.out, f'summary_{tag}.json'), 'w'), indent=1)
with open(os.path.join(args.out, f'per_record_{tag}.csv'), 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)

L = [f'# Real-time PVC case study: {args.dataset.upper()} ({len(records)} records, {n_beats} beats)\n',
     f"QRS detection (streaming): Se {100*summary['qrs']['Se']:.2f}%, +P {100*summary['qrs']['PP']:.2f}%  ",
     f"Decision latency after the R peak: median {summary['latency_s']['median']*1e3:.0f} ms, 95th pct {summary['latency_s']['p95']*1e3:.0f} ms  ",
     f"Integer inference (Python reference): {summary['compute_ms_per_beat_per_design']['median']:.2f} ms/beat/design; whole run at {summary['real_time_factor']:.3f}x real time (all 5 designs)  ",
     f"Multiplications per beat: {mults_per_beat()}\n",
     '| Design | Op. point | Se (%) [95% CI] | +P (%) [95% CI] | Sp (%) | F1 | Changed (same thr.) | Changed (own thr.) | Mult. energy (nJ/beat) |',
     '|---|---|---|---|---|---|---|---|---|']
for d in DESIGNS:
    e = summary['designs'][d]
    for o in ops:
        x = e[o]; ci = x['CI95']
        L.append(f"| {NAMES[d]} | {o} | {100*x['Se']:.1f} [{100*ci['Se'][0]:.1f}, {100*ci['Se'][1]:.1f}] | {100*x['PP']:.1f} [{100*ci['PP'][0]:.1f}, {100*ci['PP'][1]:.1f}] | "
                 f"{100*x['Sp']:.1f} | {x['F1']:.3f} | {e['decisions_changed_vs_exact_compressor_same_threshold'] if o=='F1' else ''} | "
                 f"{e['decisions_changed_vs_exact_compressor_own_threshold'] if o=='F1' else ''} | {e['energy_nJ_per_beat']:.1f} |")
L.append('\nEnergy is multiplier-only dynamic energy from the Zynq-7020 post-route estimates (Table II), not a measurement.')
open(os.path.join(args.out, f'summary_{tag}.md'), 'w', encoding='utf-8').write('\n'.join(L))
print('\n'.join(L))
