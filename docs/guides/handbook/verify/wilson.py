"""Wilson 95% intervals for the held-out plant counts (report §5.6), and the Wald interval for contrast."""
from math import sqrt

Z = 1.959964


def wilson(k, n, z=Z):
    p = k / n
    centre = (p + z * z / (2 * n)) / (1 + z * z / n)
    half = z / (1 + z * z / n) * sqrt(p * (1 - p) / n + z * z / (4 * n * n))
    return centre - half, centre + half, centre, half


def wald(k, n, z=Z):
    p = k / n
    h = z * sqrt(p * (1 - p) / n)
    return p - h, p + h


for name, k, n in [("plant rules: weeds hit", 177, 215), ("gate_0.35: weeds hit", 3, 215),
                   ("plant rules: beets touched", 104, 363), ("gate_0.35: beets touched", 242, 363)]:
    lo, hi, c, h = wilson(k, n)
    wl, wh = wald(k, n)
    print(f"{name:28s} {k}/{n} = {100*k/n:5.1f}%  Wilson {100*lo:5.1f}-{100*hi:5.1f}%  (centre {100*c:.2f}, half {100*h:.2f})  Wald {100*wl:5.1f}-{100*wh:5.1f}%")
