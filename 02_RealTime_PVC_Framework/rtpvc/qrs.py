"""Streaming (causal) QRS detector after Pan & Tompkins (1985), for 360 Hz ECG.

push(chunk) consumes raw ADC samples in arbitrary chunk sizes and returns the R peaks confirmed so far as
(r_index, confirm_index) pairs: r_index is the R-peak sample, confirm_index the last sample that had arrived
when the peak was confirmed, so (confirm_index - r_index) / FS is the detection latency.
Only past samples plus a fixed look-ahead of LOOKAHEAD samples are used.
"""
import numpy as np
from scipy.signal import butter, lfilter, lfilter_zi

FS = 360
MWI = int(0.150 * FS)          # 150 ms moving-window integration
REFRACT = int(0.200 * FS)      # 200 ms refractory period
LOOKAHEAD = int(0.200 * FS)    # a peak is confirmed when it is the maximum of +-200 ms of the MWI signal
R_SEARCH = int(0.150 * FS)     # R-peak refinement window behind the MWI peak


class OnlineQRS:
    def __init__(self, fs=FS):
        assert fs == FS
        self.b, self.a = butter(2, [5 / (fs / 2), 15 / (fs / 2)], btype='band')
        self.zi = None
        self.n = 0                               # absolute index of the next incoming sample
        self.raw = np.zeros(0); self.mwi = np.zeros(0); self.base = 0   # buffers, base = abs index of buffer[0]
        self.dhist = np.zeros(4); self.sqhist = np.zeros(MWI - 1)
        self.next_check = 0                      # first abs index not yet examined for peaks
        self.spki = self.npki = None; self.thr1 = None
        self.last_qrs = -10**9; self.rr = []; self.noise_peaks = []   # (idx, value) since the last QRS
        self.init_buf = []

    # ---------- signal chain ----------
    def _process(self, x):
        x = x.astype(np.float64)
        if self.zi is None:
            self.zi = lfilter_zi(self.b, self.a) * x[0]
        bp, self.zi = lfilter(self.b, self.a, x, zi=self.zi)
        h = np.concatenate([self.dhist, bp]); self.dhist = h[-4:]
        der = (2 * h[4:] + h[3:-1] - h[1:-3] - 2 * h[:-4]) / 8.0
        sq = der * der
        h2 = np.concatenate([self.sqhist, sq]); self.sqhist = h2[-(MWI - 1):]
        c = np.cumsum(np.concatenate([[0.0], h2]))
        return (c[MWI:] - c[:-MWI]) / MWI

    def push(self, chunk):
        chunk = np.asarray(chunk)
        self.raw = np.concatenate([self.raw, chunk]); self.mwi = np.concatenate([self.mwi, self._process(chunk)])
        self.n += len(chunk)
        out = []
        if self.spki is None:                    # 2-s learning phase
            if self.n < 2 * FS:
                return out
            self.spki = 0.25 * self.mwi.max(); self.npki = 0.5 * self.mwi.mean()
            self.thr1 = self.npki + 0.25 * (self.spki - self.npki)
        last = self.n - 1 - LOOKAHEAD            # newest index that can be confirmed now
        for i in range(max(self.next_check, self.base + LOOKAHEAD), last + 1):
            j = i - self.base; v = self.mwi[j]
            if v <= 0 or v < self.mwi[j - LOOKAHEAD:j + LOOKAHEAD + 1].max():
                continue
            self._classify_peak(i, v, out)
        self.next_check = last + 1
        self._searchback(out)
        self._watchdog()
        keep = self.n - 4 * FS                   # keep 4 s of history
        if keep > self.base:
            cut = keep - self.base; self.raw = self.raw[cut:]; self.mwi = self.mwi[cut:]; self.base = keep
        return out

    def _watchdog(self):
        """If no QRS has been accepted for max(2 s, 1.66 x mean RR), halve the signal level estimate.
        Recovers from thresholds inflated by artifacts (e.g. at start-up or after a noise burst)."""
        now = self.next_check - 1
        since = max(self._last_peak_idx(), getattr(self, 'watch_from', 0))
        limit = max(2 * FS, 1.66 * np.mean(self.rr)) if self.rr else 2 * FS
        if now - since > limit:
            self.spki = max(0.5 * self.spki, self.npki)
            self.thr1 = self.npki + 0.25 * (self.spki - self.npki)
            self.watch_from = now

    # ---------- decision logic ----------
    def _refine(self, i):
        lo = max(i - R_SEARCH - MWI // 2, self.base); hi = max(lo + 1, i - MWI // 4)
        seg = self.raw[lo - self.base:hi - self.base]
        base = np.median(self.raw[max(0, lo - self.base - FS // 2):hi - self.base])
        return lo + int(np.argmax(np.abs(seg - base)))

    def _accept(self, i, v, out, weight=0.125):
        r = self._refine(i)
        if self.last_qrs > 0:
            self.rr.append(r - self.last_qrs); self.rr = self.rr[-8:]
        self.last_qrs = r; self.spki = weight * v + (1 - weight) * self.spki
        self.noise_peaks = []
        self.thr1 = self.npki + 0.25 * (self.spki - self.npki)
        out.append((r, self.n - 1))

    def _classify_peak(self, i, v, out):
        if i - self._last_peak_idx() < REFRACT:
            return
        if v > self.thr1:
            self._accept(i, v, out)
        else:
            self.npki = 0.125 * v + 0.875 * self.npki
            self.thr1 = self.npki + 0.25 * (self.spki - self.npki)
            self.noise_peaks.append((i, v))

    def _last_peak_idx(self):
        # MWI index of the last accepted QRS is approximately R + MWI/2; use R for the refractory test
        return self.last_qrs + MWI // 2

    def _searchback(self, out):
        if len(self.rr) < 2 or not self.noise_peaks:
            return
        rr_avg = np.mean(self.rr)
        if (self.next_check - 1) - self._last_peak_idx() > 1.66 * rr_avg:
            cand = [(i, v) for i, v in self.noise_peaks if v > 0.5 * self.thr1 and i - self._last_peak_idx() >= REFRACT]
            if cand:
                i, v = max(cand, key=lambda t: t[1])
                if i >= self.base + R_SEARCH + MWI:
                    self._accept(i, v, out, weight=0.25)
