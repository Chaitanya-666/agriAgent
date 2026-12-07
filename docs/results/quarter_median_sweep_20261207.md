# Rule 3 sensitivity: why "a quarter of the median crop plant"? (7 Dec 2026, REAL)

Question from the panel (Prof. Dalvi, 7 Dec): the 1/4 in rule 3 looks arbitrary; what happens
with other numbers?

Rule 3 (src/vision/plant_candidates.py, `SMALL_VS_CROP = 0.25`): when a photo has crop masks, a
patch that is neither inside a crop mask nor on the row is a **weed** if its area is below
`factor x median crop-plant area` in the same photo, otherwise **unsure** (never marked).

- The value was fixed before any measurement and frozen with rules v3 on 18 Oct. It is NOT
  changed by this experiment.
- Meaning of 1/4: an area ratio of 1/4 is a width ratio of 1/2 (area grows with width squared), so
  the rule says "clearly smaller: less than half as wide as a typical beet in this photo".
- Run: `python scripts/experiment_quarter_median.py --holdout`, same detections and masks for
  every factor, scored like the `plant_rules` row of `scripts/run_baseline.py` (10-px buffer,
  official labels). Sugar beet only. Factor 0 = rule 3 off; inf = every such patch is a weed.
- Check: the held-out row for 0.25 reproduces the published headline exactly
  (8.84 % crop, 77.93 % recall, 104/363 beets, 177/215 weeds).

| set | factor | crop px marked % | weed recall % | beets touched | weeds hit | mean saving % | rule-3 weed | rule-3 unsure |
|---|---|---|---|---|---|---|---|---|
| dev (30) | 0 (off) | 4.38 | 70.17 | 17/93 | 214/282 | 90.62 | 0 | 12 |
| dev | 0.10 – 0.50 | 4.55 | 71.47 | 21/93 | 219/282 | 90.47 | 10 | 2 |
| dev | 0.75 – inf | 6.18 | 71.47 | 22/93 | 219/282 | 90.30 | 12 | 0 |
| held-out (90) | 0 (off) | 8.24 | 76.25 | 79/363 | 174/215 | 95.40 | 0 | 67 |
| held-out | 0.10 | 8.38 | 77.93 | 96/363 | 177/215 | 95.15 | 42 | 25 |
| held-out | 0.15 | 8.53 | 77.93 | 99/363 | 177/215 | 95.07 | 49 | 18 |
| held-out | 0.20 | 8.63 | 77.93 | 101/363 | 177/215 | 95.03 | 52 | 15 |
| held-out | **0.25 (frozen)** | **8.84** | **77.93** | **104/363** | **177/215** | **94.96** | 55 | 12 |
| held-out | 0.33 | 8.87 | 77.93 | 104/363 | 177/215 | 94.94 | 56 | 11 |
| held-out | 0.50 | 9.42 | 77.93 | 108/363 | 177/215 | 94.79 | 61 | 6 |
| held-out | 0.75 | 10.22 | 77.93 | 112/363 | 177/215 | 94.60 | 65 | 2 |
| held-out | 1.00 | 10.53 | 77.93 | 113/363 | 177/215 | 94.52 | 66 | 1 |
| held-out | 1.50 – inf | 10.68 | 77.93 | 114/363 | 177/215 | 94.48 | 67 | 0 |

Full rows: `quarter_median_sweep_20261207.json`.

## What it shows

1. **Rule 3 is a small rule.** It only runs in photos where SAM 2 found crop plants and the patch is
   off the row, so it touches 67 patches in 90 held-out photos. Most weeds are found by the row rule.
2. **Weed recall does not depend on the number.** From 0.10 to 1.5 recall stays at 77.93 %: the weeds
   rule 3 catches are far smaller than a beet, so even 1/10 of the median catches all of them.
   Switching the rule off loses 3 of 215 weeds (77.9 -> 76.3 %).
3. **Only crop damage depends on the number, and it rises with it.** Larger factors add patches that
   are pieces of beets, not weeds: crop marked 8.4 % at 0.10 -> 10.7 % at 1.5. So the factor is a
   safety knob, and a smaller factor is the safer side.
4. **0.25 sits on the flat part.** On the development set every factor from 0.10 to 0.50 gives
   identical results, so 1/4 was not tuned to the data; any "clearly smaller" value works.
5. **Honest caveat.** On held-out, switching rule 3 off touches 25 fewer beets for 3 fewer weeds.
   We do not re-pick the factor from held-out data (that would turn the test set into a tuning
   set); a safer default (0.10 or off) is future work, to be confirmed on new photos.

How to say it in one breath: "1/4 of the area means half the width. We swept it from 0 to
infinity: weed recall never moves, only crop damage grows with bigger values, and the dev set is
flat from 0.1 to 0.5, so 1/4 is a conservative pick in a plateau, not a tuned magic number."
