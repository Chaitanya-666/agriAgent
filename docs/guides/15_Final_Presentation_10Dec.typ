// Final presentation, Thu 10 Dec 2026, 10:00: the 20-slide deck after the 7 Dec review with
// Prof. Dalvi and Prof. Dhore. Replaces guides 07, 08 and 13 for slide numbers and the split.
//   cd docs/guides && typst compile --root .. 15_Final_Presentation_10Dec.typ
#import "../template.typ": *
#show: doc.with(
  title: "AgriAgent: Final Presentation, 10 Dec",
  subtitle: "The 20-slide deck: who says what, what the panel asked for on 7 Dec, and the new questions",
  date: "8 December 2026 (split per Prof. Dalvi; objective audit)",
)
#set heading(numbering: "1.")
#set text(9.6pt)
#set par(justify: false)

= The plan on one page

*When.* Thursday 10 December 2026, 10:00 (moved from 8 Dec). *Limit:* at most 20 slides, 20–25 minutes, then questions. The deck is `docs/slides/AgriAgent_FYP_Presentation.pptx` (20 slides). The old 30-slide deck and the slide numbers in guides 07, 08, 12 and 13 no longer apply.

*What the panel asked for on 7 Dec (Prof. Dalvi, Prof. Dhore), and where it is now.*
#table(
  columns: (1fr, auto),
  [*Request*], [*Where*],
  [Present AgriAgent as a *helper eye*, never the decision maker: spraying the crop is costlier than missing a weed], [title, 2, 7, 8, 19 + §2],
  [Sugar beet only; remove cotton (the beet work is complete end to end)], [whole deck],
  [Financial cost of spraying and of the camera], [3],
  [3–4 SDGs and how they connect to the objectives], [4],
  [The innovation: a unique flow of pretrained models (gates, escalation)], [7],
  [Flow-of-execution and sequence diagrams], [8, 9],
  [One slide with only the input photo; flow images; input vs output after them; a bigger weed map], [10, 11, 12],
  [Maths stays, but go over it fast], [13],
  [GUI screenshots (very important)], [14, 15],
  [Justify the 1/4 median, or test other numbers], [17 (swept: §4)],
  [VLM and Clef results compared and interpreted], [18],
  [No demo video. After the slides, scroll through the conference paper PDF], [after 20],
  [Chaitanya and Amit take the technical parts; Sumant and Sahil the rest (Prof. Dalvi, 8 Dec)], [split below],
)

*Rules for the talk.* Formal dress. Each person speaks their own slides. *Split (Prof. Dalvi, 8 Dec):* Chaitanya and Amit present everything technical (innovation, diagrams, the pipeline on a photo, maths, results, the ¼ sweep, the model comparison) and take the technical questions. Sumant presents the problem, cost, objectives and SDGs; Sahil the literature, the app tour and the references. *Do not read the slide*: look at the panel, say the two or three lines on your card, point at the picture. Marks come from the slides and the questions, so know your slides cold and the whole project roughly. Maths: one sentence per formula unless asked.

#table(
  columns: (auto, auto, auto, 1fr),
  [*Order*], [*Slides*], [*Presenter*], [*About*],
  [1], [1], [Chaitanya], [Title and team, the one-line pitch (≈ 0.5 min)],
  [2], [2–4], [Sumant], [Motivation and problem, the helper-eye stance; financial cost; objectives + SDGs (≈ 3.5 min)],
  [3], [5–6], [Sahil], [Survey; gaps + base paper (≈ 2.25 min)],
  [4], [7–9], [Chaitanya], [Innovation; activity diagram; sequence diagram (≈ 4 min)],
  [5], [10–13], [Amit], [Input; five steps; input vs output; decision logic and maths, fast (≈ 4 min)],
  [6], [14–15], [Sahil], [The app on a real run; what the farmer sees (≈ 2 min)],
  [7], [16], [Chaitanya], [Headline result on 90 unseen photos (≈ 1.25 min)],
  [8], [17–18], [Amit], [The ¼-median sweep; VLM vs Clef vs rules (≈ 2.5 min)],
  [9], [19], [Chaitanya], [Conclusion and future scope (≈ 1 min)],
  [10], [20 + paper], [Sahil hands over; paper per guide 14], [References (one line). Then the paper PDF, scrolled: Chaitanya, Sahil, Amit, Sumant, Chaitanya (≈ 3 min)],
)
*Who answers what.* Any question about how it works, a number, a formula, the code or the results goes to Chaitanya or Amit. Sumant and Sahil answer questions on their own slides (sources of the costs, why these SDGs, which papers, what the farmer sees) and pass anything deeper on in one line: “Amit will explain how that works.” That is a normal hand-over, not a weakness.

About 21.25 min of slides plus 3 min of paper. If the panel cuts time: slide 5 in one sentence, slides 8–9 in one sentence each, paper in 1 min. Never cut 2, 7, 12, 16 or 17.

= Words to use, words to avoid

The panel's main warning: never pose as the decision maker. The *report and the app still use the older words* ("spray map", "prescription", "crop sprayed %"); if asked, say so plainly.

#table(
  columns: (1fr, 1fr),
  [*Say*], [*Avoid*],
  [“marks likely weeds”, “suggests where to treat”], [“sprays the weeds”, “decides to spray”],
  [“the farmer decides and treats”], [“autonomous”, “the system sprays”],
  [“crop wrongly marked”], [“crop sprayed” (it is the report's name for the same number: say both once if asked)],
  [“advice from the ICAR bulletin”], [“prescription” as if it were an order],
  [“left unmarked because it is uncertain”], [“the model failed”],
)
*If asked “but the app says Spray map / Prescription”:* “The names are from the build. The map shows where a farmer could spot-treat; nothing is connected to a sprayer, and every screen says advisory. We present it as a helper.”

= Slide by slide

Each card: who, time, what to say (not read), and the question most likely to follow.

#let card(n, who, time, say, ask) = block(breakable: false, width: 100%, inset: 6pt, stroke: 0.5pt + rgb("#c9d6cb"), radius: 3pt, below: 7pt)[
  #grid(columns: (4.6cm, 1fr), gutter: 8pt,
    image("img/slides20/s-" + n + ".png", width: 100%),
    [
      #text(weight: "bold", fill: accent)[Slide #n] · #who · #time \
      #text(size: 9pt)[#say] \
      #v(2pt)
      #text(size: 8.8pt, fill: muted)[*If asked:* #ask]
    ]
  )
]

#card("01", "Chaitanya", "30 s", [Names and guide. One line: “AgriAgent looks at a field photo, marks the plants that are likely weeds and protects the crop, with pretrained models only. It is a helper eye: the farmer decides.”], [“Why this title says spot spraying?” Same title as the report (department rule); spot spraying is the use, the farmer does it.])
#card("02", "Sumant", "1.25 min", [Weeds cost ₹92,000 crore a year (Gharde 2018); farmers spend ₹3,700–7,900 an acre on weed treatment (Maity 2026). Weeds are patchy but herbicide goes everywhere. The hard part is telling weed from crop. Our stance: uncertain plants are never marked, because spraying a crop plant costs more than missing a weed.], [“Why not just remove every green thing between rows?” Weeds also grow in the row; and a missed beet is lost yield.])
#card("03", "Sumant", "1.25 min", [Weed treatment ₹3,700–7,900 per acre; herbicide programme ₹1,780–4,640; hand weeding ₹8,100–24,300 (Maity et al. 2026, Table 2, the authors' estimates). Spot spraying machines save 59% herbicide (John Deere, 2024). We need a phone or a ₹3,000 camera, a laptop, and a free cloud tier. The ₹1,180 is an example, not measured.], [“Your own saving?” Our photos show 95% of the area unmarked, but nozzles are coarser than pixels, so we quote the field figure of real machines, not our pixel figure.])
#card("04", "Sumant", "1 min", [Six objectives; O2 is the heart (one gate decides what may be marked). Four of the 17 SDGs with the exact UN targets: 2.4, 3.9, 6.3, 12.4; the orange line says which objectives serve each.], [“Why these four?” Each is about food production or chemicals in people, water or use; less herbicide touches all four.])
#card("05", "Sahil", "1.25 min", [Supervised networks need labels of the same field and drop on new ones; zero-shot models need no labels but reach only 12.1% weed IoU (Chong 2025); colour index and planting rows need no labels at all; VLMs are too unreliable to decide alone (Nasir 2026). Full 25-paper survey in report Ch. 2.], [“Why not train a model?” No labels for a new field; our question was how far pretrained models go.])
#card("06", "Sahil", "1 min", [G2 and G3 are the research gap: nobody measured Grounded SAM on what a farmer cares about. G4 is the design gap: nothing testable between model and farmer. Base: Grounded SAM with SAM 2. Closest: Chong et al., IROS 2025.], [“Did you beat Chong?” No claim: different metric and data; a PhenoBench run is future work.])
#card("07", "Chaitanya", "1.5 min", [*Our innovation.* No model is trained or changed, so the novelty is the flow: (1) cheap evidence first, cloud models only for what is still unsure, under a budget; (2) one deterministic gate decides what is marked, failure means “do not mark”; (3) plant rules calibrated per photo; (4) doses only from the ICAR bulletin. The table: no labels, every mark has a reason, the farmer decides.], [“Isn't this just glue code?” The gate, the rules and the order of evidence are the design; they took Grounded SAM from 1.8% to 77.9% recall and are unit-tested.])
#card("08", "Chaitanya", "1.5 min", [Follow the arrows: detect, segment (re-prompt with a point, at most twice, while quality < 0.85), plant rules, the gate (yellow diamond): pass = marked minus crop pixels, fail = withheld with a reason. Dashed blue: optional agent, advice only. System 2 only if weeds were found; no ICAR row → “ask the agri officer”. Last box: the farmer.], [“Where is this in code?” `VisionWorkflowRunner.run` in `src/workflow.py`; the gate is `spray_map_node` + `deterministic_router.py`.])
#card("09", "Chaitanya", "1 min", [Solid = call, dashed = return. The app calls the runner once; the runner calls the models, then the spray-map node (rules + gate + optional agent); System 2 only if needed. Nothing is ever sent to a sprayer.], [“Is LangGraph used?” The graph is compiled with the same topology; the app calls `runner.run()` directly.])
#card("10", "Amit", "45 s", [This is everything that goes in: one photo (X2-170-0) and the crop name; the system builds the prompt. Photos: public sugarbeetsAndweeds set on Kaggle, 120 photos with official boxes, 30 dev, 90 held out and run once; labels only score.], [“Only 120 photos?” Nothing is trained, so all are test data; the 90 held-out were used once.])
#card("11", "Amit", "1.25 min", [Same photo through each step. DINO boxes the whole photo as “sugar beet plant” 0.58, SAM 2 masks the whole field: the models alone mark nothing. Our rules judge every green patch: red weed, green crop, yellow unsure. The gate marks red minus crop.], [“Why one box?” Small weeds give weak text matches; the detector proposes the biggest thing that fits the words.])
#card("12", "Amit", "1 min", [Input, our output, and the official labels the system never saw: 31 of 36 weeds marked, 0 of 3 beets touched, 98.2% of the photo unmarked. One photo; averages next.], [“Why do some weeds stay unmarked?” Tiny or on the row: on the row we protect, by design.])
#card("13", "Amit", "1 min", [*Fast.* One sentence per box: excess green + Otsu finds plants; four ordered rules give a verdict, first match wins: crop mask ≥ 30% or on the row = crop; if the photo has crop masks, smaller than ¼ of the median crop plant = weed, else unsure; only with no crop masks, off the row = weed; the gate is one AND of checks; metrics are pooled pixel ratios. Derive only if asked (agent example: 2.33 × 4 = 9.33 → P = 0.90).], [“What is Otsu?” Picks the threshold that best separates two classes of pixel values (max between-class variance).])
#card("14", "Sahil", "1 min", [A real run, not mock. Sidebar: real mode, Sugar Beet. REAL banner and a warning: no plant matched sugar beet, so check before using the map. Numbers: 1.8% marked, 47 patches. Photo and marked patches side by side.], [“Why 79.6% saved here but 98.2% before?” The app adds the 10 px buffer around each patch.])
#card("15", "Sahil", "1 min", [Every plant's verdict for the farmer: red, green, yellow. Sugar beet has no ICAR row, so System 2 prescribes nothing and says so. Summary in Marathi (also Hindi, English), warning repeated, safety sentence fixed in code.], [“Can the model invent a dose?” No: dose only from a bulletin row, clamped to its maximum; no row = no dose.])
#card("16", "Chaitanya", "1.25 min", [90 unseen photos, run once with rules frozen. Grounded SAM: 1.8% of weed pixels at 65.5% crop. Our rules: 77.9% at 8.8%. 177 vs 3 of 215 weeds; CIs do not overlap. Honest cost: 104 of 363 beets touched, mostly edge specks.], [“Overfitting?” Dev 71.5%/4.6%, held-out 77.9%/8.8%: similar; nothing trained.])
#card("17", "Amit", "1.25 min", [Rule 3: off-row patch smaller than ¼ of the median beet in the photo = weed. ¼ of the area = half the width: “clearly smaller”. Swept from 0 to 1.5: recall flat at 77.9% from 0.10 up, crop damage rises with the factor. Dev set identical for 0.10–0.50: not tuned. We did not re-pick from held-out data.], [“Then why not 0.10?” It is safer on held-out, but choosing it from the test set would turn it into a training set; future work on new photos.])
#card("18", "Amit", "1.25 min", [16 plant patches from beet photos (10 beets, 6 weeds), each source once. Qwen VLM on Groq 12, row rule 11, Clef 10, the same Qwen on Cloudflare 8 (it called 5 of 10 beets weeds). No source is reliable alone, so the agent needs two to agree (P ≥ 0.85): it never approved a beet but found no weeds. Safe, not effective.], [“Why does the provider matter?” Same model name, different serving; we did not find out which setting differs, so trust is measured per provider (finding F25).])
#card("19", "Chaitanya", "1 min", [Three answers and the limit: labels alone fail; VLM escalation is safe but adds nothing; plain rules + one gate give 77.9% at 8.8% in 0.6 s. Limit: when the detector misses the crop, the off-row rule can mark a whole beet. Future scope. “It marks and explains; the farmer decides.”], [“What would you do next?” PhenoBench weed IoU, BioCLIP features, safer defaults on new photos, a field trial.])
#card("20", "Sahil", "15 s", [“Our references are in IEEE style; the report has all 51. We also wrote this up as a conference paper.” Then the paper PDF: scroll, each author says one line on their section (guide 14). Chaitanya ends: “Thank you. We are happy to take questions.”], [“Status of the paper?” Prepared for AICCoNS 2027 (Springer CCIS), deadline 31 Jan 2027, not yet submitted.])

= The new questions, with the evidence

#table(
  columns: (1fr, 1.6fr),
  [*Question*], [*Answer and source*],
  [Why exactly one quarter?], [Area ¼ = width ½. Swept 0, 0.10 … 1.5, ∞ on the same masks (`scripts/experiment_quarter_median.py`, `docs/results/quarter_median_sweep_20261207.md`). Held-out: recall 77.93% for every factor ≥ 0.10 (76.25% with the rule off); crop wrongly marked 8.38% (0.10) → 8.84% (0.25) → 10.68% (≥ 1.5); beets touched 96 → 104 → 114. Dev: 0.10–0.50 identical. Rule 3 touches 67 patches in 90 photos; most weeds come from the row rule.],
  [Where do the costs come from?], [Maity et al., Front. Agron. 8 (2026), doi 10.3389/fagro.2026.1741164: ₹3,700–7,900/acre (text) and Table 2 (authors' experience; herbicide column includes labour). Gharde et al., Crop Protection 107 (2018) 12–18. Deere news release, 18 Sep 2024 (59%, 1M+ acres). Pi Camera 3: Indian retail ≈ ₹3,000 (Dec 2026).],
  [Is this really an innovation?], [Category 3 of the accepted three (train / modify / unique flow). Measurable effect of the flow: 1.8% → 77.9% weed recall at 65.5% → 8.8% crop, no training, every mark with a reason.],
  [VLM vs Clef numbers differ from the report?], [The report's 16/20, 12/20, 14/20, 13/20 include 4 cotton weed patches; the slide counts only the 16 beet patches: 12, 8, 10, 11.],
  [Agent numbers differ from the report?], [Report: 69 plants over beet and cotton photos. Slide: the 50 in beet photos (0 weed, 13 crop, 37 unsure).],
  [CPU only: how slow?], [Measured 8 Dec on this laptop's i5-13450HX with the GPU hidden: 5.7–13.5 s per photo after a 7.7 s load (6 dev photos). Older docs and the paper say 11–18 s, which was never logged as a measurement; quote 6–14 s.],
  [You said held-out was used once, but the sweep ran on it again?], [The frozen method was evaluated once (18 Oct). The 7 Dec sweep is a sensitivity check the panel asked for; it changed nothing, and choosing a new factor from it would be tuning on the test set. That is why 0.25 stays.],
  [Do plant-rule patches pass the 0.70 score check?], [No: a rule patch has no detector score. The score and quality checks apply to model masks; rule patches are checked by subtracting every crop pixel and by the 85% map ceiling. Slide 13's gate formula shows both parts: S₀ = (model masks that pass) ∪ (rule weeds).],
  [When does “off the row = weed” fire?], [Only when the photo has no crop mask (43 of the 90 held-out photos). With crop masks the size rule decides, and big off-row patches stay unsure. This is why F1 happens: the detector misses the crop, so a whole off-row beet can be marked.],
  [Is the GeoJSON real GPS?], [No. Pixel positions offset from a fixed placeholder point at an assumed 5 mm per pixel (report §1.4 Scope). GPS-tagged maps are future scope.],
  [Why is cotton gone?], [The panel asked to focus on the complete sugar beet track. Cotton has no crop labels, so crop damage cannot even be measured there; it is in the report as a side check (10.4% recall).],
)

= Objective audit (8 Dec): were O1–O6 met?

Checked against the code on `main` (e6c4799), the result files in `docs/results/` and a fresh test run (278 tests OK, 8 Dec). Each row: verdict, the evidence, and the caveat to say before the panel finds it.

#table(
  columns: (2.4cm, 1.3cm, 1.6fr, 1.1fr),
  [*Obj.*], [*Met?*], [*Evidence*], [*Say this caveat*],
  [O1 zero-shot vision on a laptop, no training], [Yes], [Grounding DINO-tiny + SAM 2-tiny, pretrained weights only, no training code. 0.56–0.64 s per photo on the RTX 5050 (8 GB) after loading (report §6, Speed); CPU only 5.7–13.5 s, measured 8 Dec.], [Tiny checkpoints only. The report's O1 also names cotton: there it is only a side check (8 photos, 10.4% recall).],
  [O2 one deterministic gate; uncertain stays unmarked], [Yes], [`spray_map_node` (src/workflow.py) + `deterministic_router.py`: weed label, no crop word, score ≥ 0.70, quality ≥ 0.85, mask ≤ 50% of the photo; rule weeds minus every crop pixel; map > 85% → nothing marked. “Unsure” is never marked. Gate rules have unit tests.], [Score/quality checks apply to model masks; rule patches are checked by crop subtraction and the ceiling (see the questions above).],
  [O3 official labels; held-out once], [Yes], [Boxes copied by script from the dataset's files; 30 dev / 90 held-out; held-out run 18 Oct with rules frozen, a repeat reproduced every number. Slide 16 numbers match `holdout_plant_rules_v3_20261018.md` exactly.], [Box labels, so pixel metrics are approximate. The ¼ sweep reused the held-out set as a check only.],
  [O4 bounded escalation agent], [Yes (negative result)], [`escalation_agent.py`: call budget 12 per photo (row rule 0, Clef 1, Qwen 3), up to 3 plants per photo in the experiment, “weed” needs P ≥ 0.85. `agent_v2_20261018`: 69 plants, 0 weed verdicts, no crop approved; beet photos 50 plants: 0 / 13 / 37 (recounted 8 Dec).], [Safe but adds no weeds; 14 of 69 Groq calls hit the free-tier rate limit. Off by default.],
  [O5 doses only from the ICAR bulletin], [Yes], [`prescription.py`: dose only from a bulletin row, clamped to the bulletin's upper value (rows checked against the PDF, `icar_table_check_20261020.md`), banned list; no row → “no statutory evidence”, zero chemicals, as on slide 15.], [The bulletin has no sugar beet row, so for beet the answer is always “ask the agri officer”. Cotton rows exist (tested on CM_17).],
  [O6 app, GeoJSON, summary EN/HI/MR], [Yes], [`app/app.py` real mode (screenshots, 7 Dec); GeoJSON download; `farmer_summary.py`: facts only from the pipeline, Qwen rewrites them in English/Hindi/Marathi, safety sentences fixed in code, template fallback if the model adds a dose.], [GeoJSON coordinates are placeholders, not GPS. The app still uses older words (“Spray map”, “Prescription”); see §2.],
)

*Other checks in this audit.* Every number on slides 12, 16, 17 and 18 was recomputed from the raw JSON on 8 Dec and matches. Corrected in the deck: the CPU time on slide 3 (was 11–18 s, unmeasured), the plant-rule caption on slide 13 (now states the order exactly as in code), and the slide 8 note (a weak mask is re-prompted at most twice, not once). Open, not changed: the paper still says 11–18 s for the CPU; fix before submission.

= What changed from the 8 Dec deck

30 → 20 slides. Removed: four survey slides (now one), the separate datasets, implementation, F1 and testing slides (F1 is a line in the conclusion; numbers unchanged in the report). Added: cost, SDGs, innovation, activity and sequence diagrams, input, input vs output, two GUI slides, the ¼ sweep, the beet-only VLM comparison. Every number is the same as in the report except the two new beet-only counts and the sweep, which are new measurements of 7 Dec.
