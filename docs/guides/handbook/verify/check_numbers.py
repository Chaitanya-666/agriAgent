"""Checks every worked example in the handbook (run from the repo root with the agriagent venv)."""
import numpy as np
from src.evaluation.crop_protection import otsu_threshold, spray_metrics

# Module 3: Otsu on eight ExG values
v = np.array([10, 20, 30, 40, 150, 160, 170, 180], float)
for t in (35, 95, 155):
    lo, hi = v[v <= t], v[v > t]
    w0, w1 = len(lo) / len(v), len(hi) / len(v)
    print(f"otsu t={t}: w0={w0:.3f} mu0={lo.mean():.1f} w1={w1:.3f} mu1={hi.mean():.1f} between={w0 * w1 * (lo.mean() - hi.mean()) ** 2:.1f}")
print("otsu_threshold() on many copies:", round(otsu_threshold(np.repeat(v, 100)), 1))
# ExG of three pixels
for name, (r, g, b) in {"leaf": (60, 140, 40), "soil": (150, 130, 110), "stubble": (120, 125, 90)}.items():
    print("ExG", name, 2 * g - r - b)
# Module 3: rules worked example, median crop 2000 px
print("quarter of median:", 0.25 * 2000)
# Module 6: 5x5 grid A
def grid(rows):
    c = [r.split() for r in rows]
    return (np.array([[x == "C" for x in r] for r in c]), np.array([[x == "W" for x in r] for r in c]), np.array([[x == "1" for x in r] for r in c]))
crop, weed, _ = grid(["C C . . .", "C C . W .", ". . . W W", ". . . . .", "W . . C C"])
_, _, spray = grid(["1 0 0 0 0", "0 0 0 1 0", "0 0 0 1 1", "0 0 0 0 0", "0 0 0 1 0"])
m = spray_metrics(spray, crop, weed)
print("grid A:", m["crop_sprayed_pct"], m["weed_recall_pct"], m["savings_pct"])
# Module 6: pooled vs averaged (two photos)
a = (10, 100); b = (90, 100)  # weed px sprayed, weed px total
print("pooled 2 photos:", 100 * (10 + 450) / (100 + 500), " average of %:", (10 + 90) / 2)
# Module 5: agent odds
def p(answers):
    o = 1.0
    for acc, conf, says in answers:
        r = min(0.98, max(0.02, acc * conf + (1 - acc) * (1 - conf)))
        pk = r if says == "weed" else 1 - r
        o *= pk / (1 - pk)
    return o, o / (1 + o)
for lbl, ans in {"Qwen alone": [(0.8, 1, "weed")], "Clef+Qwen": [(0.7, 1, "weed"), (0.8, 1, "weed")],
                 "all three": [(0.65, 1, "weed"), (0.7, 1, "weed"), (0.8, 1, "weed")],
                 "row+Clef weed, Qwen crop": [(0.65, 1, "weed"), (0.7, 1, "weed"), (0.8, 1, "crop")],
                 "Clef+Qwen at 0.9": [(0.7, 0.9, "weed"), (0.8, 0.9, "weed")]}.items():
    o, pw = p(ans); print(f"odds {lbl}: O={o:.3f} P={pw:.3f}")
print("r at conf 0.9: Clef", 0.7 * 0.9 + 0.3 * 0.1, "Qwen", 0.8 * 0.9 + 0.2 * 0.1)
