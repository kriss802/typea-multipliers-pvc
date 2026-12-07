"""Real-time PVC pipeline: raw ECG chunks -> streaming QRS detection -> causal beat features ->
integer 1-D CNN on the selected hardware multiplier(s) -> one decision per beat, with latency bookkeeping."""
import time
from dataclasses import dataclass, field
import numpy as np

from .qrs import OnlineQRS, FS
from .features import BeatFeaturizer, PRE, POST


@dataclass
class Decision:
    r: int                      # R-peak sample index
    emitted_at: int             # last input sample index when the decision was produced
    scores: dict = field(default_factory=dict)      # design -> integer logit
    labels: dict = field(default_factory=dict)      # design -> 'V' / 'N'
    compute_s: float = 0.0      # wall-clock compute for all designs (Python reference implementation)

    @property
    def latency_s(self):
        return (self.emitted_at - self.r) / FS


class RealTimePipeline:
    def __init__(self, engines=None, thresholds=None, keep_s=4):
        self.qrs = OnlineQRS(); self.feat = BeatFeaturizer()
        self.engines = engines or {}; self.thr = thresholds or {}
        self.buf = np.zeros(0, dtype=np.int32); self.base = 0; self.n = 0; self.keep = keep_s * FS
        self.peaks = []             # confirmed R peaks not yet classified (need R_{k+1} and r+POST samples)
        self.prev_r = None
        self.features = []          # (r, beat int8, rr uint8) for every classified beat (training / analysis)

    def push(self, chunk):
        chunk = np.asarray(chunk, dtype=np.int32)
        self.buf = np.concatenate([self.buf, chunk]); self.n += len(chunk)
        self.peaks += [r for r, _ in self.qrs.push(chunk)]
        out = []
        self.peaks.sort()
        while self.peaks and self.peaks[0] - PRE < self.base:   # window already left the buffer (late search-back
            self.prev_r = self.peaks.pop(0); self.skipped = getattr(self, 'skipped', 0) + 1   # or record start): skip
        while len(self.peaks) >= 2 and self.peaks[0] + POST <= self.n:
            r, r_next = self.peaks[0], self.peaks[1]
            if self.prev_r is None:                    # the first beat has no pre-RR: use it only as history
                self.prev_r = r; self.peaks.pop(0); continue
            beat = self.feat.beat_window(self._slice(r), PRE)   # slice starts at r - PRE, so R sits at index PRE
            rr = self.feat.rr_features(self.prev_r, r, r_next)
            self.features.append((r, beat, rr))
            d = Decision(r=r, emitted_at=self.n - 1)
            t0 = time.perf_counter()
            for name, eng in self.engines.items():
                s = eng.score(beat, rr); d.scores[name] = s
                d.labels[name] = 'V' if s > self.thr.get(name, 0) else 'N'
            d.compute_s = time.perf_counter() - t0
            out.append(d); self.prev_r = r; self.peaks.pop(0)
        keep = self.n - self.keep
        if keep > self.base:
            self.buf = self.buf[keep - self.base:]; self.base = keep
        return out

    def _slice(self, r):
        return self.buf[r - PRE - self.base:r + POST - self.base]


def run_record(sig, engines=None, thresholds=None, chunk=36, realtime=False):
    """Stream one record through the pipeline in chunks of `chunk` samples (36 = 100 ms).
    realtime=True sleeps so that samples arrive at 360 Hz (demonstration mode)."""
    p = RealTimePipeline(engines, thresholds); out = []
    t_start = time.perf_counter()
    for i in range(0, len(sig), chunk):
        out += p.push(sig[i:i + chunk])
        if realtime:
            lag = (i + chunk) / FS - (time.perf_counter() - t_start)
            if lag > 0:
                time.sleep(lag)
    return out, p
