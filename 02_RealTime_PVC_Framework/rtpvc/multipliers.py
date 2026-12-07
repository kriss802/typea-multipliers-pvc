"""Bit-exact Python models of the 8x8 unsigned multipliers in MEJ_RTL_release/rtl/multipliers.

Each model is a gate-level transcription of Optimized_LUT_Apx_Comp_Multiplier.v (and its sub-modules).
`product_table(name)` returns a 256x256 uint16 table T with T[a, b] == RTL product for operands a, b,
so every MAC in the framework can use the hardware multiplier exactly.

Designs: 'EXACT' (true a*b), 'AA' (exact Type-A compressor, carry chain l[]), 'X1', 'X2', 'X3'.
"""
from functools import lru_cache
import numpy as np

# ---------------- leaf cells ----------------
def HA(a, b):                 # Half_Adder.v
    return a ^ b, a & b

def FA(a, b, c):              # Full_Adder.v (two half adders)
    s1, c1 = HA(a, b); s, c2 = HA(s1, c)
    return s, c1 | c2

def EX42(x1, x2, x3, x4, tin):  # Exact_4_2_Compressor.v -> (S, C, Tout)
    s1, tout = FA(x4, x3, x2); S, C = FA(x1, s1, tin)
    return S, C, tout

def TA_HA(a0, a1, b0, b1):    # Type_A_HA.v
    x0, x1 = a0 & b1, a1 & b0
    return x0 ^ x1, x0 & x1

def TA_FA(a0, a1, a2, b0, b1, b2):  # Type_A_FA.v
    x0, x1, x2 = a0 & b2, a1 & b1, a2 & b0
    return x0 ^ x1 ^ x2, (x0 & x1) | ((x0 ^ x1) & x2)

def TA_C_exact(a, b, cin):    # Type_A_Compressor.v -> (sum, carry, cout)
    x0, x1, x2, x3 = a[0] & b[3], a[1] & b[2], a[2] & b[1], a[3] & b[0]
    s0 = x0 ^ x1 ^ x2; cout = (x0 & x1) | ((x0 ^ x1) & x2)
    return s0 ^ x3 ^ cin, (s0 & x3) | ((s0 ^ x3) & cin), cout

def TA_C_x1(a, b):            # Type_A_Appx_Compressor_x1.v
    x0, x1, x2, x3 = a[0] & b[3], a[1] & b[2], a[2] & b[1], a[3] & b[0]
    w0 = x0 | x1
    return w0 ^ x2 ^ x3, (w0 & x2) | ((w0 ^ x2) & x3)

def TA_C_x2(a, b):            # Type_A_Appx_Compressor_x2.v
    x0, x1, x2, x3 = a[0] & b[3], a[1] & b[2], a[2] & b[1], a[3] & b[0]
    w0 = x0 | x1; w1 = (x0 & x1) | x2
    return w0 ^ w1 ^ x3, (w0 & w1) | ((w0 ^ w1) & x3)

def TA_C_x3(a, b):            # Type_A_Appx_Compressor_x3.v
    x0, x1, x2, x3 = a[0] & b[3], a[1] & b[2], a[2] & b[1], a[3] & b[0]
    w0 = x0 | x1; w1 = (x0 & x1) | x2; w2 = ((x0 & x1) & x2) | x3
    return w0 ^ w1 ^ w2, (w0 & w1) | ((w0 ^ w1) & w2)

APPROX = {'X1': TA_C_x1, 'X2': TA_C_x2, 'X3': TA_C_x3}

# operand index sets of the ten Stage-1 compressors (a3..a0 / b3..b0 bit positions), from the RTL
COMP_A = [(0,1,2,3)]*5 + [(1,2,3,4), (2,3,4,5), (3,4,5,6), (4,5,6,7)]
COMP_B = [(3,2,1,0), (4,3,2,1), (5,4,3,2), (6,5,4,3), (7,6,5,4), (7,6,5,4), (7,6,5,4), (7,6,5,4), (7,6,5,4)]
# note: in the RTL ports are listed b3,b2,b1,b0; COMP_B gives (b3,b2,b1,b0) bit indices

def _mult(da, db, design):
    """Gate-level model of Optimized_LUT_Apx_Comp_Multiplier for one operand pair (ints 0..255)."""
    A = [(da >> i) & 1 for i in range(8)]; B = [(db >> i) & 1 for i in range(8)]
    s = [0]*18; c = [0]*18; l = [0]*10
    s[0], c[0] = TA_HA(A[0], A[1], B[0], B[1])
    s[1], c[1] = TA_FA(A[0], A[1], A[2], B[0], B[1], B[2])

    def comp(k, ai, bi, cin):
        a = [A[i] for i in ai]; b3, b2, b1, b0 = (B[i] for i in bi); b = [b0, b1, b2, b3]
        if design == 'AA':
            return TA_C_exact(a, b, cin)
        sm, cr = APPROX[design](a, b); return sm, cr, 0

    for k in range(9):                    # tcx1..tcx9 -> s[2..10]
        cin = l[k-1] if (design == 'AA' and k > 0) else 0
        s[2+k], c[2+k], l[k] = comp(k, COMP_A[k], COMP_B[k], cin)
    s[11], c[11] = TA_FA(A[5], A[6], A[7], B[5], B[6], B[7])
    s[12], c[12] = TA_HA(A[6], A[7], B[6], B[7])
    s[13], c[13] = TA_HA(A[4], A[5], B[0], B[1])
    s[14], c[14] = TA_FA(A[4], A[5], A[6], B[0], B[1], B[2])
    s[15], c[15], l[9] = comp(9, (4,5,6,7), (3,2,1,0), 0)   # tcx10
    s[16], c[16] = TA_FA(A[5], A[6], A[7], B[1], B[2], B[3])
    s[17], c[17] = TA_HA(A[6], A[7], B[2], B[3])
    a0b0, a4b0, a7b3, a7b7 = A[0] & B[0], A[4] & B[0], A[7] & B[3], A[7] & B[7]

    x = [0]*13; y = [0]*13; m = [0]*12; n = [0]*13; P = [0]*16
    x[0], y[0] = HA(s[1], c[0])
    x[1], y[1] = HA(s[2], c[1])
    x[2], y[2] = FA(s[3], c[2], a4b0)
    x[3], y[3] = FA(s[4], c[3], s[13])
    x[4], y[4], m[0] = EX42(s[5], c[4], s[14], c[13], 0)
    x[5], y[5], m[1] = EX42(s[6], c[5], s[15], c[14], m[0])
    x[6], y[6], m[2] = EX42(s[7], c[6], s[16], c[15], m[1])
    x[7], y[7], m[3] = EX42(s[8], c[7], s[17], c[16], m[2])
    x[8], y[8], m[4] = EX42(s[9], c[8], a7b3, c[17], m[3])
    x[9], y[9] = FA(s[10], c[9], m[4])
    x[10], y[10] = FA(s[11], c[10], l[8] if design == 'AA' else 0)
    x[11], y[11] = HA(s[12], c[11])
    x[12], y[12] = HA(a7b7, c[12])
    P[0], P[1], P[2] = a0b0, s[0], x[0]
    P[3], n[0] = HA(x[1], y[0])
    P[4], n[1] = FA(x[2], y[1], n[0])
    P[5], n[2] = FA(x[3], y[2], n[1])
    P[6], n[3] = FA(x[4], y[3], n[2])
    P[7], n[4] = FA(x[5], y[4], n[3])
    P[8], n[5], m[5] = EX42(x[6], y[5], n[4], l[9] if design == 'AA' else 0, 0)
    P[9], n[6], m[6] = EX42(x[7], y[6], n[5], m[5], 0)
    P[10], n[7], m[7] = EX42(x[8], y[7], n[6], m[6], 0)
    P[11], n[8], m[8] = EX42(x[9], y[8], n[7], m[7], 0)
    P[12], n[9], m[9] = EX42(x[10], y[9], n[8], m[8], 0)
    P[13], n[10], m[10] = EX42(x[11], y[10], n[9], m[9], 0)
    P[14], n[11], m[11] = EX42(x[12], y[11], n[10], m[10], 0)
    P[15], n[12] = FA(y[12], n[11], m[11])
    return sum(bit << i for i, bit in enumerate(P))

DESIGNS = ('EXACT', 'AA', 'X1', 'X2', 'X3')

@lru_cache(maxsize=None)
def product_table(design):
    """256x256 uint16 table of RTL products. design in DESIGNS or PUBLISHED."""
    if design == 'EXACT':
        a = np.arange(256, dtype=np.uint32)
        return np.outer(a, a).astype(np.uint16)
    if design in PUBLISHED:
        return _published_table(design)
    T = np.zeros((256, 256), dtype=np.uint16)
    for a in range(256):
        for b in range(256):
            T[a, b] = _mult(a, b, design)
    return T

# ---------------- published compressors placed in the same ten Stage-1 positions ----------------
# Logic as re-implemented in the manuscript (Section VI-D): VK = Venkatachalam & Ko (2017), as drawn by Wu et al. (2024);
# PAC1/PAC2 = Krishna Prashanth & Nithish Kumar (2026). Everything after Stage 1 is exact, so
#   P = a*b - sum_k 2^col_k * (exact4_k - approx4_k),   x_i = a[a0+i] & b[b0-i]
PUBLISHED = ('VK', 'PAC1', 'PAC2')
_COMPS = [(0, 3), (0, 4), (0, 5), (0, 6), (0, 7), (1, 7), (2, 7), (3, 7), (4, 7), (4, 3)]

def _comp_value(name, x0, x1, x2, x3):
    if name == 'exact': return x0 + x1 + x2 + x3
    if name == 'X1':
        w0 = x0 | x1; return (w0 ^ x2 ^ x3) + 2 * ((w0 & x2) | ((w0 ^ x2) & x3))
    if name == 'X2':
        w0 = x0 | x1; w1 = (x0 & x1) | x2; return (w0 ^ w1 ^ x3) + 2 * ((w0 & w1) | ((w0 ^ w1) & x3))
    if name == 'X3':
        w0 = x0 | x1; w1 = (x0 & x1) | x2; w2 = (x0 & x1 & x2) | x3
        return (w0 ^ w1 ^ w2) + 2 * ((w0 & w1) | ((w0 ^ w1) & w2))
    if name == 'VK':
        return ((x0 ^ x1) | (x2 ^ x3) | (x0 & x1 & x2 & x3)) + 2 * ((x0 & x1) | (x2 & x3))
    if name == 'PAC1':
        return (x1 | x2 | x3) + 2 * x0
    if name == 'PAC2':
        return (x2 & x3) + 2 * (x0 | x1)
    raise ValueError(name)

def error_model_table(name):
    """Products from the Stage-1 error model (valid because Stages 2-3 are exact); 16-bit wrap as in hardware."""
    A, B = np.meshgrid(np.arange(256), np.arange(256), indexing='ij'); A = A.astype(np.int64); B = B.astype(np.int64)
    err = np.zeros_like(A)
    for a0, b0 in _COMPS:
        xs = [((A >> (a0 + i)) & 1) & ((B >> (b0 - i)) & 1) for i in range(4)]
        err += (_comp_value('exact', *xs) - _comp_value(name, *xs)) << (a0 + b0)
    return np.mod(A * B - err, 1 << 16).astype(np.uint16)

@lru_cache(maxsize=None)
def _published_table(name):
    return error_model_table(name)

def error_metrics(design):
    T = product_table(design).astype(np.int64); E = product_table('EXACT').astype(np.int64)
    ed = T - E; nz = E > 0
    return {'ER': float((ed != 0).mean()), 'MED': float(np.abs(ed).mean()),
            'NMED': float(np.abs(ed).mean() / (255 * 255)),
            'MRED': float((np.abs(ed[nz]) / E[nz]).mean()), 'maxED': int(np.abs(ed).max()),
            'bias': float(ed.mean())}

def signed_mul(w, x, design):
    """Signed int8 x int8 product through the unsigned 8x8 hardware multiplier (sign-magnitude):
    |w|*|x| from the RTL table, sign applied afterwards. |-128| is saturated to 127."""
    T = product_table(design)
    aw = np.minimum(np.abs(w.astype(np.int32)), 127); ax = np.minimum(np.abs(x.astype(np.int32)), 127)
    p = T[aw, ax].astype(np.int32)
    return np.where((w < 0) ^ (x < 0), -p, p)
