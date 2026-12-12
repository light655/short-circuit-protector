#!/usr/bin/env python3
"""Plot the current-limit threshold against RV1 (datasheet Figure 2).

The curves come from Equations 1-3 in the datasheet (R_ILM = RV1 + 33 kOhm).
Run from the repository root:  python3 test/plot_current_limit.py
Output: docs/images/fig_current_limit.png
"""
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

OUT = Path(__file__).resolve().parent.parent / "docs/images/fig_current_limit.png"
R_FIXED = 33  # kOhm in series with RV1


def i_max(r):  # Equation 1, r = R_ILM in kOhm, result in mA (maximum)
    return 96754 / r**0.985 + 30


def i_nom(r):  # Equation 2
    return 98322 / r**1.003


def i_min(r):  # Equation 3
    return 97399 / r**1.015 - 30


CURVES = [
    ("Maximum threshold", i_max, "red", "--"),
    ("Nominal threshold", i_nom, "black", "-"),
    ("Minimum threshold", i_min, "#1f5fa8", "-."),
]
BLUE = CURVES[2][2]

# Same style as the other datasheet plots (ggplot2 theme_linedraw).
plt.rcParams.update({
    "font.family": "Liberation Sans",
    "font.size": 9,
    "axes.linewidth": 0.8,
    "axes.edgecolor": "black",
    "xtick.color": "black",
    "ytick.color": "black",
    "savefig.dpi": 300,
})

# Same size as the frame in the datasheet: 17 cm wide.
fig, axes = plt.subplots(1, 2, figsize=(17 / 2.54, 6.5 / 2.54), layout="constrained")
panels = [
    (axes[0], (0, 120), np.arange(0, 121, 20), (0, 3500, 500)),
    (axes[1], (120, 1000), np.arange(200, 1001, 100), (0, 800, 100)),
]
for ax, (lo, hi), xticks, (y0, y1, dy) in panels:
    rv1 = np.linspace(lo, hi, 400)
    # Shaded regions: above the maximum it always cuts off, below the minimum it never does.
    ax.fill_between(rv1, i_max(rv1 + R_FIXED), y1, color="red", alpha=0.12, linewidth=0,
                    label="Always cuts off")
    ax.fill_between(rv1, y0, i_min(rv1 + R_FIXED), color=BLUE, alpha=0.12, linewidth=0,
                    label="Never cuts off")
    for label, f, color, ls in CURVES:
        ax.plot(rv1, f(rv1 + R_FIXED), color=color, linestyle=ls, linewidth=1.3, label=label)
    ax.set_xlim(lo, hi)
    ax.set_ylim(y0, y1)
    ax.set_xticks(xticks)
    ax.set_yticks(np.arange(y0, y1 + 1, dy))
    ax.set_xticks(np.arange(xticks[0] - (xticks[1] - xticks[0]) / 2, hi + 1, (xticks[1] - xticks[0]) / 2), minor=True)
    ax.set_xlim(lo, hi)  # the minor ticks above can widen the axis
    ax.grid(True, which="both", color="0.8", linewidth=0.5)
    ax.set_xlabel("RV1 (kΩ)")
    ax.set_ylabel("Output current (mA)")
axes[1].legend(frameon=True, edgecolor="black", fancybox=False, framealpha=1)

fig.savefig(OUT, metadata={"Software": None})
print(f"Wrote {OUT}")
