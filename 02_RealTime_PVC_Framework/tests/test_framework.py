"""Self-checks. Run: python tests/test_framework.py"""
import json, os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from rtpvc.multipliers import error_metrics, product_table
from rtpvc.qrs import OnlineQRS

ROOT = os.path.dirname(os.path.abspath(__file__))
REF = os.path.join(ROOT, '..', '..', '01_RTL_and_Verification', 'verification', 'equivalence_results.json')


def test_multipliers_match_rtl():
    """Python gate-level models reproduce the exhaustive RTL simulation results (Table 3 of the paper)."""
    if not os.path.exists(REF):
        print('skip: RTL reference results not found'); return
    ref = json.load(open(REF))
    for d in ('AA', 'X1', 'X2', 'X3'):
        m = error_metrics(d)
        for k in ('ER', 'MED', 'NMED', 'MRED', 'maxED', 'bias'):
            assert abs(m[k] - ref[d][k]) < 1e-12, (d, k, m[k], ref[d][k])
    assert (product_table('AA') == product_table('EXACT')).all()
    assert (product_table('X1').astype(int) <= product_table('EXACT').astype(int)).all()   # one-sided error
    print('ok: multipliers bit-exact vs RTL results; error is one-sided')


def test_qrs_synthetic():
    """Streaming detector finds beats in a synthetic 72-bpm ECG regardless of chunk size."""
    fs, n = 360, 360 * 30
    t = np.arange(n); x = np.full(n, 1024.0)
    beats = np.arange(400, n - 200, 300)
    for b in beats:
        x += 300 * np.exp(-0.5 * ((t - b) / 4.0) ** 2)
    for chunk in (1, 36, 360):
        q = OnlineQRS(); R = []
        for i in range(0, n, chunk):
            R += [r for r, _ in q.push(x[i:i + chunk].astype(np.int32))]
        R = np.array(R); found = sum(np.abs(R - b).min() <= 5 for b in beats if b > 2 * fs)
        assert found >= len([b for b in beats if b > 2 * fs]) - 1, (chunk, found)
    print('ok: streaming QRS detector, chunk sizes 1/36/360')


if __name__ == '__main__':
    test_multipliers_match_rtl(); test_qrs_synthetic()
