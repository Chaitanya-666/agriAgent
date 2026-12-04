"""Module 5 charts: c14 agent odds map, c15 VLM answers on 20 patches (Table 5.8)."""
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402

from src.agents.escalation_agent import EscalationAgent  # noqa: E402
from src.agents.evidence import Evidence  # noqa: E402

OUT = Path("docs/guides/handbook/img")
BLUE, ORANGE, AQUA, INK, INK2 = "#257de0", "#f47230", "#00b894", "#222222", "#666666"
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 9, "axes.edgecolor": INK2,
                     "axes.labelcolor": INK, "xtick.color": INK2, "ytick.color": INK2, "savefig.dpi": 200})

agent = EscalationAgent(sources=[])
cs = np.linspace(0.5, 1.0, 101)
fig, axs = plt.subplots(1, 2, figsize=(8.4, 3.5), sharey=True)
for ax, with_row, title in ((axs[0], False, "Clef + Qwen, both say weed"),
                            (axs[1], True, "row rule + Clef + Qwen, all say weed")):
    grid = np.zeros((len(cs), len(cs)))
    for i, cq in enumerate(cs):
        for j, cc in enumerate(cs):
            ev = [Evidence("row_rule", "weed", 0.6, 0)] if with_row else []
            ev += [Evidence("clef_flash", "weed", cc, 0), Evidence("qwen_vlm", "weed", cq, 0)]
            grid[i, j] = agent.p_weed(ev)
    im = ax.imshow(grid, origin="lower", extent=(0.5, 1, 0.5, 1), cmap="Blues", vmin=0.5, vmax=0.95, aspect="auto")
    cs_ = ax.contour(cs, cs, grid, levels=[0.85], colors=[ORANGE], linewidths=2)
    ax.plot([0.9], [0.9], "o", color=INK, ms=5)
    ax.annotate(f"0.9 / 0.9 → {grid[80, 80]:.3f}", (0.9, 0.9), (0.56, 0.70), fontsize=8.5,
                bbox=dict(boxstyle="round", fc="white", ec=INK2, lw=0.6), arrowprops=dict(arrowstyle="-", color=INK))
    ax.set_title(title, fontsize=9)
    ax.set_xlabel("Clef Flash stated confidence")
axs[0].set_ylabel("Qwen stated confidence")
fig.colorbar(im, ax=axs, shrink=0.85, label="P(weed)")
fig.suptitle("Orange line: P(weed) = 0.85, the decision level. Above and right of it the agent says weed.", fontsize=8.5, x=0.45, y=1.02)
fig.savefig(OUT / "c14_agent_odds.png", facecolor="white", bbox_inches="tight")

# c15: Table 5.8
names = ["Qwen 3.8 27B\non Groq", "Qwen 3.8 27B\non Cloudflare", "Clef Flash\n(Cloudflare)", "Row rule\n(no model)"]
crop_ok, weed_ok = [9, 5, 8, 7], [7, 7, 6, 6]
x = np.arange(len(names))
fig, ax = plt.subplots(figsize=(7.6, 3.0))
b1 = ax.bar(x - 0.19, crop_ok, 0.36, color=AQUA, label="crop called crop (of 10)")
b2 = ax.bar(x + 0.19, weed_ok, 0.36, color=ORANGE, label="weed called weed (of 10)")
for bars in (b1, b2):
    for b in bars:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 0.15, f"{int(b.get_height())}", ha="center", fontsize=8, color=INK)
for xi, tot in zip(x, [16, 12, 14, 13]):
    ax.text(xi, 10.9, f"{tot}/20", ha="center", fontsize=9, fontweight="bold", color=INK)
ax.set_xticks(x, names)
ax.set_ylim(0, 11.8)
ax.set_ylabel("correct answers")
ax.spines[["top", "right"]].set_visible(False)
ax.legend(frameon=False, fontsize=8, loc="upper right", bbox_to_anchor=(1.0, 0.93))
fig.tight_layout()
fig.savefig(OUT / "c15_vlm_patches.png", facecolor="white")
print("ok")
