"""AAMI EC57-style evaluation of streamed decisions against reference annotations (150 ms matching window)."""
import numpy as np

TOL = 54   # 150 ms at 360 Hz


def match(det_r, ref_s):
    """Greedy nearest matching. Returns ref index for each detection (or -1)."""
    det_r = np.asarray(det_r); ref_s = np.asarray(ref_s); out = -np.ones(len(det_r), dtype=int)
    if len(det_r) == 0 or len(ref_s) == 0:
        return out
    j = np.searchsorted(ref_s, det_r)
    used = np.zeros(len(ref_s), bool)
    for i, (r, k) in enumerate(zip(det_r, j)):
        cands = [c for c in (k - 1, k) if 0 <= c < len(ref_s) and not used[c] and abs(ref_s[c] - r) <= TOL]
        if cands:
            c = min(cands, key=lambda c: abs(ref_s[c] - r)); out[i] = c; used[c] = True
    return out


def confusion(pred_v, ref_labels, m, n_ref_v_total):
    """pred_v: bool per detection; ref_labels: AAMI labels of reference beats; m: match indices.
    Missed reference V beats count as FN; unmatched detections predicted V count as FP."""
    tp = fp = 0
    for pv, k in zip(pred_v, m):
        is_v = k >= 0 and ref_labels[k] == 'V'
        if pv and is_v: tp += 1
        elif pv: fp += 1
    fn = n_ref_v_total - tp
    tn = sum(1 for pv, k in zip(pred_v, m) if not pv and not (k >= 0 and ref_labels[k] == 'V'))
    return dict(tp=tp, fp=fp, fn=fn, tn=tn)


def scores(c):
    tp, fp, fn, tn = c['tp'], c['fp'], c['fn'], c['tn']
    se = tp / (tp + fn) if tp + fn else float('nan'); pp = tp / (tp + fp) if tp + fp else float('nan')
    sp = tn / (tn + fp) if tn + fp else float('nan')
    f1 = 2 * se * pp / (se + pp) if se == se and pp == pp and se + pp else float('nan')
    return dict(Se=se, PP=pp, Sp=sp, F1=f1)


def bootstrap_ci(per_record, n=2000, seed=42):
    """per_record: list of confusion dicts. Percentile bootstrap over records for Se and +P."""
    rng = np.random.default_rng(seed); arr = np.array([[c['tp'], c['fp'], c['fn']] for c in per_record], float)
    se, pp = [], []
    for _ in range(n):
        s = arr[rng.integers(0, len(arr), len(arr))].sum(0)
        se.append(s[0] / (s[0] + s[2]) if s[0] + s[2] else np.nan); pp.append(s[0] / (s[0] + s[1]) if s[0] + s[1] else np.nan)
    return dict(Se=np.nanpercentile(se, [2.5, 97.5]).tolist(), PP=np.nanpercentile(pp, [2.5, 97.5]).tolist())
