"""1-D CNN PVC classifier: float training model (PyTorch) and a bit-exact integer inference engine in which
every 8x8 multiplication goes through the selected hardware multiplier (rtpvc.multipliers)."""
import numpy as np
import torch
import torch.nn as nn

from .features import WIN
from .multipliers import product_table

K1, C1, S1 = 7, 8, 2
K2, C2, S2 = 5, 16, 2
L1 = (WIN - K1) // S1 + 1
L2 = (L1 - K2) // S2 + 1
H = 16


class PVCNet(nn.Module):
    def __init__(self):
        super().__init__()
        self.c1 = nn.Conv1d(1, C1, K1, S1); self.c2 = nn.Conv1d(C1, C2, K2, S2)
        self.d1 = nn.Linear(C2 + 5, H); self.d2 = nn.Linear(H, 1)

    def forward(self, beat, rr, return_acts=False):
        a1 = torch.relu(self.c1(beat.unsqueeze(1)))
        a2 = torch.relu(self.c2(a1))
        g = a2.mean(dim=2)
        a3 = torch.relu(self.d1(torch.cat([g, rr], dim=1)))
        out = self.d2(a3).squeeze(1)
        return (out, (a1, a2, g, a3)) if return_acts else out


def mults_per_beat():
    return C1 * L1 * K1 + C2 * L2 * C1 * K2 + (C2 + 5) * H + H


# ---------------- integer engine ----------------
def _q(w, s):
    return np.clip(np.round(w / s), -127, 127).astype(np.int32)


class IntEngine:
    """Integer inference. Activations are unsigned 8-bit (0..255), weights signed 8-bit (|w| <= 127).
    Products: |w| x |a| from the 256x256 RTL table, sign applied afterwards. Requantisation between layers
    uses a 32-bit fixed-point scale (acc * M) >> 16, as in standard int8 inference (Jacob et al., 2018)."""

    SHIFT = 16

    def __init__(self, params, design):
        self.p = params; self.T = product_table(design).astype(np.int64); self.design = design

    def _mul(self, w, a):
        p = self.T[np.abs(w), np.abs(a)]
        return np.where((w < 0) ^ (a < 0), -p, p)

    def _requant(self, acc, M):
        return np.clip((acc * M) >> self.SHIFT, 0, 255)

    def score(self, beat, rr):
        """beat: int8[WIN], rr: uint8[5] -> integer logit (int64)."""
        p = self.p; x = beat.astype(np.int64)
        # conv1: windows (L1, K1) x weights (C1, K1)
        idx = np.arange(L1)[:, None] * S1 + np.arange(K1)[None, :]
        win = x[idx]                                                    # (L1, K1)
        acc1 = self._mul(p['w1'][:, None, :], win[None, :, :]).sum(-1) + p['b1'][:, None]   # (C1, L1)
        a1 = self._requant(acc1, p['M1'])
        idx2 = np.arange(L2)[:, None] * S2 + np.arange(K2)[None, :]
        win2 = a1[:, idx2]                                             # (C1, L2, K2)
        acc2 = self._mul(p['w2'][:, None, :, :], win2.transpose(1, 0, 2)[None]).sum((-1, -2)) + p['b2'][:, None]  # (C2, L2)
        a2 = np.maximum(acc2, 0)
        g = np.clip((a2.sum(1) * p['Mg']) >> self.SHIFT, 0, 255)       # global average folded into Mg
        v = np.concatenate([g, rr.astype(np.int64)])
        acc3 = self._mul(p['w3'], v[None, :]).sum(1) + p['b3']
        a3 = self._requant(acc3, p['M3'])
        return int(self._mul(p['w4'], a3).sum() + p['b4'])


def quantize(model, calib_beats, calib_rr):
    """Post-training quantisation with activation scales from calibration data (99.9th percentile)."""
    model.eval()
    with torch.no_grad():
        _, (a1, a2, g, a3) = model(torch.tensor(calib_beats / 127.0, dtype=torch.float32),
                                  torch.tensor(calib_rr / 255.0, dtype=torch.float32), return_acts=True)
    sa1 = float(np.percentile(a1.numpy(), 99.9)) / 255 or 1e-3
    sg = float(np.percentile(g.numpy(), 99.9)) / 255 or 1e-3
    sa3 = float(np.percentile(a3.numpy(), 99.9)) / 255 or 1e-3
    W = {k: v.detach().numpy().astype(np.float64) for k, v in model.state_dict().items()}
    sx, srr = 1 / 127.0, 1 / 255.0
    sw1 = np.abs(W['c1.weight']).max() / 127; sw2 = np.abs(W['c2.weight']).max() / 127
    sw3 = np.abs(W['d1.weight']).max() / 127; sw4 = np.abs(W['d2.weight']).max() / 127
    # d1 input mixes g (scale sg) and rr (scale srr): rescale rr weights into the g domain
    w3 = W['d1.weight'].copy(); w3[:, C2:] *= srr / sg
    sw3 = np.abs(w3).max() / 127
    S = IntEngine.SHIFT
    P = {
        'w1': _q(W['c1.weight'][:, 0, :], sw1), 'b1': np.round(W['c1.bias'] / (sw1 * sx)).astype(np.int64),
        'M1': int(round(2**S * sw1 * sx / sa1)),
        'w2': _q(W['c2.weight'], sw2), 'b2': np.round(W['c2.bias'] / (sw2 * sa1)).astype(np.int64),
        'Mg': int(round(2**S * sw2 * sa1 / (sg * L2))),
        'w3': _q(w3, sw3), 'b3': np.round(W['d1.bias'] / (sw3 * sg)).astype(np.int64),
        'M3': int(round(2**S * sw3 * sg / sa3)),
        'w4': _q(W['d2.weight'][0], sw4), 'b4': int(round(float(W['d2.bias'][0]) / (sw4 * sa3))),
    }
    return {k: (v.astype(np.int64) if isinstance(v, np.ndarray) else v) for k, v in P.items()}


def save_params(path, P):
    np.savez(path, **{k: np.asarray(v) for k, v in P.items()})


def load_params(path):
    z = np.load(path)
    return {k: (z[k].astype(np.int64) if z[k].ndim else int(z[k])) for k in z.files}
