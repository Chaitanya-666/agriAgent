// Concise project details for the co-guide, Prof. Saurabh Dalvi (asked 1 Dec 2026, before the
// 7 Dec report/presentation check). Every number is from the report (docs/report_latex/main.pdf).
// Build: cd docs && typst compile AgriAgent_Project_Details.typ
#import "template.typ": *
#show: doc.with(
  title: "AgriAgent: Project Details",
  subtitle: "A Safety-Gated Zero-Shot Vision Pipeline for Crop–Weed Spot Spraying",
  date: "December 2026",
)
#set heading(numbering: none)
#set par(spacing: 0.75em)

#grid(
  columns: (5.6em, 1fr), row-gutter: 5pt,
  [*Team*], [Chaitanya Shinde (231070066, lead) · Amit Ingle (231070020) · Sumant Vetal (241070906) · Sahil Chavan (241070909)],
  [*Guide*], [Prof. V. D. Dhore #h(1em) *Co-guide:* Prof. Saurabh Dalvi],
  [*Programme*], [B.Tech Computer Engineering, Dept. of Computer Engineering and IT, VJTI, 2026–27],
  [*Code*], [#link("https://github.com/Chaitanya-666/agriAgent")[github.com/Chaitanya-666/agriAgent] (release v1.0.0)],
)

= The problem in one paragraph
Farmers spray herbicide over the whole field, although weeds cover only a small part of it. A *spot sprayer* sprays only the weeds, but it needs a camera system that can tell a weed from a crop plant. Normal deep-learning models do this well only after training on thousands of labelled photos of that field. *Zero-shot* foundation models (Grounding DINO + SAM 2, the "Grounded SAM" pipeline) need no training: you just type "weed". *Our question:* can such a pipeline decide safely where to spray, and what must be added so that it never sprays the crop?

= Objectives
+ Run Grounding DINO and SAM 2 zero-shot on a laptop GPU (8 GB) on sugar beet and cotton photos, with no training.
+ Build a *deterministic safety gate* that is the only authority on what is sprayed and withholds anything uncertain.
+ Measure crop pixels sprayed, weed recall and herbicide saved on photos with official labels, using a held-out set evaluated once.
+ Test one bounded *escalation agent* (vision-language models) on the plants the gate withholds.
+ Give herbicide advice only from the *ICAR* herbicide bulletin, never an invented dose.
+ Deliver a working app with a GeoJSON spray map and a farmer summary in English, Hindi or Marathi.

= How it works
#table(
  columns: (auto, 1fr),
  [Step], [What happens],
  [1 Detect], [Grounding DINO finds plants named in the prompt (`weed . sugar beet plant .`) and draws boxes.],
  [2 Segment], [SAM 2 turns each box into an exact plant outline (mask).],
  [3 Plant rules], [Four simple rules label each plant crop / weed / unsure: overlap with crop, on the planting row, size vs. the crop, off-row.],
  [4 Safety gate], [Plain code (no AI) decides the spray map: spray only confident weeds, never a crop, withhold the rest with a reason.],
  [5 Advice], [Optional agent reviews withheld plants (advice only); herbicide comes from the ICAR table; summary for the farmer.],
)
Steps 1–4 run on the laptop GPU in about *0.6 s per photo*. Cloud models (Qwen 3.8, Clef Flash) only advise; they never decide what is sprayed.

= Data
- *Sugar beet:* 120 photos with official labels (Kaggle sugarbeetsAndweeds): 30 for development, 90 held out and evaluated once.
- *Cotton:* 8 photos from CottonWeedDet3. *Herbicides:* ICAR–DWR bulletin No. 22.
- No model was trained or fine-tuned; the photos are test data only.

= Key results (90 held-out sugar beet photos)
#table(
  columns: (1fr, auto, auto, auto),
  align: (left, right, right, right),
  [Method], [Crop sprayed ↓], [Weed recall ↑], [Herbicide saved],
  [Grounded SAM alone (text labels)], [65.5 %], [1.8 %], [85.0 %],
  [*AgriAgent* (plant rules + safety gate)], [*8.8 %*], [*77.9 %*], [*95.0 %*],
)
- *Finding 1:* text prompts alone do not separate crop from weed; the masks are good, the labels are not.
- *Finding 2:* four transparent rules plus a gate recover most of it, with no training.
- *Finding 3:* the escalation agent never approved spraying a crop (13 of 14 "crop" verdicts right) but found no weeds: safe, not effective.

= Technology
Python 3.11–3.13 · PyTorch + Hugging Face Transformers · Grounding DINO-tiny, SAM 2-tiny · Cloudflare Workers AI / Groq (Qwen 3.8, Clef Flash) · Streamlit app · GeoJSON export · 270 automated tests (235 unit + 35 end-to-end), GitHub Actions CI · RTX 5050 (8 GB) laptop; also tested on an RTX 3050 (4 GB).

= Deliverables and status
Complete and released (v1.0.0). Report: 52 pages (LaTeX, IEEE references). Presentation: 30 slides. System test cycle passed 24 of 24 cases on a fresh Windows 11 machine. *Limitation:* a research prototype; it must not drive a real sprayer without field trials.

#v(4pt)
#set par(justify: false)
#text(9pt, fill: muted)[Reference materials (base paper, surveyed papers with DOIs, datasets, software) are in the separate sheet _AgriAgent_Reference_Materials.pdf_.]
