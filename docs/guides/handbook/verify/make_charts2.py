"""More handbook charts (deep modules). Run from the repo root with the agriagent venv:
    PYTHONPATH=. ~/.venvs/agriagent/bin/python docs/guides/handbook/verify/make_charts2.py
Every number is read from docs/results/*.json; the label policy is the project's own function."""

import json
from collections import Counter
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

from src.workflow import label_policy  # noqa: E402

OUT = Path("docs/guides/handbook/img")
BLUE, ORANGE, AQUA, RED = "#257de0", "#f47230", "#00b894", "#c0392b"
INK, INK2, GRID = "#1f1f1d", "#5f5f5a", "#e6e6e3"
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 9, "axes.edgecolor": INK2, "axes.labelcolor": INK,
                     "xtick.color": INK2, "ytick.color": INK2, "axes.spines.top": False, "axes.spines.right": False,
                     "figure.dpi": 200, "savefig.bbox": "tight"})

hold = json.load(open("docs/results/holdout_plant_rules_v3_20261018.json"))
prompt = "weed . sugar beet plant ."
boxes = [b for im in hold["images"] for b in im["boxes"]]
scores = [b["score"] for b in boxes]
print("boxes", len(boxes), "max", max(scores), "share >= 0.5", sum(s >= 0.5 for s in scores) / len(scores))

# c11: score histogram with the three floors, and what label_policy makes of each label
fig, (a, b) = plt.subplots(1, 2, figsize=(8.2, 2.9), gridspec_kw={"width_ratios": [1.25, 1]})
a.hist(scores, bins=[0.35 + 0.025 * i for i in range(15)], color=BLUE, edgecolor="white")
a.set_ylim(0, 72)
for x, lab in ((0.35, "box threshold 0.35"), (0.50, "0.50"), (0.70, "gate 0.70")):
    a.axvline(x, color=RED if x == 0.70 else INK2, lw=1.2, ls="--" if x != 0.70 else "-")
    a.text(x + 0.005, 66, lab, color=RED if x == 0.70 else INK2, fontsize=8)
a.set_xlim(0.33, 0.73)
a.set_xlabel("Grounding DINO score of each box")
a.set_ylabel("boxes")
a.set_title(f"Held-out set: all {len(boxes)} boxes; highest {max(scores):.3f}", fontsize=9, loc="left", color=INK)
pol = Counter()
labs = Counter(b["label"] for b in boxes)
for lab, n in labs.items():
    pol[label_policy(lab, prompt)] += n
order = ["weed", "ambiguous", "crop"]
cols = [ORANGE, INK2, AQUA]
bars = b.barh(order[::-1], [pol[k] for k in order][::-1], color=cols[::-1])
for r, k in zip(bars, order[::-1]):
    b.text(r.get_width() + 3, r.get_y() + r.get_height() / 2, str(pol[k]), va="center", fontsize=8.5)
b.set_xlabel("boxes")
b.set_title("label_policy() verdict on each label", fontsize=9, loc="left", color=INK)
b.set_xlim(0, max(pol.values()) * 1.18)
fig.tight_layout()
fig.savefig(OUT / "c11_scores_labels.png", facecolor="white")
print("policy", dict(pol))
print("labels", labs.most_common())
for lab in sorted(labs):
    print(f"  {lab!r:28} -> {label_policy(lab, prompt)}")

# c12: concentration of crop damage over the 90 held-out photos (plant rules)
ims = hold["images"]
dmg = sorted((im["metrics"]["plant_rules"]["crop_pixels_sprayed"] for im in ims), reverse=True)
tot = sum(dmg)
cum, c = [], 0
for d in dmg:
    c += d
    cum.append(100 * c / tot)
miss = sorted((im["metrics"]["plant_rules"]["weed_pixels"] - im["metrics"]["plant_rules"]["weed_pixels_sprayed"] for im in ims), reverse=True)
mt = sum(miss)
cm, c = [], 0
for d in miss:
    c += d
    cm.append(100 * c / mt)
fig, ax = plt.subplots(figsize=(6.4, 2.9))
xs = range(1, len(ims) + 1)
ax.plot(xs, cum, color=ORANGE, lw=2)
ax.plot(xs, cm, color=BLUE, lw=2)
ax.axvline(10, color=INK2, lw=0.8, ls="--")
ax.annotate(f"10 photos = {cum[9]:.0f}% of all crop pixels sprayed", (10, cum[9]), (22, cum[9] - 14), fontsize=8.5,
            color=ORANGE, arrowprops=dict(arrowstyle="-", color=ORANGE, lw=0.8))
ax.annotate(f"5 photos = {cm[4]:.0f}% of all missed weed pixels", (5, cm[4]), (22, cm[4] - 34), fontsize=8.5,
            color=BLUE, arrowprops=dict(arrowstyle="-", color=BLUE, lw=0.8))
ax.text(len(ims) * 0.62, 30, "crop damage (orange)\nmissed weeds (blue)", fontsize=8.5, color=INK2)
ax.set_xlabel("held-out photos, worst first")
ax.set_ylabel("cumulative share (%)")
ax.set_ylim(0, 103)
ax.grid(axis="y", color=GRID, lw=0.6)
ax.set_title("Where the errors are: a few photos cause most of them (plant rules v3, 90 photos)", fontsize=9, loc="left", color=INK)
fig.savefig(OUT / "c12_error_concentration.png", facecolor="white")
print("photos with any crop damage", sum(d > 0 for d in dmg), "top10", round(cum[9], 1), "top5 miss", round(cm[4], 1))

# c13: what the nozzle buffer does to X2-170-0 (the app's 79.6% vs the table's 98.2%)
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

from src.evaluation.iou_dice import compute_herbicide_savings, spray_footprint  # noqa: E402
from src.vision.plant_candidates import classify_plants  # noqa: E402

photo = np.array(Image.open("data/datasets/sugarbeets_weeds_official/data/train/image/X2-170-0.png").convert("RGB"))
weed, crop, _ = classify_plants(photo, [])
fig, axs = plt.subplots(1, 3, figsize=(8.4, 3.0))
axs[0].imshow(photo)
axs[0].set_title("X2-170-0", fontsize=9)
for ax, b in zip(axs[1:], (0, 10)):
    fp = spray_footprint(weed, b)
    show = photo.copy() // 2
    show[fp] = [235, 80, 60]
    ax.imshow(show)
    ax.set_title(f"buffer {b} px: {100 * fp.mean():.1f}% sprayed, {compute_herbicide_savings(weed, weed.shape, b):.1f}% saved", fontsize=8.5)
for ax in axs:
    ax.axis("off")
fig.tight_layout()
fig.savefig(OUT / "c13_buffer.png", facecolor="white")
for b in (0, 5, 10, 20, 30):
    print("buffer", b, "sprayed %", round(100 * spray_footprint(weed, b).mean(), 2), "saved %", round(compute_herbicide_savings(weed, weed.shape, b), 2))
