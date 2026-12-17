"""Plain black-on-white block diagrams for Fig. 1 (multiplier) and Fig. 4 (RT-PVC)."""
import sys
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

OUT = sys.argv[1]
plt.rcParams.update({'font.family': 'DejaVu Sans', 'font.size': 10})


def box(ax, x, y, w, h, text, dashed=False, bold=False, lw=1.2):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle='round,pad=0,rounding_size=0.06',
                                fc='white', ec='black', lw=lw, ls=(0, (4, 2)) if dashed else '-'))
    ax.text(x + w / 2, y + h / 2, text, ha='center', va='center', linespacing=1.35,
            fontweight='bold' if bold else 'normal')


def arrow(ax, p, q):
    ax.annotate('', xy=q, xytext=p,
                arrowprops=dict(arrowstyle='-|>', color='black', lw=1.1, mutation_scale=11,
                                shrinkA=0, shrinkB=0))


def canvas(w, h):
    fig, ax = plt.subplots(figsize=(w, h))
    ax.set_xlim(0, w); ax.set_ylim(0, h); ax.axis('off')
    fig.subplots_adjust(0, 0, 1, 1)
    return fig, ax


# ---------- Fig. 1: multiplier structure ----------
fig, ax = canvas(10, 2.6)
y, h = 0.75, 1.3
B = [(0.15, 1.45, 'Operands\na[7:0], b[7:0]\n(registered)', False),
     (1.95, 2.75, 'Stage 1 (Type-A)\npartial products formed\ninside each cell\nType-A HA, FA and\nten 4:2 compressors\n(Exact, X1, X2 or X3)', True),
     (5.05, 1.75, 'Stage 2\nexact HA, FA and\n4:2 compressors', False),
     (7.15, 1.35, 'Stage 3\nfinal two-row\naddition', False),
     (8.85, 1.0, '16-bit\nproduct\nregister', False)]
for x, w, t, d in B:
    box(ax, x, y if not d else y - 0.25, w, h if not d else h + 0.5, t, dashed=d, lw=1.5 if d else 1.2)
for (x0, w0, *_), (x1, *_) in zip(B, B[1:]):
    arrow(ax, (x0 + w0, y + h / 2), (x1, y + h / 2))
ax.text(1.95 + 2.75 / 2, 0.22, 'dashed: the only cells that differ between designs',
        ha='center', va='center', fontsize=9)
fig.savefig(f'{OUT}/Figure_1.png', dpi=600, facecolor='white')
plt.close(fig)

# ---------- Fig. 4: RT-PVC pipeline ----------
fig, ax = canvas(10, 3.4)
r1, h1 = 1.85, 1.05
box(ax, 0.1, r1, 1.45, h1, 'Raw ECG, 360 Hz\n100 ms chunks')
box(ax, 1.9, r1, 1.6, h1, 'Streaming QRS\ndetector (causal\nPan–Tompkins)')
box(ax, 3.85, r1, 1.5, h1, 'Beat window\n−0.25 / +0.30 s\n→ 99 × int8')
box(ax, 3.85, 0.35, 1.5, 0.95, '5 RR features\n(8-bit)')
box(ax, 5.75, 1.35, 1.95, 1.95, 'int8 1-D CNN\nconv 8×7 → conv 16×5\n→ GAP ⊕ RR\n→ dense 16 → 1\n17,064 products/beat', lw=1.5)
box(ax, 5.75, 0.05, 1.95, 0.85, 'Multiplier under test\nExact, X1–X3 or\ncomparison design', dashed=True, lw=1.5)
box(ax, 8.1, r1, 1.75, h1, 'Threshold\n(per multiplier,\nDS1 validation)')
box(ax, 8.1, 0.35, 1.75, 0.95, 'PVC flag\n+ beat time')
m = r1 + h1 / 2
arrow(ax, (1.55, m), (1.9, m)); arrow(ax, (3.5, m), (3.85, m)); arrow(ax, (5.35, m), (5.75, m))
arrow(ax, (2.7, r1), (3.85, 0.85)); arrow(ax, (5.35, 0.85), (5.75, 1.6))
arrow(ax, (6.725, 0.9), (6.725, 1.35)); arrow(ax, (7.7, m), (8.1, m)); arrow(ax, (8.975, r1), (8.975, 1.3))
fig.savefig(f'{OUT}/Figure_4.png', dpi=600, facecolor='white')
plt.close(fig)
print('saved')
