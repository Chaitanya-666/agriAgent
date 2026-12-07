"""Sensitivity of plant rule 3 ("weed if smaller than a quarter of the median crop plant").

Panel question (7 Dec 2026): why 1/4, and what happens with other numbers?
Rule 3 lives in src/vision/plant_candidates.py as SMALL_VS_CROP = 0.25. It was fixed before any
measurement (frozen as v3 on 18 Oct) and is NOT changed here: this script only measures what
other factors would have given, on the same detections and masks.

Scoring is the same as the "plant_rules" row of scripts/run_baseline.py (weed patches, 10-px
nozzle buffer, official labels). Factor 0 switches rule 3 off; "inf" makes every off-row patch a
weed whenever the photo has crop masks. The held-out sweep is a sensitivity check only: the
frozen value is not re-chosen from it.

Usage: python scripts/experiment_quarter_median.py [--holdout]   (real models, a few minutes)
"""

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

import src.vision.plant_candidates as pc  # noqa: E402
from src.evaluation.crop_protection import ground_truth_masks, spray_metrics, vegetation_mask  # noqa: E402
from src.evaluation.iou_dice import spray_footprint  # noqa: E402
from src.workflow import VisionWorkflowRunner, create_initial_state, label_policy  # noqa: E402

FACTORS = [0.0, 0.1, 0.15, 0.2, 0.25, 0.33, 0.5, 0.75, 1.0, 1.5, float("inf")]
CROP_NAMES = {"sugarbeet": "sugar beet", "cotton": "cotton"}
BUFFER = 10


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--holdout", action="store_true", help="also sweep the held-out set")
    args = parser.parse_args()
    sets = [("dev", "eval_manifest_v2.json")]
    if args.holdout:
        sets.append(("holdout", "eval_manifest_v2_holdout.json"))

    runner = VisionWorkflowRunner(mock_mode=False, buffer_pixels=BUFFER)
    runner.system2 = None
    original = pc.SMALL_VS_CROP
    results = {}
    for set_name, manifest_file in sets:
        manifest = json.loads((ROOT / "data/manifests" / manifest_file).read_text())
        for item in manifest["items"]:
            if item["crop_type"] != "sugarbeet":
                continue  # sugar beet only: the cotton track is out of the presentation
            image = Image.open(ROOT / item["image_path"]).convert("RGB")
            crop_name = CROP_NAMES[item["crop_type"]]
            state = create_initial_state(image, text_prompt=f"weed . {crop_name} plant .")
            state["field_metadata"] = {"crop": crop_name}
            state = runner.run(state)
            rgb = np.asarray(image)
            crop_masks = [
                np.asarray(m["mask_array"], dtype=bool)
                for m in state.get("masks", [])
                if np.asarray(m["mask_array"], dtype=bool).mean() <= 0.5
                and label_policy(str(m.get("label", "")), state.get("text_prompt")) == "crop"
            ]
            cp, wp, co, wo = ground_truth_masks(item["annotations"], vegetation_mask(rgb))
            for factor in FACTORS:
                pc.SMALL_VS_CROP = factor
                weed, _, patches = pc.classify_plants(rgb, crop_masks)
                m = spray_metrics(spray_footprint(weed, BUFFER), cp, wp, co, wo)
                t = results.setdefault(
                    (set_name, factor),
                    dict.fromkeys(
                        [
                            "imgs",
                            "crop_hit",
                            "crop",
                            "weed_hit",
                            "weed",
                            "plants",
                            "touched",
                            "weeds",
                            "weeds_hit",
                            "savings",
                            "rule3_weed",
                            "rule3_unsure",
                            "imgs_with_crop_masks",
                        ],
                        0,
                    ),
                )
                t["imgs"] += 1
                t["imgs_with_crop_masks"] += bool(crop_masks)
                for a, b in (
                    ("crop_hit", "crop_pixels_sprayed"),
                    ("crop", "crop_pixels"),
                    ("weed_hit", "weed_pixels_sprayed"),
                    ("weed", "weed_pixels"),
                    ("plants", "crop_plants"),
                    ("touched", "crop_plants_damaged"),
                    ("weeds", "weed_plants"),
                    ("weeds_hit", "weed_plants_hit"),
                    ("savings", "savings_pct"),
                ):
                    t[a] += m[b]
                t["rule3_weed"] += sum(
                    p["verdict"] == "weed" and "median crop" in p["why"] for p in patches
                )
                t["rule3_unsure"] += sum(
                    p["verdict"] == "unsure" and "median crop" in p["why"] for p in patches
                )
            pc.SMALL_VS_CROP = original
            print("done", set_name, item["image_id"], flush=True)

    lines = [
        "| set | factor | crop px sprayed % | weed recall % | beets touched | weeds hit (>=50%) "
        "| mean savings % | rule-3 weed patches | rule-3 unsure patches |",
        "|---|---|---|---|---|---|---|---|---|",
    ]
    rows = []
    for (set_name, factor), t in results.items():
        row = {
            "set": set_name,
            "factor": factor,
            "crop_sprayed_pct": round(100 * t["crop_hit"] / t["crop"], 2),
            "weed_recall_pct": round(100 * t["weed_hit"] / t["weed"], 2),
            "beets_touched": f"{t['touched']}/{t['plants']}",
            "weeds_hit": f"{t['weeds_hit']}/{t['weeds']}",
            "savings_pct_mean": round(t["savings"] / t["imgs"], 2),
            "rule3_weed": t["rule3_weed"],
            "rule3_unsure": t["rule3_unsure"],
            "images": t["imgs"],
            "images_with_crop_masks": t["imgs_with_crop_masks"],
        }
        rows.append(row)
        lines.append(
            f"| {set_name} | {'inf' if factor == float('inf') else factor} | {row['crop_sprayed_pct']} | "
            f"{row['weed_recall_pct']} | {row['beets_touched']} | {row['weeds_hit']} | "
            f"{row['savings_pct_mean']} | {row['rule3_weed']} | {row['rule3_unsure']} |"
        )
    out = ROOT / "docs/results/quarter_median_sweep_20261207"
    out.with_suffix(".json").write_text(
        json.dumps(
            [{**r, "factor": "inf" if r["factor"] == float("inf") else r["factor"]} for r in rows],
            indent=1,
        )
    )
    print("\n".join(lines))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
