"""Causal beat features: an int8 beat window and five uint8 RR features (same definitions as the paper's
RR-augmented decision stage: one LSB of pre/post = 4 samples = 11.1 ms, avg = causal EMA (1/8) of pre,
updated after use, ratios in Q4.4)."""
import numpy as np

FS = 360
PRE, POST = int(0.25 * FS), int(0.30 * FS)   # 90 samples before R, 108 after
DOWN = 2
WIN = (PRE + POST) // DOWN                    # 99 samples per beat after decimation


def sat8(v):
    return int(min(255, max(0, v)))


class BeatFeaturizer:
    """Turns a stream of R peaks into features. A beat k is complete when R_{k+1} is known (post-RR)."""

    def __init__(self):
        self.avg = None; self.amp = None

    def beat_window(self, raw, r):
        """raw: array covering at least [r-PRE, r+POST). Returns int8 vector of length WIN."""
        seg = raw[r - PRE:r + POST].astype(np.float64)
        seg = seg - np.median(seg)
        amp = abs(seg[PRE]) if abs(seg[PRE]) > 1 else 1.0
        if self.amp is None:
            self.amp = amp
        x = seg / self.amp * 64.0                # causal gain: EMA of earlier R amplitudes
        self.amp = 0.875 * self.amp + 0.125 * amp
        x = x[:WIN * DOWN].reshape(WIN, DOWN).mean(axis=1)
        return np.clip(np.round(x), -127, 127).astype(np.int8)

    def rr_features(self, r_prev, r, r_next):
        pre = (r - r_prev) // 4; post = (r_next - r) // 4
        pre8, post8 = sat8(pre), sat8(post)
        if self.avg is None:
            self.avg = pre8
        avg8 = sat8(self.avg)
        ratio_pa = sat8((pre8 << 4) // max(avg8, 1))      # Q4.4
        ratio_qp = sat8((post8 << 4) // max(pre8, 1))     # Q4.4
        self.avg = self.avg + (pre8 - self.avg) / 8.0      # update after use
        return np.array([pre8, post8, avg8, ratio_pa, ratio_qp], dtype=np.uint8)
