"""Charts and visuals for the AgriAgent Structured Handbook (docs/guides/handbook/img/).

Every number is copied from docs/results/*.md or the report tables (named next to each chart);
the photo panels run the project's own code (src/evaluation/crop_protection.py,
src/vision/plant_candidates.py) on the real photo X2-170-0.

Run from the repository root:  ~/.venvs/agriagent/bin/python docs/guides/handbook/verify/make_charts.py
"""

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

from src.evaluation.crop_protection import otsu_threshold, vegetation_mask  # noqa: E402
from src.vision.plant_candidates import close_gaps, connected_components, row_profile  # noqa: E402

OUT = Path("docs/guides/handbook/img")
OUT.mkdir(parents=True, exist_ok=True)
PHOTO = Path("data/datasets/sugarbeets_weeds_official/data/train/image/X2-170-0.png")

# Validated palette (dataviz reference, light): slot 1 blue, slot 2 orange, slot 3 aqua.
BLUE, ORANGE, AQUA = "#257de0", "#f47230", "#00b894"
INK, INK2, GRID = "#1f1f1d", "#5f5f5a", "#e6e6e3"

plt.rcParams.update({
    "font.family": "DejaVu Sans", "font.size": 9, "axes.edgecolor": "#9a9a96", "axes.linewidth": 0.8,
    "axes.labelcolor": INK2, "xtick.color": INK2, "ytick.color": INK2, "axes.titlesize": 10,
    "axes.titlecolor": INK, "axes.titleweight": "bold", "axes.titlelocation": "left",
    "axes.spines.top": False, "axes.spines.right": False, "figure.dpi": 200, "savefig.bbox": "tight",
})


def save(fig, name):
    fig.savefig(OUT / name, facecolor="white")
    plt.close(fig)
    print("wrote", OUT / name)


def hbar_pair(ax, labels, values, color, title, fmt="{:.1f}%"):
    y = np.arange(len(labels))
    ax.barh(y, values, color=color, height=0.62, edgecolor="white", linewidth=1.5)
    for yi, v in zip(y, values):
        ax.text(v + 1.2, yi, fmt.format(v), va="center", fontsize=8, color=INK)
    ax.set_yticks(y, labels)
    ax.invert_yaxis()
    ax.set_xlim(0, 112)
    ax.set_title(title)
    ax.xaxis.grid(True, color=GRID)
    ax.set_axisbelow(True)


# ---------------------------------------------------------------- 1. ExG + Otsu on the real photo
rgb = np.asarray(Image.open(PHOTO).convert("RGB"))
f = rgb.astype(float)
exg = 2 * f[..., 1] - f[..., 0] - f[..., 2]
tau = otsu_threshold(exg)
veg = vegetation_mask(rgb)
fig, axs = plt.subplots(1, 4, figsize=(11.5, 3.0), gridspec_kw={"width_ratios": [1, 1, 1.25, 1], "wspace": 0.38})
axs[0].imshow(rgb); axs[0].set_title("1. Photo X2-170-0")
im = axs[1].imshow(exg, cmap="Greens", vmin=np.percentile(exg, 1), vmax=np.percentile(exg, 99.5))
axs[1].set_title("2. ExG = 2G − R − B")
axs[2].hist(exg.ravel(), bins=120, color="#7d7d78")
axs[2].axvline(tau, color=ORANGE, linewidth=2)
axs[2].text(tau + 4, axs[2].get_ylim()[1] * 0.85, f"Otsu cut τ* = {tau:.1f}", color=INK, fontsize=8)
axs[2].set_title("3. Histogram of ExG"); axs[2].set_xlabel("ExG value (pixel count on the vertical axis)"); axs[2].set_yticks([])
axs[3].imshow(veg, cmap="gray"); axs[3].set_title(f"4. Vegetation: {veg.mean() * 100:.1f}% of pixels")
for a in (axs[0], axs[1], axs[3]):
    a.set_xticks([]); a.set_yticks([])
    for s in a.spines.values():
        s.set_visible(False)
save(fig, "c01_exg_otsu.png")
print(f"   tau={tau:.2f} vegetation={veg.mean() * 100:.2f}%")

# ---------------------------------------------------------------- 2. closing, patches, rows
r = max(1, round(0.01 * max(veg.shape)))
closed = close_gaps(veg, r)
lab_raw, n_raw = connected_components(veg)
lab, n = connected_components(closed)
lab = np.where(veg, lab, 0)
sizes = np.bincount(lab.ravel())[1:]
n_kept = int((sizes >= 12).sum())
rows = row_profile(veg)
fig, axs = plt.subplots(1, 3, figsize=(11.5, 3.3), gridspec_kw={"width_ratios": [1, 1, 1.45], "wspace": 0.25})
rng = np.random.default_rng(3)
cols = rng.uniform(0.25, 0.95, size=(n + 1, 3)); cols[0] = 1
axs[0].imshow(cols[np.where(veg, lab_raw % (n + 1), 0)]); axs[0].set_title(f"Before closing: {n_raw} pieces")
axs[1].imshow(cols[lab]); axs[1].set_title(f"After closing, r = {r} px: {n_kept} patches")
for a in axs[:2]:
    a.set_xticks([]); a.set_yticks([])
    for s in a.spines.values():
        s.set_visible(False)
best = None
for axis, name in ((1, "horizontal"), (0, "vertical")):
    prof = np.convolve(veg.sum(axis=axis), np.ones(15) / 15, mode="same")
    pk = prof.max() / (prof.mean() + 1e-6)
    axs[2].plot(prof, color=BLUE if name == "horizontal" else AQUA, linewidth=2,
                label=f"{name} profile, peakiness {pk:.2f}")
    if best is None or pk > best[0]:
        best = (pk, name, prof)
axs[2].axhline(0.5 * best[2].max(), color=ORANGE, linewidth=1.5, linestyle="--", label="half the max: on-row above")
axs[2].set_title(f"Row test: {best[1]}, peakiness {best[0]:.2f} ≥ 2 → clear rows")
axs[2].set_xlabel("position across the photo (px)"); axs[2].set_ylabel("vegetation px per line (smoothed)")
axs[2].legend(frameon=False, fontsize=7.5, loc="upper center", bbox_to_anchor=(0.5, -0.22), ncol=2)
axs[2].yaxis.grid(True, color=GRID); axs[2].set_axisbelow(True)
save(fig, "c02_patches_rows.png")
print(f"   r={r} raw={n_raw} closed={n} kept={n_kept} rows={rows[0] if rows else None} peak={best[0]:.2f}")

# ---------------------------------------------------------------- 3. the 5 x 5 metric grid (tests/test_crop_protection.py, example A)
truth = ["C C . . .", "C C . W .", ". . . W W", ". . . . .", "W . . C C"]
spray = ["1 0 0 0 0", "0 0 0 1 0", "0 0 0 1 1", "0 0 0 0 0", "0 0 0 1 0"]
fig, axs = plt.subplots(1, 2, figsize=(7.2, 3.4))
for k, a in enumerate(axs):
    for i in range(5):
        for j in range(5):
            t, s = truth[i].split()[j], spray[i].split()[j]
            face = {"C": "#cfe8d4", "W": "#f9d9c8", ".": "#f4f4f2"}[t]
            a.add_patch(plt.Rectangle((j, 4 - i), 1, 1, facecolor=face, edgecolor="white", linewidth=2))
            a.text(j + 0.5, 4 - i + 0.5, t if t != "." else "", ha="center", va="center", fontsize=11, color=INK)
            if k == 1 and s == "1":
                a.add_patch(plt.Rectangle((j + 0.12, 4 - i + 0.12), 0.76, 0.76, fill=False, edgecolor=ORANGE, linewidth=2.5))
    a.set_xlim(0, 5); a.set_ylim(0, 5); a.set_aspect("equal"); a.axis("off")
axs[0].set_title("Truth: 6 crop px, 4 weed px")
axs[1].set_title("Sprayed: orange, 5 of 25")
fig.text(0.5, -0.04, "crop sprayed 2/6 = 33.3%   ·   weed recall 3/4 = 75%   ·   saved 1 − 5/25 = 80%",
         ha="center", fontsize=10, color=INK)
save(fig, "c03_metric_grid.png")

# ---------------------------------------------------------------- 4. development set, every setting (Tables 5.3, 5.4, 5.5)
dev = [  # setting, crop sprayed %, weed recall %   (baseline_v2, exclusion_v2, detector_variants, plant_rules_v3 .md)
    ("spray every SAM 2 mask", 93.9, 97.6),
    ("Grounded SAM, gate 0.35", 70.8, 9.0),
    ("gate 0.35 + exclusion", 50.1, 9.0),
    ("2 × 2 tiles, gate 0.35", 74.6, 10.1),
    ("Grounded SAM, gate 0.50", 20.5, 6.8),
    ("gate 0.50 + exclusion", 5.3, 6.8),
    ("box thr. 0.20, 0.50 + excl.", 0.0, 0.4),
    ("gate 0.70 (deployed)", 0.0, 0.0),
    ("plant rules v3 (product)", 4.6, 71.5),
]
fig, axs = plt.subplots(1, 2, figsize=(10, 3.9), sharey=True)
axs[1].invert_yaxis()  # shared axis: hbar_pair inverts twice, so pre-invert once
hbar_pair(axs[0], [d[0] for d in dev], [d[1] for d in dev], BLUE, "Crop pixels sprayed (%), lower is better")
hbar_pair(axs[1], [d[0] for d in dev], [d[2] for d in dev], ORANGE, "Weed recall (%), higher is better")
fig.suptitle("Development set: 30 sugar beet photos, 93 beets, 282 weeds", x=0.02, ha="left", fontsize=10, color=INK2)
save(fig, "c04_dev_settings.png")

# ---------------------------------------------------------------- 5. dev vs held-out for plant rules (overfitting check)
metrics = ["Weed recall %", "Crop sprayed %", "Herbicide saved %"]
devv, hold = [71.47, 4.6, 90.47], [77.93, 8.84, 94.96]
x = np.arange(3)
fig, ax = plt.subplots(figsize=(6.6, 3.0))
b1 = ax.bar(x - 0.19, devv, 0.36, color=BLUE, edgecolor="white", linewidth=1.5, label="development (30 photos, used for design)")
b2 = ax.bar(x + 0.19, hold, 0.36, color=ORANGE, edgecolor="white", linewidth=1.5, label="held-out (90 photos, run once)")
for bars in (b1, b2):
    for b in bars:
        ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 1.5, f"{b.get_height():.1f}", ha="center", fontsize=8, color=INK)
ax.set_xticks(x, metrics); ax.set_ylim(0, 112); ax.yaxis.grid(True, color=GRID); ax.set_axisbelow(True)
ax.legend(frameon=False, fontsize=8, loc="upper center", ncol=2, bbox_to_anchor=(0.5, 1.13))
save(fig, "c05_dev_vs_holdout.png")

# ---------------------------------------------------------------- 6. Wilson intervals (report §5.6; checked by code)
def wilson(k, n, z=1.96):
    p = k / n
    c = (p + z * z / (2 * n)) / (1 + z * z / n)
    h = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / (1 + z * z / n)
    return 100 * p, 100 * (c - h), 100 * (c + h)


rows_ci = [("Weeds hit: plant rules (177/215)", 177, 215, ORANGE), ("Weeds hit: Grounded SAM 0.35 (3/215)", 3, 215, BLUE),
           ("Beets touched: plant rules (104/363)", 104, 363, ORANGE), ("Beets touched: Grounded SAM 0.35 (242/363)", 242, 363, BLUE)]
fig, ax = plt.subplots(figsize=(8, 2.7))
for i, (lbl, k, n, c) in enumerate(rows_ci):
    p, lo, hi = wilson(k, n)
    ax.plot([lo, hi], [i, i], color=c, linewidth=3, solid_capstyle="round")
    ax.plot(p, i, "o", color=c, markersize=8, markeredgecolor="white", markeredgewidth=2)
    ax.text(hi + 1.5, i, f"{p:.1f}%  (95% CI {lo:.1f}–{hi:.1f})", va="center", fontsize=8, color=INK)
    print(f"   wilson {k}/{n}: {p:.1f} [{lo:.1f}, {hi:.1f}]")
ax.set_yticks(range(4), [r[0] for r in rows_ci]); ax.invert_yaxis(); ax.set_xlim(0, 125)
ax.set_xticks(range(0, 101, 20)); ax.xaxis.grid(True, color=GRID); ax.set_axisbelow(True)
ax.set_xlabel("percent of plants (held-out, 90 photos)")
save(fig, "c06_wilson.png")

# ---------------------------------------------------------------- 7. agent confusion matrix (agent_v2_20261018.md, Table 5.7)
cm = np.array([[0, 13, 31], [0, 1, 24]])
fig, ax = plt.subplots(figsize=(5.4, 2.4))
ax.imshow(cm, cmap="Blues", vmin=0, vmax=40)
for i in range(2):
    for j in range(3):
        ax.text(j, i, str(cm[i, j]), ha="center", va="center", fontsize=12, color="white" if cm[i, j] > 20 else INK)
ax.set_xticks(range(3), ["agent: weed", "agent: crop", "agent: unsure"])
ax.set_yticks(range(2), ["really crop (44)", "really weed (25)"])
ax.tick_params(length=0)
for s in ax.spines.values():
    s.set_visible(False)
ax.set_title("Escalation agent on 69 withheld plants")
save(fig, "c07_agent_confusion.png")

# ---------------------------------------------------------------- 8. sources on 20 labelled patches (Table 5.8)
src = [("Qwen 3.8 on Groq", 16, 9, 7), ("Clef Flash (Cloudflare)", 14, 8, 6), ("row rule (no model)", 13, 7, 6), ("Qwen 3.8 on Cloudflare", 12, 5, 7)]
fig, ax = plt.subplots(figsize=(7.6, 2.6))
y = np.arange(len(src))
ax.barh(y, [s[1] / 20 * 100 for s in src], color=[BLUE, BLUE, AQUA, BLUE], height=0.6, edgecolor="white", linewidth=1.5)
for yi, s in zip(y, src):
    ax.text(102, yi, f"{s[1]}/20 = {s[1] * 5}%   (crop {s[2]}/10, weed {s[3]}/10)", va="center", fontsize=8, color=INK)
ax.axvline(85, color=ORANGE, linestyle="--", linewidth=1.5)
ax.text(84, -0.72, "decision bar 0.85", fontsize=8, color=INK, ha="right")
ax.set_ylim(3.5, -1.0)
ax.set_yticks(y, [s[0] for s in src]); ax.set_xlim(0, 150); ax.set_xticks(range(0, 101, 20))
ax.xaxis.grid(True, color=GRID); ax.set_axisbelow(True); ax.set_xlabel("accuracy on 20 labelled patches (%)")
save(fig, "c08_sources.png")

# ---------------------------------------------------------------- 9. agent odds: which combinations can decide (Eqs 5.8-5.9)
def p_weed(answers):
    o = 1.0
    for a, c, says in answers:
        r = min(0.98, max(0.02, a * c + (1 - a) * (1 - c)))
        pk = r if says == "weed" else 1 - r
        o *= pk / (1 - pk)
    return o / (1 + o)


cases = [("Qwen alone: weed", [(0.80, 1, "weed")]),
         ("Clef + Qwen: weed", [(0.70, 1, "weed"), (0.80, 1, "weed")]),
         ("row + Clef + Qwen: weed", [(0.65, 1, "weed"), (0.70, 1, "weed"), (0.80, 1, "weed")]),
         ("row + Clef weed, Qwen crop", [(0.65, 1, "weed"), (0.70, 1, "weed"), (0.80, 1, "crop")]),
         ("Clef + Qwen weed at conf. 0.9", [(0.70, 0.9, "weed"), (0.80, 0.9, "weed")]),
         ("Clef weed, Qwen crop", [(0.70, 1, "weed"), (0.80, 1, "crop")])]
fig, ax = plt.subplots(figsize=(7.4, 2.9))
vals = [p_weed(c[1]) for c in cases]
ax.barh(range(len(cases)), vals, color=[ORANGE if v >= 0.85 else "#b9b9b4" for v in vals], height=0.6, edgecolor="white", linewidth=1.5)
for i, v in enumerate(vals):
    ax.text(v + 0.015, i, f"P(weed) = {v:.3f} → {'weed' if v >= 0.85 else 'crop' if v <= 0.15 else 'unsure'}", va="center", fontsize=8, color=INK)
    print(f"   odds {cases[i][0]}: {v:.3f}")
ax.axvline(0.85, color=ORANGE, linestyle="--", linewidth=1.5); ax.axvline(0.15, color=BLUE, linestyle="--", linewidth=1.5)
ax.text(0.86, -0.75, "weed if ≥ 0.85", fontsize=8, color=INK); ax.text(0.01, -0.75, "crop if ≤ 0.15", fontsize=8, color=INK)
ax.set_yticks(range(len(cases)), [c[0] for c in cases]); ax.invert_yaxis(); ax.set_xlim(0, 1.32); ax.set_ylim(len(cases) - 0.5, -1.1)
ax.set_xticks([0, 0.25, 0.5, 0.75, 1.0]); ax.xaxis.grid(True, color=GRID); ax.set_axisbelow(True)
save(fig, "c09_odds.png")

# ---------------------------------------------------------------- 10. F1 size-limit trade-off (Table 5.9, development set)
lim = ["0.25 ×", "1.0 ×", "1.5 ×", "no limit (v3)"]
crop9, rec9, whole9 = [0.25, 0.98, 1.20, 4.55], [12.9, 31.3, 39.1, 71.5], [0, 3, 4, 11]
fig, axs = plt.subplots(1, 3, figsize=(10, 2.6))
for a, v, c, t, fmt in ((axs[0], rec9, ORANGE, "Weed recall %", "{:.1f}"), (axs[1], crop9, BLUE, "Crop sprayed %", "{:.2f}"),
                        (axs[2], whole9, BLUE, "Beets mostly sprayed (of 93)", "{:.0f}")):
    bars = a.bar(range(4), v, color=c, edgecolor="white", linewidth=1.5, width=0.62)
    for b in bars:
        a.text(b.get_x() + b.get_width() / 2, b.get_height() * 1.02 + max(v) * 0.02, fmt.format(b.get_height()), ha="center", fontsize=8, color=INK)
    a.set_xticks(range(4), lim, fontsize=7.5); a.set_title(t); a.set_ylim(0, max(v) * 1.25)
    a.yaxis.grid(True, color=GRID); a.set_axisbelow(True)
fig.supxlabel("rule 4 allowed only up to … × the median on-row plant", fontsize=8.5, color=INK2, y=-0.06)
save(fig, "c10_f1_tradeoff.png")
