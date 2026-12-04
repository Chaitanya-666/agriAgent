"""Trace classify_plants() step by step on X2-170-0 with no crop masks (what the pipeline does on
this photo, because its only crop mask covers the whole photo and is discarded). Repo root:
    PYTHONPATH=. ~/.venvs/agriagent/bin/python docs/guides/handbook/verify/trace_rules.py"""
import numpy as np
from PIL import Image

from src.evaluation.crop_protection import otsu_threshold, vegetation_mask
from src.vision.plant_candidates import classify_plants, close_gaps, connected_components, row_profile

img = np.array(Image.open("data/datasets/sugarbeets_weeds_official/data/train/image/X2-170-0.png").convert("RGB"))
rgb = img.astype(float)
exg = 2 * rgb[..., 1] - rgb[..., 0] - rgb[..., 2]
t = otsu_threshold(exg)
veg = vegetation_mask(img)
print("shape", img.shape, "ExG min/max", exg.min(), exg.max(), "Otsu", round(t, 1), "veg %", round(100 * veg.mean(), 2))
orient, prof = row_profile(veg)
for axis, name in ((1, "horizontal"), (0, "vertical")):
    p = np.convolve(veg.sum(axis=axis), np.ones(15) / 15, mode="same")
    print(name, "peakiness", round(p.max() / (p.mean() + 1e-6), 2), "max", round(p.max(), 1), "mean", round(p.mean(), 2))
print("rows:", orient, "band = profile >=", round(0.5 * prof.max(), 1))
r = max(1, round(0.01 * max(veg.shape)))
_, before = connected_components(veg)
labels, n = connected_components(close_gaps(veg, r))
print("radius", r, "pieces before closing", before, "after", n)
weed, crop, patches = classify_plants(img, [])
from collections import Counter
print(Counter(p["verdict"] for p in patches), "small dropped", n - len(patches))
labels = np.where(veg, labels, 0)
rows = []
for i in range(1, n + 1):
    m = labels == i
    a = int(m.sum())
    if a < 12:
        continue
    ys, xs = np.nonzero(m)
    c = ys.mean() if orient == "horizontal" else xs.mean()
    rows.append((a, int(c), round(float(prof[int(c)]), 1), bool(prof[int(c)] >= 0.5 * prof.max())))
rows.sort(reverse=True)
for a, c, pv, on in rows[:4] + rows[-2:]:
    print(f"patch {a:5d} px  centre {c:3d}  profile {pv:5.1f}  on_row {on}  -> {'crop (rule 2)' if on else 'weed (rule 4)'}")
print("sprayed % of photo (before buffer)", round(100 * weed.mean(), 2))
# Otsu: our cumulative formula equals w0*w1*(mu0-mu1)^2 / N^2 form
v = exg.ravel()
for tt in (t - 20, t, t + 20):
    lo, hi = v[v <= tt], v[v > tt]
    w0, w1 = len(lo) / len(v), len(hi) / len(v)
    print("t", round(tt, 1), "between-class var", round(w0 * w1 * (lo.mean() - hi.mean()) ** 2, 1))
