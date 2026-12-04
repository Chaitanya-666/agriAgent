# AgriAgent

AgriAgent looks at a photo of a crop field, finds the plants, and produces a map of only the weed areas, so a sprayer could treat weeds without spraying the crop. It is a Final Year Project and a **research prototype**: it asks how well zero-shot foundation models tell weeds from crop plants, and whether a safety gate plus a reasoning model keeps the crop off the spray map. It does not control real spraying equipment.

**Code freeze (since release v1.1.0, 4 Dec 2026):** the system is finished. Pull requests may change documents and results only; the `code-freeze` check blocks changes to `src/`, `app/`, `config/`, `scripts/`, `tests/` and the dependencies unless the label `code-change-approved` is set.

**Final presentation (8 Dec 2026):** [docs/guides/11_Complete_Project_Handbook.pdf](docs/guides/11_Complete_Project_Handbook.pdf) is the complete project documentation for the four authors (story, every component, maths with numbers, results, literature, one chapter per presenter, demo runbook, question bank, checklists); project status: [docs/AgriAgent_Diagnostic_20261204.pdf](docs/AgriAgent_Diagnostic_20261204.pdf).

**Start here (Nov 2026):** [docs/guides/10_MASTER_GUIDE_Learn_AgriAgent.pdf](docs/guides/10_MASTER_GUIDE_Learn_AgriAgent.pdf) (learn the whole project from zero), [docs/guides/07_Presentation_Kit_Team.pdf](docs/guides/07_Presentation_Kit_Team.pdf) (what to say on every slide), [docs/guides/08_Slide_Distribution.pdf](docs/guides/08_Slide_Distribution.pdf) (who presents what). Report: [docs/report_latex/main.pdf](docs/report_latex/main.pdf); slides: [docs/slides/AgriAgent_FYP_Presentation.pptx](docs/slides/AgriAgent_FYP_Presentation.pptx).

Older background: [docs/AgriAgent_Progress_Report_Guide.pdf](docs/AgriAgent_Progress_Report_Guide.pdf) (the whole story to 17 October) and [docs/AgriAgent_Team_Tasks.pdf](docs/AgriAgent_Team_Tasks.pdf) (team tasks and test cycle 1, due 27 October) and [docs/AgriAgent_Week4_Dossier.pdf](docs/AgriAgent_Week4_Dossier.pdf) (latest results).

## How it works

```text
field photo + crop name
    │
    ▼
1. Detect    Grounding DINO-tiny (local GPU)   prompt "weed . <crop> plant ." → boxes with label + confidence
2. Segment   SAM 2-tiny (local GPU)            boxes → pixel masks + predicted quality; corrective point if quality < 0.85
3. Gate      DeterministicRouter (rules)       spray a mask only if: weed label (no crop words), confidence ≥ 0.70,
                                               quality ≥ 0.85; suppress the whole map above 85% infestation
4. Escalate  System 2 (Cloudflare, cloud)      when unsure: qwen3.8-27b looks at the photo; herbicide only from the
                                               ICAR table row for the declared crop, otherwise "no evidence"
5. Output    Streamlit app + GeoJSON           REAL/MOCK banner, approved zones only, placeholder (not GPS) coordinates
```

AI models can advise, but only plain, tested Python rules decide what goes on the spray map.

## Status (20 October 2026, feature freeze from 22 October)

| Part | Status |
|---|---|
| Grounding DINO + SAM 2 on our laptop (RTX 5050) | **Real**: 0.56 s per image after warm-up |
| Safety gate | **Real**: real confidence, label policy, whole-photo masks withheld, crop exclusion |
| Rule-based plant classifier (`src/vision/plant_candidates.py`) | **Real**: on 90 held-out sugar beet photos, weed recall 1.8% → 77.9% with 8.8% of crop pixels sprayed; cotton 10.4% |
| Escalation agent (`src/agents/escalation_agent.py`) | **Real**: never approved spraying a crop plant, but added no weed recall (RQ2) |
| System 2 with Qwen (Cloudflare) + ICAR table | **Real**: diagnosis from the photo; herbicide rows checked against the bulletin |
| Farmer summary (English / Hindi / Marathi) | **Real** in real mode; template in mock mode |
| Evaluation sets | `eval_manifest_v2.json` (38 images) and `eval_manifest_v2_holdout.json` (90 images), official labels only |

All numbers and the commands that produced them are in [docs/results/](docs/results/). Main finding: text prompts alone do not separate weed from crop; foundation models plus simple, explainable rules do, on sugar beet.

## Documents

| File | Purpose |
|---|---|
| [docs/AgriAgent_Progress_Report_Guide.typ](docs/AgriAgent_Progress_Report_Guide.typ) | Full progress report for the guide: proposal vs today, history, mistakes, evidence, related work, plan |
| [docs/AgriAgent_Team_Tasks.typ](docs/AgriAgent_Team_Tasks.typ) | Team tasks and test cycle 1 (ST-01…22, VT-01…13, RT-01…05), version 2 |
| [docs/AgriAgent_Week4_Dossier.typ](docs/AgriAgent_Week4_Dossier.typ) | Week 4: baseline, improvements, held-out test, escalation answer, feature freeze |
| [docs/AgriAgent_Week3_Dossier.typ](docs/AgriAgent_Week3_Dossier.typ) | Week 3: first real run, label audit, fixes, bugs closed |
| [docs/AgriAgent_Project_Map.typ](docs/AgriAgent_Project_Map.typ) | Plan, deliverables and frozen decisions (with the 17 October update) |
| [docs/AgriAgent_Schedule.typ](docs/AgriAgent_Schedule.typ) | Week-by-week schedule to the submission on 10 November |
| [docs/AgriAgent_Week1_Dossier.typ](docs/AgriAgent_Week1_Dossier.typ), [Week 2](docs/AgriAgent_Week2_Dossier.typ) | History of Weeks 1 and 2 |
| [docs/testing/](docs/testing/) | Test runbooks |
| [docs/guides/](docs/guides/) | Study guides: 0 Start Here, 1 Concepts, 2 Codebase Walkthrough (known issues K1–K12), 3 Viva Defence, 4 Demo Playbook; Nov–Dec 2026: 07 Presentation Kit, 08 Slide Distribution, 10 Master Guide, 11 Complete Project Handbook, 12 Demo Strategy (live demo inside slide 17: 2-minute plan, setup checklists, fallback ladder, traps, examiner questions) |

All documents are written in [Typst](https://typst.app). Rebuild a PDF with `typst compile docs/<file>.typ` (guides: `typst compile --root docs docs/guides/<file>.typ`).

## Reasoning provider

Since 30 October 2026 the reasoning model, Qwen 3.8 27B, runs on **Cloudflare Workers AI**
(`@cf/qwen/qwen3.8-27b`, the same model we used on Groq). It serves System 2, the escalation
agent's photo check and the farmer summary. Groq's free tier allows about 8,000 tokens per minute,
and one app run used most of it, so runs failed with HTTP 429. The Groq adapter is kept and comes
back with `REASONING_PROVIDER=groq` in `.env`. Photos are shrunk to 768 px before sending
(a full-size phone photo cost 12,349 tokens; at 512 px, 247).

## Repository layout

```text
src/vision/       Grounding DINO and SAM 2 wrappers (real mode fails loudly, never falls back to mock), refinement
src/agents/       DeterministicRouter (safety gate rules) and the Clef Flash triage adapter
src/agronomy/     VLM critic (Qwen on Cloudflare; Groq kept, off), ICAR knowledge store, crop-checked herbicide prescription
src/evaluation/   IoU/Dice metrics, benchmark and ablation runners
src/workflow.py   Pipeline, default_prompt(), label_policy(), spray_status(); detect → segment → refine →
                  spray map → triage → System 2
app/              Streamlit dashboard and GeoJSON export
scripts/          Command-line tools (below)
tests/            Unit tests; tests/e2e end-to-end scenarios
data/             Manifests, ICAR bulletin, dataset links; downloaded datasets go to data/datasets/ (not in git)
config/           Thresholds and prompts
```

## Scripts

| Command | What it does |
|---|---|
| `python scripts/check_providers.py [groq]` | Checks that the Qwen model and Clef Flash on Cloudflare answer with your `.env` keys (Groq only when named) |
| `python scripts/run_live_pipeline.py --image F --crop cotton` | Real models on one image; prints the mode used, every mask and whether it was sprayed; saves a 4-panel figure |
| `python scripts/build_eval_manifest_v2.py` | Downloads the official labels and images (about 110 MB, needs a Kaggle token) and writes `eval_manifest_v2.json` |
| `python scripts/show_manifest_labels.py` | Draws the manifest boxes on each image for checking by eye |
| `python scripts/audit_eval_manifest.py` | Compares `eval_manifest_v1` with the official labels (why v1 was dropped) |
| `python scripts/compare_crop_or_weed.py` | Asks Groq, Clef Flash and a row rule "crop or weed?" on 20 labelled patches |
| `python scripts/verify_cycle0_issues.py [--real]` | Re-runs the Cycle 0 failing test cases by driving the app headlessly |
| `python scripts/run_baseline.py [--manifest M] [--agent] [--exclusion]` | Real run over an evaluation set; scores every gate setting and the plant rules against the official labels |
| `python scripts/download_models.py [--check]` | Downloads the three model weights, or checks offline that they are cached |
| `python scripts/package_release.py [--ref TAG]` | Builds the submission source zip from one commit and checks it for secrets |

## Setup

Use Python 3.11, 3.12 or 3.13 (every result was verified on 3.11; 3.10 cannot install the locked versions). The same lock file installs on Linux and Windows.

```bash
python -m venv .venv && source .venv/bin/activate       # Windows: .venv\Scripts\activate
python -m pip install -r requirements-lock.txt           # exact versions we verified with
python -m pip install -e . --no-deps
cp .env.example .env      # add your Cloudflare account ID and Workers AI token; never commit .env
python scripts/check_providers.py
python scripts/download_models.py                        # model weights, about 1.7 GB, once

streamlit run app/app.py                                 # dashboard (Mock Mode on by default)
AGRIAGENT_DEMO=1 streamlit run app/app.py                # demo preset: real mode, Crop Context = Sugar Beet
```

The demo preset is opt-in (also `http://localhost:8501/?demo=1`). It only changes where the two
controls start; without it the defaults above stay unchanged.

`requirements-lock.txt` pins every package to the version the tests and the held-out run used
(snapshot of 30 October 2026; with `uv pip` add `--index-strategy unsafe-best-match`). `pyproject.toml` and `requirements.txt` give only ranges, so a plain
`pip install -e .` can pull newer, untested versions. Before a demo without reliable internet, run
`python scripts/download_models.py --check`: if it passes, real mode starts offline (Cloudflare
still needs a network; without one the app says so and continues). A Kaggle token
(`~/.kaggle/access_token`) is needed only to download the evaluation data.

## Packaging for submission

```bash
python scripts/package_release.py --ref v1.0.0           # after the code freeze tag
```

This writes `dist/AgriAgent-<version>-<ref>-source.zip` from the tagged commit only (git archive:
no `.env`, datasets, weights or outputs), scans it for keys and for every value in your local
`.env` without printing them, and writes a SHA-256 checksum next to it. Share the zip only if it
prints PASS.

## Checks (same as CI)

```bash
ruff check . && ruff format --check .
mypy --config-file pyproject.toml src/
PYTHONPATH=. python -m unittest discover tests
PYTHONPATH=. python tests/e2e/runner.py --all
```

Passing tests show the code behaves correctly on test inputs. They do not show model accuracy or field safety.

## Team

Counted from the repository (`CONTRIBUTIONS.md`, regenerated by `python scripts/contributions.py`):

| Member | Commits | Current code | Built |
|---|---|---|---|
| Chaitanya Shinde (lead) | 100 of 106 | 97.4% | Design, vision pipeline, safety gate, plant rules, escalation agent, System 2 integration, all experiments, all fixes, report and slides |
| Amit Ingle | 4 | 1.4% | First dashboard (4 Oct); system test cycles 0 and 2 (cycle 2: 24 of 24 pass); v1.0.0 release preparation |
| Sumant Vetal | 1 | 1.3% | First version of the System 2 code (5 Oct) |
| Sahil Chavan | 1 | 0% | Dataset downloader and fixture sample (4 Oct) |

Guided by Prof. V. D. Dhore · Department of Computer Engineering, VJTI · 2026.
