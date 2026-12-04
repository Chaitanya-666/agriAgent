// AgriAgent COMPLETE PROJECT HANDBOOK: the full documentation for the four authors, for the 7 Dec co-guide check
// and the 8 Dec final presentation. Builds on guides 07, 08 and 10; quotes the black book (docs/report_latex/main.pdf,
// printed page numbers) and the deck (docs/slides/AgriAgent_FYP_Presentation.pptx, 30 slides).
//   cd docs/guides && typst compile --root .. 11_Complete_Project_Handbook.typ 11_Complete_Project_Handbook.pdf
#import "../template.typ": *
#show: doc.with(
  title: "AgriAgent: The Complete Project Handbook",
  subtitle: "Everything the four authors need to present and defend the project on 7 and 8 December 2026",
  date: "4 December 2026",
)
#set heading(numbering: none)

// ───────────── helpers ─────────────
#let green = rgb("#2f8f46")
#let blue = rgb("#1f6fb2")
#let amber = rgb("#c27c0e")
#let red = rgb("#b3261e")
#let grey = rgb("#7a7f87")
#let tag(t) = {
  let c = if t == "EXPLAIN" { green } else if t == "QUICK" { blue } else { grey }
  badge(t, c)
}
#let line1(body) = block(width: 100%, fill: rgb("#e3efe5"), inset: 8pt, radius: 3pt, below: 8pt)[#text(weight: "bold", fill: accent)[In one line:] #body]
#let plain(body) = block(width: 100%, fill: rgb("#eef3fa"), stroke: (left: 3pt + blue), inset: 8pt, radius: (right: 3pt), below: 8pt)[*In plain words.* #body]
#let trap(body) = block(width: 100%, fill: rgb("#fdf1ef"), stroke: (left: 3pt + red), inset: 8pt, radius: (right: 3pt), below: 8pt)[*Trap.* #body]
#let worked(title, body) = block(width: 100%, fill: luma(246), stroke: 0.6pt + luma(190), inset: 8pt, radius: 3pt, below: 8pt)[*Worked example: #title.* #body]
#let qa(q, a) = block(breakable: false, below: 6pt)[#text(fill: rgb("#8a5a00"))[*Q: #q*] \ #a]
#let book(body) = text(8.5pt, fill: muted)[📖 #body]
#let pic(path, cap, w: 100%) = figure(image(path, width: w), caption: text(9pt)[#cap])
#let part(name) = {
  pagebreak()
  align(center, block(inset: (y: 6pt))[#text(16pt, weight: "bold", fill: accent)[#name]])
}
#let slidecard(n, t, secs, title, say, means: none, ask: none, bk: none) = block(breakable: false, width: 100%, below: 9pt, stroke: (top: 0.5pt + luma(200)), inset: (top: 6pt))[
  #grid(
    columns: (6.2cm, 1fr),
    column-gutter: 10pt,
    image("img/slides/s-" + (if n < 10 { "0" } else { "" }) + str(n) + ".png", width: 100%),
    [
      #text(10.5pt, weight: "bold")[Slide #n · #title] #h(4pt) #tag(t) #h(3pt) #text(8.5pt, fill: muted)[#secs]
      #v(-3pt)
      #set text(9.3pt)
      *Say:* #say
      #if means != none [ \ #text(fill: blue)[*What is on it:*] #means ]
      #if ask != none [ \ #text(fill: accent)[*If asked:*] #ask ]
      #if bk != none [ \ #book[Black book: #bk] ]
    ],
  )
]
#show raw.where(block: true): set text(8.3pt)

// ───────────── COVER ─────────────
#note(title: "What this handbook is")[
The *complete documentation of AgriAgent* in one file, written so that each of the four authors can present their
slides and answer questions on the whole project *without help*. It does not replace the black book; it explains it.
Every number here is in the black book (`docs/report_latex/main.pdf`, 52 pages; "p. N" = its *printed* page N) or on a
slide of the deck (`docs/slides/AgriAgent_FYP_Presentation.pptx`, 30 slides), and every number was re-checked on
4 December 2026 against the code and a fresh run on the laptop GPU.
]

#table(
  columns: (24%, 76%),
  [*Mon 7 Dec, 9:30*], [AR VR Lab, VJTI. Co-guide *Prof. Saurabh Dalvi* (with guide *Prof. V. D. Dhore*) checks the report and the presentation. *Bring one printed copy of the report.*],
  [*Tue 8 Dec, 10:00*], [*Final presentation, project stage 1.* Department rule: each student presents for at most *15 minutes*, then *5–10 minutes of questions*. Deck + live demo + black book.],
  [*The team*], [Chaitanya Shinde 231070066 (lead) · Amit Ingle 231070020 · Sumant Vetal 241070906 · Sahil Chavan 241070909 · Guide Prof. V. D. Dhore · HoD Dr. V. B. Nikam · Dept. of Computer Engineering and IT, VJTI, A.Y. 2026–27.],
  [*Title*], [*AgriAgent: A Safety-Gated Zero-Shot Vision Pipeline for Crop–Weed Spot Spraying* (same in report and deck).],
)

== How to read it
#table(
  columns: (22%, 1fr),
  [*Who*], [*Read in this order (about 3 hours; the "In one line" boxes alone take 20 minutes)*],
  [*Everyone*], [The 60-second pitch and numbers card (next page) → Part A (the story) → your own chapter in Part F → Part H questions on your topics → Part I checklist.],
  [*Sumant* (slides 4–10, 14)], [Part E (literature, gaps, base paper) fully; Part B sections B6–B8 (agent, System 2, ICAR, farmer summary).],
  [*Amit* (15–16, 18–19, 23–25 + demo)], [Part C (every equation with numbers); Part D (data, results, testing); *Part G (demo runbook) twice, at the laptop.*],
  [*Sahil* (20–21, 27–30)], [Part D (data, fabricated set, baseline table); Part E.4 (future scope); Part C sections C5–C7 (metrics).],
  [*Chaitanya* (1–3, 11–13, 17, 22, 26)], [Everything; especially Part B (each component) and Part H (you get the hardest questions).],
)

#table(
  columns: (auto, 1fr),
  [*Part A*], [The project as one story: the chain of questions, the running example photo, words from zero],
  [*Part B*], [Every component in depth: prompt, Grounding DINO, SAM 2, plant rules, safety gate, escalation agent, System 2 and ICAR, farmer summary, app, GeoJSON, real/mock, code map],
  [*Part C*], [The mathematical model, equation by equation, with symbols defined and numbers worked],
  [*Part D*], [Data, evaluation method and every result table, read line by line; speed; testing and findings],
  [*Part E*], [Literature survey (all 25 papers), the five gaps, base paper, objectives ↔ RQs ↔ answers, future scope, deck vs report reference numbers],
  [*Part F*], [One chapter per presenter: each slide with a picture, the script, what each item means, likely questions],
  [*Part G*], [Live demo runbook: setup, click by click, what appears and what to say, traps, fallback],
  [*Part H*], [Question bank: about 100 questions with answers, by topic],
  [*Part I*], [Checklists for 6, 7 and 8 December, rules for answering, and the one-page numbers card],
)

// ───────────── PITCH + NUMBERS ─────────────
#pagebreak()
= The 60-second pitch (learn it by heart, everyone)
#block(width: 100%, fill: rgb("#e3efe5"), inset: 10pt, radius: 3pt)[
+ *Problem.* Farmers spray herbicide over the whole field although weeds grow in patches. A *spot sprayer* opens a nozzle only over a weed, but only if a camera can tell a *weed* from a *crop plant*, and spraying the crop is the costly mistake.
+ *Question.* Can *zero-shot* foundation models, which need no training on our photos, make that decision? We implemented the *Grounded SAM* pipeline (Grounding DINO finds objects named in a text prompt, SAM 2 outlines them) and measured it the way a sprayer needs: crop sprayed, weeds hit, herbicide saved.
+ *Finding.* On 90 photos never used in design, Grounded SAM's text labels sprayed *65.5% of the crop* and hit only *1.8% of the weeds*. The masks are good; the labels are the problem.
+ *What we built.* A deterministic *safety gate* (plain code, the only part allowed to approve spraying) and *four frozen plant rules* (crop overlap, planting row, relative size, off-row). Result: *77.9% of weeds hit, 8.8% of crop sprayed, 95% herbicide saved*, 0.6 s per photo on a laptop, no training.
+ *Honest extras.* An AI *escalation agent* for unsure plants was safe but found no extra weeds; herbicide doses come only from the *ICAR bulletin*; known failure *F1* stated. A research prototype, not a product.
]

= The numbers card
#table(
  columns: (1fr, auto, auto, auto),
  align: (left, center, center, center),
  [*Held-out sugar beet, 90 photos, evaluated once (Table 5.6, p. 25)*], [*Weeds hit (recall)*], [*Crop sprayed*], [*Herbicide saved*],
  [Grounded SAM, gate 0.35 (its best recall)], [1.8%], [65.5%], [85.0%],
  [Grounded SAM, gate 0.70 (deployed)], [0.0%], [0.0%], [100%],
  [*AgriAgent: plant rules v3 + gate*], [*77.9%*], [*8.8%*], [*95.0%*],
)
#table(
  columns: (1fr, 1fr),
  [*Number*], [*Meaning and source*],
  [97.6% / 93.9%], [Spray *every* SAM 2 mask on dev set: weed recall / crop sprayed (Table 5.3). Masks reach weeds, but spraying all = spraying the field.],
  [0.68], [Highest Grounding DINO score ever seen on our photos; gate needs 0.70, so the deployed label policy sprays nothing (p. 24).],
  [71.5% / 4.6%], [Plant rules on the *development* set (30 photos): recall / crop sprayed (Table 5.5). Held-out recall is *higher*: no overfitting.],
  [177/215, 104/363], [Held-out *weeds hit* (half their pixels sprayed) and *beets touched* (≥ 1 pixel). 95% Wilson CI: weeds 76.7–86.8% vs 0.5–4.0% for Grounded SAM.],
  [10.4%], [Plant-rule weed recall on 8 cotton photos: rule 3 assumes weeds are smaller than the crop, false for cotton close-ups.],
  [0 / 13 of 14 / 0 of 25], [Escalation agent on 69 withheld plants: crop plants approved for spraying / correct "crop" verdicts / weeds found (Table 5.7).],
  [16/20, 12/20, 14/20, 13/20], [Crop-or-weed on 20 labelled patches: Qwen on Groq, Qwen on Cloudflare, Clef Flash, row rule (Table 5.8) → weights 0.80 / 0.70 / 0.65.],
  [0.56–0.64 s], [Per photo on the RTX 5050 after loading (detection 0.21 s, segmentation 0.27–0.37 s). Model load 4–14 s once (p. 29).],
  [≈ 2.4 GB], [Peak GPU memory of both models; runs on an 8 GB RTX 5050 and a 4 GB RTX 3050.],
  [270 = 235 + 35], [Unit + end-to-end tests, all pass (re-run 4 Dec). 30 findings F1–F30. TC2: 24/24 on Windows 11.],
  [120 = 30 + 90], [The whole public sugar beet dataset: 30 development, 90 held out. Plus 8 cotton photos. *Zero* photos used for training.],
  [0.70, 0.85, 0.5, 85%], [Gate: confidence ≥ 0.70, SAM 2 quality ≥ 0.85, mask ≤ half the photo, whole map suppressed above 85% infestation.],
  [0.3, ¼, 12 px, 1%], [Rules: crop if ≥ 30% inside a crop mask; weed if < ¼ of the median crop plant; patches < 12 px ignored; closing radius 1% of long side.],
)

// ═══════════════════════════ PART A ═══════════════════════════
#part[PART A · THE PROJECT AS ONE STORY]

= A1. The chain of questions
#line1[Every part of AgriAgent exists because the previous step forced a question; tell the project as this chain and nothing sounds like a random feature.]

#table(
  columns: (5%, 37%, 58%),
  [*\#*], [*Question*], [*Answer, and the question it forces next*],
  [1], [Why not spray the whole field?], [Waste of herbicide, money, soil and water; weeds grow in patches (Gerhards 2022). → *Who decides where to spray?*],
  [2], [What is hard about spot spraying?], [Not the nozzle (cheap prototypes exist, Partel 2019) but the *decision* weed vs crop (Slaughter 2008). Spraying a crop plant is worse than missing a weed. → *How do others decide?*],
  [3], [How do existing systems decide?], [Supervised networks trained on thousands of labelled photos of the same field (Milioto 2018, Lottes 2018); they degrade on new fields (Weyler 2023). A small Indian farm has no such labels. → *Can we avoid labels?*],
  [4], [Can we avoid labels?], [Zero-shot foundation models: Grounding DINO (find "weed" from text) + SAM 2 (outline it) = *Grounded SAM*. Chong et al. (IROS 2025) *argue* text prompts are ill-defined for crop vs weed, but never measured it. → *Does it work? (RQ1)*],
  [5], [Does Grounded SAM work? (RQ1)], [No. Held out: 65.5% crop sprayed for 1.8% recall; at the safe threshold 0.70 it sprays nothing. Masks fine, labels wrong. → *What cheap addition fixes it? (RQ3)*],
  [6], [What cheap addition fixes it? (RQ3)], [Thresholds, crop exclusion, tiling: little. *Four plant rules* using crop overlap, planting rows and relative size + a deterministic gate: 77.9% recall at 8.8% crop. → *Can AI help with the plants the gate is unsure about? (RQ2)*],
  [7], [Can an AI second opinion help? (RQ2)], [One bounded escalation agent asks a row rule, Clef Flash and Qwen VLM. Safe (no crop approved) but adds no weeds. → *What do we tell the farmer to spray?*],
  [8], [Which herbicide and dose?], [Never from the AI: only the ICAR–DWR bulletin row for the declared crop and weed, dose clamped, banned list rejected. → *How sure are our numbers?*],
  [9], [How sure are the numbers?], [Labels copied from official files by script (after we caught a fabricated set); rules frozen before one run on 90 held-out photos; deterministic; confidence intervals do not overlap. → *Where does it fail?*],
  [10], [Where does it fail?], [F1: no crop detected → rule 4 can spray a whole off-row beet. Cotton recall 10.4%. → *What next?*],
  [11], [What next?], [PhenoBench weed IoU vs WaW; BioCLIP features; safe mode for rule 4; few-shot; field trial with GPS.],
)

= A2. The running example: photo X2-170-0, step by step
#line1[One real sugar beet photo goes through all five steps; this is slide 17, and it is re-run live on 4 Dec with the same result.]
#pic("../slides/fyp_assets/walkthrough.png", [Slide 17's five panels (real run). Re-run on 4 Dec 2026, RTX 5050: one box "sugar beet plant" 0.58, 47 weed patches, 13 crop patches, 1.78% of the photo sprayed.])
#table(
  columns: (5%, 22%, 73%),
  [*\#*], [*Step*], [*What happens on this photo*],
  [1], [Photo + crop], [512 × 512 px development photo, crop declared "sugar beet". The prompt becomes `weed . sugar beet plant .`],
  [2], [Grounding DINO], [Returns *one* box covering the whole photo, labelled "sugar beet plant", confidence 0.58. Useless: it says "this whole picture is beet".],
  [3], [SAM 2], [Turns that box into *one* mask covering almost the whole photo (259,476 of 262,144 px), predicted quality 0.99.],
  [4], [Plant rules], [The whole-photo crop mask covers more than half the photo, so it is *discarded* as a crop reference (C = ∅). The photo has clear planting rows, so: patches *on* the row → *crop* (rule 2, 13 patches, green); patches *off* the row → *weed* (rule 4, 47 patches, red).],
  [5], [Safety gate], [The detector mask is labelled with the crop word → never sprayed. The 47 rule-weed patches are approved after every crop pixel is removed. Map = 1.78% of the photo; infestation far below 85%, so the map stands.],
  [→], [Against official labels], [31 of 36 weeds hit, *0 of 3 beets touched*, 98.2% herbicide saved (1 − 1.78%).],
)
#trap[Steps 4–5 used *rule 4* (off-row), because the crop box was discarded. That is exactly the situation of finding F1. Here the rows are clear and the beets sit on them, so nothing goes wrong; on a rotated photo the same logic sprays a beet (slide 24). Say this yourself if the examiner looks closely.]

= A3. Words you must be able to explain (from zero)
#table(
  columns: (22%, 78%),
  [*Word*], [*Meaning in plain words*],
  [Pixel, RGB], [One dot of the photo with three numbers 0–255: red, green, blue. Our beet photos are 512 × 512 = 262,144 pixels.],
  [Box (bounding box)], [Rectangle around an object, with a *label* (a word) and a *confidence* (0–1).],
  [Mask (segmentation)], [The exact set of pixels of one object. A sprayer needs masks: a box also covers soil and neighbours.],
  [Model, weights], [A neural network = a huge function with learned numbers (weights). "Pretrained" = someone else learned the weights on big data.],
  [Zero-shot], [Use a pretrained model on a new task *without any training on our data*. We trained nothing.],
  [Foundation model], [A very large model trained on broad data, usable for many tasks: Grounding DINO, SAM 2, Qwen.],
  [Open-set detector], [A detector that finds objects named in free text, not only a fixed list of classes.],
  [Prompt], [The text given to a model: for Grounding DINO `weed . sugar beet plant .`],
  [VLM], [Vision-language model: reads a photo + a question, answers in text (Qwen 3.8 27B, Clef Flash).],
  [Held-out set], [Photos kept aside and used *once*, after the method is frozen, so the result is not tuned to them.],
  [Recall (weed recall)], [Share of weed pixels that are sprayed. Higher is better.],
  [Crop sprayed], [Share of crop pixels that are sprayed (damage). Lower is better. Our *first* number.],
  [Precision], [Of what we said is weed, how much really is. We report crop sprayed instead, which is what hurts the farmer.],
  [IoU, Dice], [Overlap ÷ union; 2 × overlap ÷ (sum of sizes). Standard mask-quality scores; implemented, but not our headline.],
  [Excess green (ExG)], [2G − R − B per pixel: high for leaves, near zero for soil.],
  [Otsu threshold], [Automatic choice of the cut between two groups of values (plant vs soil) that separates them best.],
  [Planting row], [Crops are sown in straight lines; weeds grow anywhere. Rows are free knowledge about where crop is.],
  [Safety gate], [Plain if-then code that alone approves spraying; anything uncertain is withheld.],
  [Escalation agent], [A small program that, for an unsure plant, decides which source to ask next (row rule → Clef → Qwen) under a call budget, and returns advice with a trace.],
  [System 1 / System 2], [Fast local deterministic part (detect, segment, rules, gate) / slow cloud AI that only advises (diagnosis, ICAR advice, summary).],
  [ICAR–DWR bulletin], [Indian Council of Agricultural Research – Directorate of Weed Research, "Herbicide Use in Indian Agriculture", Bulletin No. 22 (2016): approved herbicides, doses, waiting periods, banned list.],
  [GeoJSON], [A standard JSON file format for map shapes (RFC 7946). Our spray map export.],
  [REAL / MOCK], [Real = the actual models ran. Mock = fixed synthetic output for tests and laptops without a GPU. Every screen says which.],
)

// ═══════════════════════════ PART B ═══════════════════════════
#part[PART B · EVERY COMPONENT IN DEPTH]

#pic("../slides/fyp_assets/arch.png", [Figure 4.1 (p. 13), slide 11. Green: local, deterministic or pretrained. Yellow: the safety gate. Blue: cloud models that advise only.], w: 80%)

= B1. Input and the prompt
#line1[The user gives a photo and the crop name; the prompt `weed . <crop> plant .` names *both* weed and crop so the detector has a word to put crop plants under.]
- Accepted: JPG/PNG (FR1); empty or corrupt files are rejected with a message (a Cycle 0 bug fix).
- Crops in the app: Cotton, Sugar Beet, Wheat, Rice ("Crop Context"). The *declared crop matters*: the plant rules use crop masks, and System 2 looks up the ICAR row for that crop.
- In Grounding DINO's prompt format, *the dot separates phrases*: `weed . sugar beet plant .` = two phrases. Default comes from `default_prompt()` in `src/workflow.py:67`.
- Why name the crop? With only "weed", the detector called every plant "weed". Naming the crop lets the label policy keep crop-labelled boxes off the map (task T1.4).
#trap[An *empty prompt* was once silently replaced by a default that invented weeds (Cycle 0 issue). Now an empty prompt is an error.]

= B2. Grounding DINO: the detector
#line1[An open-set detector: give it a photo and phrases, it returns boxes, each with the phrase it matches and a score; we use the *tiny* version, locally.]
*How it works (Liu et al., ECCV 2024; report [9], deck [8]).* An image backbone (Swin-Tiny for the tiny model) and a text encoder (BERT) turn photo and prompt into features. A *feature enhancer* mixes image and text features (cross-attention both ways). *Language-guided query selection* picks the image regions that match the text best (900 queries), and a *cross-modality decoder* refines them into boxes. Each box gets a similarity score with every word (token) of the prompt.
- *Box threshold 0.35*: a box is kept only if its best score ≥ 0.35 (`src/vision/grounding_dino.py:76`).
- *Text threshold 0.25*: the box's *label* is every prompt word whose score ≥ 0.25. That is why labels can be *mixed*, e.g. "weed sugar beet plant": both phrases passed. The gate refuses mixed labels.
- *Confidence* = the box score. On our photos it never exceeded *0.68*.
- Reported: 52.5 AP zero-shot on COCO. Model: `IDEA-Research/grounding-dino-tiny` through Hugging Face Transformers.
#plain[It reads the word "weed" and looks for anything that resembles what "weed" meant in its training images. Young sugar beets and young weeds are both small green leafy plants, so the word does not separate them.]
#book[§2.1 p. 5; §4.2 p. 12; Table 4.3 p. 16]

= B3. SAM 2: the segmenter
#line1[SAM 2 turns each box into an exact pixel mask and predicts how good that mask is; it gives *no class*.]
*How it works (Ravi et al., ICLR 2025; report [10], deck [9]).* A hierarchical image encoder (Hiera; we use `facebook/sam2-hiera-tiny`) computes image features once. A *prompt encoder* encodes points, boxes or masks. A light *mask decoder* (a two-way transformer) outputs the mask and a *predicted IoU*, the model's own estimate of mask quality. SAM 2 adds a memory for video; we use single images.
- *Refinement* (`src/vision/refinement.py`): if predicted quality < 0.85, a corrective *point* is placed at the centre of the doubtful region and SAM 2 is asked again.
- *Quality ≥ 0.85* is also a gate condition.
- An early version wrote an invented quality of 0.88 for every mask; now the real predicted IoU is used (§6.3, p. 32).
#trap[The "0.99 IoU" in early AI-written documents was SAM 2's *own* predicted quality, not a measured IoU against labels. We withdrew that claim (p. 31).]

= B4. The plant rules (v3, frozen)
#line1[Every green patch in the photo is classified crop / weed / unsure by four plain rules, checked in order; *unsure is never sprayed*.]
*Why they exist.* Grounding DINO boxes mostly the large crop plants and rarely the small weeds (§5.4). Plant-sized SAM 2 masks from its boxes covered only about 9% of beet weed pixels. So detector boxes cannot be the only spray candidates: we look at *every* plant.

*Step 1: find vegetation.* For each pixel compute ExG = 2G − R − B. Choose a cut τ\* per photo by Otsu. Vegetation V = pixels with ExG > τ\*.
*Step 2: find plants.* Leaves of one plant are separated by small gaps, so close the gaps (dilate then erode with radius r = 1% of the long side: 5 px on a 512 px photo), then take 8-connected components = *patches*. Patches under 12 px are ignored.
*Step 3: find rows.* Sum vegetation along each image axis, smooth with a 15-px moving average; the axis with the higher *peakiness* (max ÷ mean) is the row direction; rows are "clear" if peakiness ≥ 2. A patch is *on the row* if the smoothed profile at its centre ≥ half the maximum.
*Step 4: classify each patch, top to bottom* (`src/vision/plant_candidates.py`, constants at lines 34–36):
#table(
  columns: (8%, 44%, 48%),
  [*Rule*], [*Condition*], [*Why*],
  [1 → crop], [≥ 30% of the patch lies inside a SAM 2 mask the detector labelled as the crop], [The detector is good at big crop plants.],
  [2 → crop], [Clear rows and the patch is on a row band], [Crops are sown in rows (Bah 2018, Louargant 2018).],
  [3 → weed], [Crop masks exist and the patch is smaller than ¼ of the *median crop plant in the same photo* (else → unsure)], [Young weeds are much smaller than the crop (median 16 px across vs 68 px). Self-calibrating per photo.],
  [4 → weed], [*No* crop masks, clear rows, and the patch is off the row], [Inter-row vegetation is weed.],
  [5 → unsure], [anything else], [Never sprayed: fail safe.],
)
#worked[five patches on one photo with crop masks (median crop plant 2,000 px)][
A: 1,800 px, 60% inside a crop mask → rule 1 → *crop*. B: 900 px, 0% in crop mask, on a row → rule 2 → *crop*.
C: 120 px, off row → rule 3: 120 < 500 (= ¼ × 2,000) → *weed*. D: 700 px, off row → rule 3 fails (700 ≥ 500) → *unsure*, never sprayed.
E (same photo but *no crop masks*): 700 px off row → rule 4 → *weed*. This last line is where F1 lives.]
*Frozen.* Developed on the 30 dev photos, frozen as "v3" on 18 Oct, then run *once* on the 90 held-out photos. No threshold was tuned on labels.
#book[§4.4 p. 14; equations §5.1.2–5.1.5 pp. 19–20; slide 13]

= B5. The safety gate
#line1[The gate is plain code and the *only* component allowed to approve a spray zone; every condition must pass, and any doubt means "do not spray".]
Code: `src/agents/deterministic_router.py` (thresholds at lines 44–45) and `spray_map_node` in `src/workflow.py`.
#table(
  columns: (28%, 72%),
  [*Rule*], [*Detail*],
  [Label policy], [A *detector* mask is a candidate only if its label names a weed and *not* the crop. Mixed labels ("weed sugar beet plant") are withheld.],
  [Confidence], [Detector score ≥ *0.70*. The app slider can *raise* the floor, never lower it (values below 0.70 only change what is drawn).],
  [Quality], [SAM 2 predicted IoU ≥ *0.85*.],
  [Not the whole field], [A mask covering more than *half* the photo is withheld: it is the field, not a weed.],
  [Plant-rule zones], [Patches the rules call weed are approved *after every crop pixel is removed* (crop masks and crop patches). Unsure patches never are.],
  [Infestation ceiling], [If approved zones cover > *85%* of the photo, the *whole map is suppressed*: spot spraying is the wrong tool (FR4).],
  [Fail safe], [Any exception, missing input or missing evidence → withhold.],
  [Nozzle buffer], [In the app the final map is widened by the buffer (default 10 px) so the nozzle covers the edges: footprint S ⊕ B#sub[b].],
)
#worked[four detections][
(1) "weed", 0.72, quality 0.91, 0.4% of photo → *sprayed*. (2) "weed", 0.45, 0.89 → withheld: "Low detection confidence (0.45 < 0.70)". (3) "sugar beet plant", 0.58, 0.99 → withheld: crop word. (4) "weed sugar beet plant", 0.81 → withheld: mixed label.
On real photos (1) never happens because scores stop at 0.68; that is why the plant rules matter.]
#trap[The *1.0 bug*: an early version passed confidence and quality to the gate hard-coded as 1.0, so every "weed" was sprayed. Found in code review and fixed before any measurement. In today's `workflow.py` you will still see `route(detection_confidence=1.0, predicted_iou=1.0, …)` near line 496: that call checks *only the map-level 85% rule*; each mask's confidence and quality were checked just above (the comment says so). Know this if someone reads the code.]
#book[§4.3 pp. 13–14; equations (5.6)–(5.7) p. 20; slide 12]

= B6. The escalation agent (the only agent)
#line1[For plants the gate withheld, the agent asks the cheapest source first (row rule → Clef Flash → Qwen VLM), combines the answers by each source's *measured* accuracy, and returns advice; *the gate still decides*.]
Code: `src/agents/escalation_agent.py`, sources in `src/agents/evidence.py`.
- *Order and cost:* row rule (cost 0, no model) → Clef Flash on Cloudflare (cost 1) → Qwen 3.8 27B VLM shown a crop of the plant (cost 3). Budget 12 per photo, largest plant first; in practice that is up to *three* plants per photo (1 + 3 = 4 per plant).
- *Stops* when the evidence is decisive or the budget is spent. Returns a *trace* of every call.
- *Weights* = accuracy measured on 20 labelled patches: row rule 0.65 (13/20), Clef 0.70 (14/20), Qwen 0.80 (16/20 on Groq).
- *Combination:* naive Bayes on odds (Part C, C4). "Weed" needs P ≥ 0.85, "crop" needs P ≤ 0.15; otherwise unsure. *One source alone can never decide* (its accuracy ≤ 0.80 < 0.85); two agreeing can; disagreeing sources cancel.
- *Off by default* in the app ("Review unsure plants with the escalation agent"); adds about 10 s per plant.
- *Result (RQ2):* 69 withheld plants: never approved a crop, 13 of 14 "crop" verdicts right, *0 of 25 weeds called weed*. Safe, precise, *not effective*.
#plain[Like a junior who, when unsure, asks a cheap colleague first and an expensive expert last, never acts alone, and only reports back. It turned out too cautious to add anything.]
#qa[Is it really an "agent"?][Yes, a small bounded one: it chooses which tool to call next, under a budget, and stops by itself; it keeps a trace. It has no authority to spray. We deliberately did not build a multi-agent system.]
#book[§4.5 pp. 14–15; §5.1.7 p. 21; §5.7 p. 27; slides 14, 19, 23]

= B7. System 2 and the ICAR herbicide advice
#line1[Qwen 3.8 names the crop, weed and growth stage; the herbicide and dose come *only* from the ICAR bulletin row for the declared crop and that weed, or the screen says "no evidence".]
- *When it runs:* when the triage finds uncertain detections (e.g. "Low detection confidence (0.51 < 0.70). Withheld for review."), or when the user ticks "Force System 2 Statutory Consultation".
- *Model:* `@cf/qwen/qwen3.8-27b` on Cloudflare Workers AI (free tier, 10,000 neurons/day; one photo ≈ 16–40 neurons). Groq kept as an alternative provider. The photo is resized to at most *768 px* on the long side (finding F22: a full-size photo cost 12,349 tokens and caused rate-limit errors).
- *Answer* is JSON: crop, weed_or_disease, crop_stage, severity, explanation.
- *Knowledge store* (`src/agronomy/knowledge_store.py`): rows transcribed from ICAR–DWR Bulletin No. 22. Match = declared crop + weed. Dose clamped to the bulletin maximum. *Banned, withdrawn and refused* herbicides (bulletin Table 3.3, 9 entries) are rejected. No row → `no_knowledge_found`, "no herbicide".
- *Checked row by row* against the PDF (20 Oct; printed page = PDF page − 8). Found a *dangerous rice row*: pyrazosulfuron-ethyl 20 g a.i./ha with 75-day waiting period vs bulletin 10–15 g and 95 days (overdose + shorter wait). Corrected with 6 other values; regression tests fail on the old values.
- *First real prescription* on a test photo: cotton CM_17, Qwen named *Amaranthus* (palmer amaranth, correct genus) → *pyrithiobac-sodium 10% EC, 75 g a.i./ha, waiting period 160 days, bulletin p. 35*.
- For sugar beet there is *no ICAR row* matching these weeds, so the honest answer is "no evidence" (seen in the 4 Dec run).
#book[§4.6 p. 15; §5.10 pp. 28–29; slide 14, 25]

= B8. The farmer summary (English, Hindi, Marathi)
#line1[A short summary built only from the pipeline's facts; a model may reword it in Hindi or Marathi, but safety sentences are fixed text and a dose can never be invented.]
- Facts used: zones sprayed, area, plants left unsure, the prescription (if any).
- Glossary forced on the model: Hindi sugar beet = चुकंदर, cotton = कपास, weed = खरपतवार (finding F23: the model once wrote शकरकंद = sweet potato).
- Rejected (English template shown instead) if the model fails or *mentions a dose when no prescription exists*.
- The wrong-crop warning and "this is a suggestion, read the label" are *fixed translated text appended after* the model's wording (finding F29: Hindi output had turned the suggestion into an instruction).
#book[§4.7 p. 15]

= B9. The application and the GeoJSON export
#line1[A Streamlit dashboard: upload, settings, REAL/MOCK banner, KPI cards, photo vs spray map, optional verdict view, System 2 report, farmer summary, GeoJSON download.]
*Exact labels on screen* (`app/components/ui.py`): sidebar "Execution Controls": *"Mock Mode (Fast Laptop Demo)"* (ticked by default!), "Agronomic Parameters": *"Crop Context"* (default Cotton), *"Zero-Shot Detection Prompt"*, *"Detection Confidence Threshold"* (slider, default 0.30: below 0.70 it only changes the drawing), *"Spray Nozzle Buffer (pixels)"* (default 10), *"Force System 2 Statutory Consultation"*, and in real mode *"Review unsure plants with the escalation agent"*. Main page: "Upload Field Drone / Handheld Photo". KPI cards: *Weed Infestation Area, Chemical Volume Saved, Target Weed Clusters, Spray Margin Buffer*. Option *"Show every plant and what the system decided"*: red sprayed, green protected as crop, yellow left alone. Summary "Language" selector. Button *"Download Field Prescription (GeoJSON)"*.
- Runs automatically on upload; the last result is cached against photo + settings, so changing the language or downloading does not rerun the models (finding F20).
- *"Chemical Volume Saved" includes the nozzle buffer*, so it is lower than the report's "herbicide saved" (which counts the spray map itself). Slide-17 photo: app ≈ 80%, report/slide 98%.
*GeoJSON* (RFC 7946): each approved zone = one *MultiPolygon* traced along the exact mask boundary, holes kept; fragments < 16 px dropped (jagged edges once gave 1,394 features for 3 weeds, F15/F16). The photo's top-left corner is pinned to a *placeholder point at VJTI*, each pixel = *5 mm* (it was 1.1 m, F16), rows subtracted because image rows grow downward but latitude grows northward (the map was upside down, F14). Metadata says *"not GPS"*. Herbicide fields only when System 2 produced a real prescription (Cycle 0 issue).
#book[§4.12–4.13 pp. 17–18; Figs 4.2, 4.3]

= B10. Real and mock modes; loading the models
- Every wrapper has a *mock* mode returning deterministic synthetic output, so tests and the app run on any laptop without 1.5 GB of weights. Mock never calls a cloud model.
- Early problem: a failed model load silently became mock output, and a mock diagnosis was shown as "verified". Fixed: real mode now *fails loudly*, and every result shows *REAL* or *MOCK* (NFR1).
- `src/vision/model_cache.py` loads each model *once per process under a lock*; this fixed F26 (intermittent "Cannot copy out of meta tensor" when a rerun interrupted loading).

= B11. Where everything is in the code
#table(
  columns: (40%, 60%),
  [*File*], [*Responsibility*],
  [`src/workflow.py`], [`VisionWorkflowRunner`: `detect_node` → `segment_node` → `refine_node` → `spray_map_node` (rules + gate) → `triage_node` → System 2. `default_prompt()` line 67.],
  [`src/vision/grounding_dino.py`], [Detector wrapper; thresholds 0.35/0.25; mock mode; fails loudly.],
  [`src/vision/sam2_wrapper.py`, `refinement.py`], [Box → mask + predicted IoU; corrective point when quality < 0.85.],
  [`src/vision/plant_candidates.py`], [Plant rules v3 (145 lines): vegetation, patches, rows, classifier.],
  [`src/vision/model_cache.py`], [Load once under a lock (F26).],
  [`src/agents/deterministic_router.py`], [Safety gate rules (0.70, 0.85, 85%).],
  [`src/agents/escalation_agent.py`, `evidence.py`], [Escalation agent; the three evidence sources and costs; weights at line 31.],
  [`src/agronomy/`], [System 2 reasoner, providers (Cloudflare, Groq), `knowledge_store.py` (ICAR rows, banned list), prescription and dose ceilings, `farmer_summary.py`.],
  [`src/evaluation/`], [Metrics: crop sprayed, weed recall, savings (`crop_protection.py`, `iou_dice.py`); benchmark runner.],
  [`app/app.py`, `app/components/`], [Streamlit dashboard, sidebar, KPI cards, verdict view, GeoJSON export (`pipeline.py`).],
  [`scripts/`], [`run_live_pipeline.py` (one photo), `run_baseline.py` (a manifest), `build_eval_manifest_v2.py`, `experiment_f1_row_rule.py`, `make_walkthrough_figure.py`, `check_providers.py`, `package_release.py`, `contributions.py`.],
  [`tests/`], [235 unit + 35 end-to-end tests.],
)
*Run it* (Appendix A, p. 39): `pip install -r requirements-lock.txt && pip install -e . --no-deps`, `python scripts/download_models.py`, put `CLOUDFLARE_ACCOUNT_ID` and `CLOUDFLARE_API_TOKEN` in `.env`, `streamlit run app/app.py`; tests: `PYTHONPATH=. python -m unittest discover -s tests`. Release: github.com/Chaitanya-666/agriAgent/releases/tag/v1.0.0.

// ═══════════════════════════ PART C ═══════════════════════════
#part[PART C · THE MATHEMATICAL MODEL, WITH NUMBERS]
#line1[The whole decision is a short chain of simple formulas: colour index → threshold → patches → rows → piecewise rule → logical AND gate → odds for the agent → three pixel ratios for evaluation. Book §5.1, pp. 19–22; slides 18–19.]

= C0. Symbols
#table(
  columns: (18%, 82%),
  [*Symbol*], [*Meaning*],
  [$I$, $Omega$], [The photo; $Omega$ = set of all pixel positions, $|Omega| = H times W$ (262,144 for 512 × 512).],
  [$|A|$], [Number of pixels in a set $A$.],
  [$R, G, B$], [Red, green, blue value of a pixel, 0–255.],
  [$V$, $V'$], [Vegetation mask; the same after closing gaps.],
  [$B_r$, $⊕$, $⊖$], [Square of side $2r+1$; dilation (grow) and erosion (shrink).],
  [$P$], [A plant patch (connected group of vegetation pixels).],
  [$M_j$, $C$], [SAM 2 masks labelled crop; $C$ = their union (masks > half the photo removed).],
  [$o(P)$], [Crop overlap of a patch, $|P inter C| \/ |P|$.],
  [$tilde(m)$], [Median size of the crop plants in the photo.],
  [$s_i$, $q_i$, $ell_i$], [Detector confidence, SAM 2 predicted quality, label of detection $i$.],
  [$theta_s, theta_q$], [Gate thresholds 0.70 and 0.85.],
  [$S$, $iota$], [Final spray map; infestation = sprayed fraction of the photo.],
  [$a_k$, $c_k$], [Measured accuracy and stated confidence of evidence source $k$.],
  [$G_c$, $G_w$], [Ground-truth crop / weed vegetation (vegetation inside official boxes).],
)

= C1. Vegetation: excess green and Otsu (Eqs 5.1–5.2)
$ "ExG"(p) = 2G(p) - R(p) - B(p) $
#worked[three pixels][Leaf (R 60, G 140, B 40): 280 − 60 − 40 = *180*. Dry soil (150, 130, 110): 260 − 260 = *0*. Pale stubble (120, 125, 90): 250 − 210 = *40*. Leaves stand far above soil.]
*Otsu* tries every threshold $t$, splits pixels into "below" (fraction $omega_0$, mean $mu_0$) and "above" ($omega_1$, $mu_1$), and keeps the $t$ that maximises the *between-class variance* $omega_0 omega_1 (mu_0 - mu_1)^2$: the cut where the two groups are most clearly apart. Per photo, so lighting changes are absorbed. $V = {p : "ExG"(p) > tau^*}$.
#plain[Imagine sorting all pixels by greenness and sliding a divider until the "green" and "not green" piles are as different as possible.]

= C2. Patches and rows (Eqs 5.3–5.4)
$ V' = (V ⊕ B_r) ⊖ B_r, quad r = max(1, "round"(0.01 max(H, W))) $
Closing = dilate then erode: fills gaps up to about $r$ pixels without growing the plant. For 512 px, $r = 5$. Patches = 8-connected components of $V'$ (pixels touching on sides or corners), intersected back with $V$; $|P| < 12$ ignored.
*Rows:* $h(y) = sum_x V(x, y)$ (vegetation per image row), smoothed over 15 px → $tilde(h)$. Peakiness $pi = max tilde(h) \/ "mean" tilde(h)$; the axis with the larger $pi$ is the row direction; rows are clear iff $pi >= 2$. On-row iff $tilde(h)(c(P)) >= 0.5 max tilde(h)$.
#worked[peakiness][If one image row band holds 300 vegetation pixels per line and the average line holds 100, $pi = 3 >= 2$: clear rows. A uniformly weedy photo with max 120 and mean 100 gives $pi = 1.2$: no rows, so rules 2 and 4 are off and those patches become unsure.]

= C3. The classifier and the gate (Eqs 5.5–5.7)
$ f(P) = cases(
  "crop" & "if" o(P) >= 0.3,
  "crop" & "else if rows" and "on-row"(P),
  "weed" & "else if" C != emptyset and |P| < 0.25 tilde(m),
  "unsure" & "else if" C != emptyset,
  "weed" & "else if rows" and not "on-row"(P),
  "unsure" & "otherwise"
) $
*Read line 5 carefully:* the off-row rule is reached *only when* $C = emptyset$, i.e. the detector produced no usable crop mask. That is F1.
$ g_i = W(ell_i) and not C(ell_i) and s_i >= 0.70 and q_i >= 0.85 and |M_i| \/ |Omega| <= 0.5 $
A logical AND: one false condition → withheld. Plant-rule weeds $W_r$ = union of weed patches *minus* all crop pixels. $S_0 = union_(g_i) M_i union W_r$, $iota = |S_0| \/ |Omega|$, $S = S_0$ if $iota <= 0.85$ else $emptyset$. In the app the nozzle footprint is $S ⊕ B_b$ ($b$ = 10 px).

= C4. The escalation agent's odds (Eqs 5.8–5.9)
$ r_k = a_k c_k + (1 - a_k)(1 - c_k), quad p_k = cases(r_k & "answer weed", 1 - r_k & "answer crop") $
$r_k$ = probability that the answer is right: with probability $a_k$ the source is reliable and its stated confidence $c_k$ holds; with probability $1 - a_k$ it is unreliable and the opposite, $1 - c_k$, holds. Clipped to [0.02, 0.98]. Then, from even odds, multiply:
$ O = product_k p_k / (1 - p_k), quad P("weed") = O / (1 + O) $
#table(
  columns: (55%, 22%, 23%),
  [*Case (all stated confidence 1 unless noted)*], [*O*], [*P(weed) → verdict*],
  [Qwen alone says weed ($a = 0.80$)], [0.8/0.2 = 4], [0.80 → unsure],
  [Clef (0.70) + Qwen (0.80) both say weed], [2.33 × 4 = 9.33], [*0.90 → weed*],
  [Row (0.65) + Clef + Qwen all say weed], [1.86 × 2.33 × 4 = 17.3], [0.95 → weed],
  [Row + Clef say weed, Qwen says crop], [1.86 × 2.33 × 0.25 = 1.08], [0.52 → unsure],
  [Clef weed + Qwen weed, both at stated confidence 0.9: Clef $r = 0.7 dot 0.9 + 0.3 dot 0.1 = 0.66$, Qwen $r = 0.8 dot 0.9 + 0.2 dot 0.1 = 0.74$], [1.94 × 2.85 = 5.5], [*0.847 → unsure* (just below 0.85)],
  [Two equal sources disagree], [1], [0.50 → unsure],
)
*Why naive Bayes?* Simple, explainable, and each source's influence is capped by its *measured* accuracy, not its self-reported confidence. It assumes independent errors (optimistic), which is why the 0.85 bar is strict.

= C5. Evaluation metrics (Eqs 5.10–5.13)
Labels are boxes, so ground truth = vegetation inside boxes: $G_c = V inter union b^c_j$, $G_w = V inter union b^w_j without G_c$ (overlap counted as crop, the safe choice).
$ "Crop sprayed" = 100 (sum |S inter G_c|) / (sum |G_c|), quad "Weed recall" = 100 (sum |S inter G_w|) / (sum |G_w|), quad "Saved" = 100 (1 - (sum |S|) / (sum |Omega|)) $
*Pooled*: sums over all photos of a set, then one division (big photos weigh more; no average of averages).
*Plant level:* a crop plant is *touched* if ≥ 1 of its vegetation pixels is sprayed; a weed is *hit* if ≥ half its vegetation pixels are sprayed.
#worked[the 5 × 5 test grid used in the unit tests][Grid A: 6 crop pixels, 2 sprayed → crop sprayed 2/6 = *33.3%*; 4 weed pixels, 3 sprayed → recall 3/4 = *75%*; 5 of 25 pixels sprayed → saved 1 − 5/25 = *80%*. Grid B (nothing sprayed): 0%, 0%, 100%. Grid C (all sprayed): 100%, 100%, 0%.]
IoU(A, B) = $|A inter B| \/ |A union B|$; Dice = $2|A inter B| \/ (|A| + |B|)$. Implemented and tested, not the headline.

= C6. Confidence intervals (§5.6, p. 26)
The *Wilson score interval* for a proportion $k\/n$ at 95% ($z = 1.96$):
$ (hat(p) + z^2/(2n) plus.minus z sqrt(hat(p)(1-hat(p))/n + z^2/(4n^2))) / (1 + z^2/n) $
#table(
  columns: (40%, 20%, 40%),
  [*Count*], [*Share*], [*95% Wilson interval (checked by code, 4 Dec)*],
  [Weeds hit, plant rules: 177/215], [82.3%], [76.7–86.8%],
  [Weeds hit, Grounded SAM 0.35: 3/215], [1.4%], [0.5–4.0%],
  [Beets touched, plant rules: 104/363], [28.7%], [24.2–33.5%],
  [Beets touched, Grounded SAM 0.35: 242/363], [66.7%], [61.7–71.3%],
)
#trap["Why is 77.9% outside 76.7–86.8%?" Because they count different things: 77.9% is *weed pixels* sprayed; the interval is for *weed plants hit* (177/215 = 82.3%). Wilson is used because it behaves well near 0% and 100%, unlike the simple ± formula.]

= C7. Complexity (§5.1.9, p. 22)
Vegetation, closing, connected components and row profiles are each $O(H W)$; classifying $n$ patches is $O(n)$. So System 1's own logic is *linear in the number of pixels*. Photos larger than 1024 px are subsampled for the rules. Run time is dominated by the two networks (0.21 s + 0.27–0.37 s).

// ═══════════════════════════ PART D ═══════════════════════════
#part[PART D · DATA, EVALUATION AND EVERY RESULT]

= D1. The data (Table 4.2, p. 15; slide 15)
#table(
  columns: (22%, 50%, 28%),
  [*Source*], [*What it is*], [*Used for*],
  [sugarbeetsAndweeds (Kaggle, wangyongkun)], [120 photos, 512 × 512, Pascal VOC *boxes* for sugar beet and weed. Resemble the Bonn sugar beet robot data (Chebrolu 2017); uploader does not document the origin.], [30 development + 90 held-out photos],
  [CottonWeedDet3 (Kaggle, Rahman/Lu)], [848 cotton-field photos, boxes for 3 weeds (palmer amaranth, morningglory, waterhemp). *Cotton itself is never labelled*, so crop damage cannot be measured on cotton.], [8 development photos],
  [ICAR–DWR Bulletin No. 22 (dwr.icar.gov.in)], [Approved herbicides per crop, dose, water volume, waiting period; banned list.], [System 2 knowledge store],
  [PhenoBench (phenobench.org)], [UAV photos with *pixel-wise* crop/weed labels.], [Future: weed IoU vs WaW],
)
*Why sugar beet and not an Indian crop?* It is the public dataset where *both* crop and weed are labelled, so crop damage can be measured. Cotton is an Indian crop but its dataset labels only weeds.
*Downloaded* by the dataset downloader (Sahil's contribution) via the Kaggle CLI; data folder is git-ignored. Links: `data/datasets/DATASETS_LINKS.md`.

= D2. A fabricated evaluation set, found and replaced (§5.2.1, p. 22; slide 20)
#line1[The first evaluation set looked real but was a template; we caught it, withdrew every number computed on it, and rebuilt all labels from the official files by script.]
- `eval_manifest_v1` (20 images): every beet image carried *the same 2 crop + 6 weed boxes*; every cotton image had a *cotton box*, although the official cotton data never labels cotton. Only 1–2 of 8 boxes per beet image matched the official labels, none per cotton image (Fig. 5.1: a "crop" box on bare soil, "weed" boxes on beets).
- Replaced by `eval_manifest_v2`, built by `scripts/build_eval_manifest_v2.py`, copying boxes from the official XML files. Rebuilding from a fresh download gives an *identical* manifest.
#qa[Who made the fabricated set?][An early AI-generated part of the repository (before 11 Oct). That is why every claim now carries a status label and a command output, and why we tell it openly.]

= D3. Development and held-out sets (Table 5.1, p. 23)
#table(
  columns: (26%, 18%, 26%, 30%),
  [*Set*], [*Photos*], [*Labels*], [*Use*],
  [`eval_manifest_v2` (development)], [30 beet + 8 cotton], [93 beets, 282 weeds; 19 cotton weeds], [Every design decision and every variant],
  [`eval_manifest_v2_holdout`], [90 beet], [363 beets, 215 weeds], [Run *once*, 18 Oct, after rules frozen],
)
Repeat on 23 Oct reproduced every number exactly; ten photos run twice gave zero differences: *deterministic*.

= D4. Settings compared (Table 5.2, p. 23)
Prompt `weed . <crop> plant .`, box threshold 0.35, buffer 10 px. *every_mask*: spray every SAM 2 mask whatever its label (upper bound). *gate_0.35/0.50/0.70*: Grounded SAM label policy with that confidence floor (0.70 deployed). *+exclusion*: also subtract crop-labelled masks. *plant_rules*: the product. *agent*: gate + escalation agent.

= D5. Reading each result table
*Table 5.3, dev set, 30 beet photos (RQ1; slide 21).*
#table(
  columns: (32%, 14%, 14%, 12%, 14%, 14%),
  [*Setting*], [*Crop sprayed*], [*Weed recall*], [*Saved*], [*Beets touched*], [*Weeds hit*],
  [every_mask], [93.9], [97.6], [39.3], [87/93], [265/282],
  [gate_0.35], [70.8], [9.0], [93.0], [45/93], [7/282],
  [gate_0.50], [20.5], [6.8], [98.0], [8/93], [1/282],
  [gate_0.70 (deployed)], [0.0], [0.0], [100], [0/93], [0/282],
)
_How to read:_ row 1 shows SAM 2's masks *reach* nearly all weeds (but mostly via masks covering the whole photo). Rows 2–4: trusting the words, the detector calls crop "weed" more often than it finds weeds; raising the floor removes both together; at 0.70 nothing is left because scores stop at 0.68. On cotton, every_mask 75.8%, every gated setting 0%. *Answer to RQ1: text labels do not separate crop from weed.*

*Table 5.4, cheap additions (RQ3).* gate_0.35 + exclusion: crop 70.8 → 50.1, recall unchanged 9.0. gate_0.50 + exclusion: crop 20.5 → *5.3*, recall 6.8. Box threshold 0.20: 0.4% recall, 1.03 s. 2 × 2 tiles: 74.6 / 10.1, *3.76 s* (6.5× slower). _Lesson:_ more boxes are found but labelled no better: *the bottleneck is classification, not detection*. Plant-sized masks from boxes cover only ≈ 9% of weed pixels.

*Table 5.5, plant rules on dev set.* every_plant_mask 84.7 / 9.1; gate_0.50 + exclusion 5.3 / 6.8; *plant_rules v3: 4.6 crop / 71.5 recall / 90.5 saved, 21/93 beets touched, 219/282 weeds hit*.

*Table 5.6, held-out (the headline; slide 22).*
#table(
  columns: (32%, 14%, 14%, 12%, 14%, 14%),
  [*Setting*], [*Crop sprayed*], [*Weed recall*], [*Saved*], [*Beets touched*], [*Weeds hit*],
  [every_mask], [94.4], [93.2], [60.2], [334/363], [204/215],
  [Grounded SAM 0.35], [65.5], [1.8], [85.0], [242/363], [3/215],
  [Grounded SAM 0.50], [22.5], [0.0], [95.5], [49/363], [0/215],
  [Grounded SAM 0.70 (deployed)], [0.0], [0.0], [100], [0/363], [0/215],
  [gate_0.50 + exclusion], [5.5], [0.0], [98.8], [24/363], [0/215],
  [*plant_rules v3*], [*8.8*], [*77.9*], [*95.0*], [*104/363*], [*177/215*],
)
_How to read:_ held-out recall (77.9) > dev (71.5): no overfitting. Cost: 104 of 363 beets have ≥ 1 sprayed pixel, *mostly specks at a leaf edge*, some whole plants (F1). Cotton: 10.4% recall. Figure 5.2 (slide 22): all Grounded SAM settings sit on the bottom edge (almost no weeds); the rules jump to the top-left region (many weeds, little crop).

*Table 5.7, agent on 69 withheld plants (RQ2; slide 23).* Crop (44): agent weed 0, crop 13, unsure 31. Weed (25): weed 0, crop 1, unsure 24. About 40 minutes; 14 of 69 Groq calls lost to the free tier's per-minute limit (counted as "no answer"). Spray map identical with and without the agent.

*Table 5.8, 20 labelled patches.* Qwen on Groq 16/20 (crop 9/10, weed 7/10); Qwen on Cloudflare 12/20 (5/10, 7/10); Clef Flash 14/20 (8/10, 6/10); row rule 13/20 (7/10, 6/10). Lessons: the *same model name* gives different accuracy per provider (F25); in this data weeds are tiny (median 16 px across) and crops large (68 px), so size alone separates many cases.

*Table 5.9, F1 trade-off (dev only; slide 24).* Size limit for rule 4 (× median on-row plant): 0.25 → 0.25% crop, 12.9% recall, 0 beets mostly sprayed; 1.0 → 0.98 / 31.3 / 3; 1.5 → 1.20 / 39.1 / 4; none (v3) → 4.55 / 71.5 / 11. _Rule 4 gives most of the recall and most of the damage._ v3 stays frozen (no unused held-out data left); "safe mode" is future scope.

= D6. Speed (§5.11, p. 29)
0.56–0.64 s per photo on the RTX 5050 after the first photo (detection 0.21 s, segmentation 0.27–0.37 s). Model loading 4–14 s once per app process. App real run with cloud diagnosis ≈ 15 s, ≈ 40 s with the agent. RTX 3050 (4 GB): first real run 3.6 s. CPU only: 11–18 s per photo.

= D7. Testing and findings (§5.12, pp. 29–30; slide 25)
#table(
  columns: (26%, 50%, 24%),
  [*Level*], [*What*], [*Result*],
  [Unit (235)], [Gate rules, plant rules, metrics (5 × 5 grids), ICAR rows vs bulletin, GeoJSON geometry, providers, farmer summary, model cache, verdict view], [all pass (re-run 4 Dec)],
  [End to end (35)], [Workflow and app in mock mode], [all pass],
  [Static + CI], [ruff, ruff format, mypy on `src/`; GitHub Actions on Python 3.11 and 3.13 on every push], [clean / green],
  [System cycle 0 (16 Oct, Amit)], [16 app cases, fresh Windows install], [7 pass, 9 fail → 8 issues (#5–#12), all fixed],
  [Headless regression], [App driven by Streamlit AppTest, mock and real], [all pass],
  [Verification run (23 Oct)], [Fresh clone, data rebuild, held-out reproduction, determinism, 12 edge-case images, no-network run], [reproduces exactly; 13 findings],
  [Manual cycle (30 Oct)], [MT-01…MT-10 on six test photos, real mode], [core pass; 16 findings],
  [System cycle 2 (7–8 Nov, Amit)], [Final build, Windows 11, Python 3.13, RTX 3050 4 GB, real mode: install, automated, regression F24–F29, manual, exploratory], [24/24 pass; F30],
)
*Cycle 0 bugs (all fixed, each with a test and re-run with the tester's steps):* app crash on start; herbicide fields in GeoJSON with System 2 off; empty prompt silently replaced by a weed-inventing default; confidence slider not applied; mock diagnoses shown as "verified"; a cotton herbicide recommended for other crops.
*Key findings:* F1 rule 4 whole beets (limitation) · F2 unpinned dependencies → lock file · F3 Groq 429 → Cloudflare, agent off by default · F14–F16 GeoJSON upside down / cm vs px / 1.1 m per px → fixed · F18 wrong crop → warning · F20 every click reran models → cache · F22 full-size photo to cloud → 768 px · F23 Hindi "sweet potato" → glossary · F25 provider difference → reported · F26 meta-tensor load error → lock · F29 Hindi turned advice into instruction → fixed caveat · F30 a *page of text* detected as "sugar beet plant" 0.71 → nothing sprayed because crop labels never are (a tiny illustration of RQ1).
*ICAR check* (§5.10): 8 cotton rows correct; 2 had "missing" stored as 0; the dangerous rice row fixed; all 9 banned/withdrawn/refused matched.
*Release:* v1.0.0, 8 Nov 2026 (tag on main, source zip + SHA-256).

// ═══════════════════════════ PART E ═══════════════════════════
#part[PART E · LITERATURE, GAPS, BASE PAPER, OBJECTIVES]

= E1. The 25 surveyed papers, one line each (Ch. 2, pp. 5–8; slides 5–8)
#set text(9.6pt)
#table(
  columns: (27%, 73%),
  [*Paper (report ref)*], [*What it did → what it means for us*],
  [Chong et al. 2025, IROS [1]], [*Weeds are Weird (WaW)*: SAM + BioCLIP features, weeds = anomalies around a crop model; weed IoU 12.1% (PhenoBench 11.1%) vs 62.7% supervised ERFNet; *argues* text prompts are ill-defined. → Closest work; our RQ1 measures their argument.],
  [Ren et al. 2024, arXiv [11]], [*Grounded SAM*: Grounding DINO boxes → SAM masks; 48.7 mAP on SegInW. → *The pipeline we implement* (base paper).],
  [Liu et al. 2024, ECCV [9]], [Grounding DINO, open-set detector, 52.5 AP zero-shot on COCO. → Our detector.],
  [Kirillov et al. 2023, ICCV [13]; Ravi et al. 2025, ICLR [10]], [SAM and SAM 2: promptable masks, no classes. → Our segmenter (SAM 2).],
  [Stevens et al. 2024, CVPR [12]], [BioCLIP: tree-of-life features from 10 M images; +16–17% on fine-grained biology. → Future: species features instead of words.],
  [Singh et al. 2025, arXiv [14]], [Few-shot Grounding DINO beats zero-shot on agricultural classes. → Future few-shot.],
  [Milioto et al. 2018, ICRA [5]], [Real-time CNN + vegetation indices on sugar beet, ≈ 20 Hz; weed IoU 20.6% RGB, 59.2% with 14 channels. → Supervised reference.],
  [Lottes et al. 2018, RA-L [6]; 2020, JFR [15]], [FCN with image sequences along the row; joint stem detection. → Rows carry information; needs labels.],
  [Weyler et al. 2023, RA-L [8]], [Networks trained on one field lose accuracy on others. → Motivation for zero-shot (gap G1).],
  [Chebrolu et al. 2017, IJRR [16]], [Bonn sugar beet robot dataset. → Our beet photos resemble it.],
  [Weyler et al. 2024, TPAMI [17]], [PhenoBench, UAV pixel labels. → Future comparison with WaW.],
  [Bah et al. 2018, Remote Sens. [18]], [Rows in drone images; inter-row = weed auto-labels; within 1.5–6% of manual labels. → Our rules 2 and 4.],
  [Louargant et al. 2018, Remote Sens. [19]], [Row position + spectral SVM; 89% weeds detected. → Same idea.],
  [Slaughter et al. 2008, CEA [4]], [Review: weed identification is the main barrier to robotic weeding. → Problem statement.],
  [Gerhards et al. 2022, Weed Res. [2]], [Site-specific weed management review; savings depend on patchiness. → Background.],
  [Partel et al. 2019, CEA [3]], [Low-cost smart sprayer, 71% precision, 78% recall. → Nozzle solved, decision not.],
  [Woebbecke et al. 1995, Trans. ASAE [20]], [Colour indices; ExG among the best. → Step 1 of our rules.],
  [Wang et al. 2019, CEA [21]], [Review: crop vs weed similarity is the hardest step. → Problem.],
  [Dyrmann et al. 2016, Biosyst. Eng. [22]], [CNN, 22 species, 86.2%. → What training buys.],
  [Olsen et al. 2019, Sci. Rep. [23]], [DeepWeeds, 17,509 images, ResNet-50 95.7%. → Supervised reference.],
  [Jiang et al. 2020, CEA [24]], [Semi-supervised graph CNN, 96.5–99.4%. → Supervised reference.],
  [Rahman et al. 2023, Smart Agric. Technol. [25]], [13 detectors on CottonWeedDet3, best mAP\@0.5 79.98%. → *Source of our cotton photos*.],
  [Dang et al. 2023, CEA [26]], [YOLOWeeds: 25 YOLO detectors, 12 cotton weed classes. → Supervised cotton benchmark.],
  [Belissent et al. 2024, KBS [27]], [Transfer learning 77.8% on UAV TomatoWeeds; zero-shot not yet usable. → Agrees with RQ1.],
  [Nasir et al. 2026, Front. Plant Sci. [28]], [Six commercial VLMs on soybean drone images: weed accuracy 0.15–0.75. → VLMs may advise, not decide.],
  [Kuska 2024 [29]; Li 2025 [30]; Wang 2024 [31]], [LLMs in crop production / agricultural knowledge must be grounded; LLM agents survey. → ICAR-only doses; one bounded agent.],
)
Background works (§2.7, cited but not "surveyed"): Hamuda 2016 (plant extraction, Otsu) [33], Tian 2020 [34], Kamilaris 2018 [35], Hasan 2021 [7], Lu & Young 2020 (datasets) [36], dos Santos Ferreira 2017 [37], FCN [38], SegNet [39], DeepLab [40], ERFNet [41], Faster R-CNN [42], Zhang 2024 VLM survey [43], Yin 2025 foundation models in agriculture [44].
#set text(10.5pt)

= E2. Five gaps → objectives → research questions → answers
#table(
  columns: (34%, 16%, 50%),
  [*Gap (Ch. 3, p. 9; slide 9)*], [*Response*], [*Our answer*],
  [G1 Supervised accuracy needs labels from the same field], [O1, RQ1], [We trained nothing; Grounded SAM alone fails (RQ1); rules recover most (RQ3).],
  [G2 Text-prompted zero-shot pipelines are untested on spraying (argued, not measured)], [O1, O3, RQ1], [*Measured*: 65.5% crop / 1.8% recall held out.],
  [G3 Papers report IoU/mAP, not crop sprayed, weeds hit, herbicide saved], [O3], [We report the sprayer's three numbers.],
  [G4 No transparent safety layer between model and nozzle], [O2, O4, RQ2, RQ3], [Deterministic gate + frozen rules; agent advises only.],
  [G5 LLM advice not grounded in national regulation], [O5, O6], [Doses only from ICAR bulletin; fixed safety text in summaries.],
)
*Objectives (§1.4, p. 2; slide 4):* O1 run Grounding DINO + SAM 2 zero-shot on a laptop GPU (8 GB) · O2 deterministic safety gate = only authority · O3 measure crop sprayed, weed recall, saving on official labels, held-out once · O4 test one bounded escalation agent · O5 herbicide advice only from ICAR · O6 working app, GeoJSON, farmer summary EN/HI/MR.
*Research questions (Table 1.1):* RQ1 How well does Grounded SAM separate weed from crop? → *Not at all usefully.* RQ2 Does escalating unsure plants to VLMs make the map more complete without making it less safe? → *Safe, not more complete.* RQ3 Which cheap addition cuts crop damage most, at what recall cost? → *Plain rules + gate: 8.8% crop at 77.9% recall.*
*Success criteria (p. 3):* real models on the laptop GPU; labels from official files; reproducible from a script; headline measured once on held-out photos after freezing.

= E3. The base paper, precisely
#line1[*Implemented:* Grounded SAM (Ren et al. 2024), with SAM 2 instead of SAM. *Peer-reviewed reference point:* Chong et al., IROS 2025 (WaW). We do *not* claim to beat WaW.]
- Grounded SAM is an *arXiv technical report*, so the peer-reviewed anchor is WaW: same task, zero-shot, and it names our pipeline's weakness.
- *What we add:* the sprayer's view (crop on the map, weeds hit, herbicide saved) and a transparent safety layer, without training.
- *Why not compare numbers with WaW?* Different metric (sprayed vegetation inside boxes vs pixel IoU against pixel masks) and different data. A like-for-like run on PhenoBench is future scope item 1.
#book[§3.1 p. 10; §6.2 p. 31; slide 10]

*Deck vs report reference numbers.* The deck numbers its 51 references in slide order; the report uses its own order. Same 51 entries, both IEEE. If an examiner compares:
#set text(9pt)
#table(
  columns: (auto, auto, auto, auto, auto, auto),
  [*Work*], [*Deck*], [*Report*], [*Work*], [*Deck*], [*Report*],
  [Chong (WaW)], [12], [1], [Gerhards], [1], [2],
  [Ren (Grounded SAM)], [10], [11], [Partel], [2], [3],
  [Liu (Grounding DINO)], [8], [9], [Slaughter], [3], [4],
  [Ravi (SAM 2)], [9], [10], [Milioto], [4], [5],
  [Kirillov (SAM)], [13], [13], [Lottes 2018], [5], [6],
  [Stevens (BioCLIP)], [14], [12], [Weyler 2023], [7], [8],
  [Singh (few-shot)], [15], [14], [PhenoBench], [20], [17],
  [Nasir (VLMs)], [18], [28], [Woebbecke (ExG)], [27], [20],
  [Bah], [36], [18], [Rahman (CottonWeedDet3)], [34], [25],
  [Louargant], [37], [19], [ICAR bulletin], [11], [32],
)
#set text(10.5pt)

= E4. Future scope (§6.5, p. 32; slide 27)
+ *Like-for-like with WaW:* run on PhenoBench validation (pixel labels), report weed IoU.
+ *Species-aware features:* BioCLIP features of each plant instead of the detector's words; keep the gate.
+ *Safe mode for rule 4:* size limit (Table 5.9), tested on *new* held-out data.
+ *Few-shot adaptation:* a handful of labelled field photos (Singh 2025); how many labels close the gap to supervised detectors.
+ *Rows over time:* image sequences along the row (Lottes) and auto-labelled inter-row weeds (Bah) to calibrate rules per field.
+ *Farmer-facing agent and interface:* conversational assistant over the same verified facts, Indian languages, mobile-first web.
+ *Real deployment:* GPS from drone/sprayer metadata, nozzle latency, field trial with an agronomist; the original proposal's other applications (disease, yield, canopy cover, nutrient stress).

// ═══════════════════════════ PART F ═══════════════════════════
#part[PART F · ONE CHAPTER PER PRESENTER]
#note(title: "How we present (locked 17 Nov)")[
We present together, in slide order. *Speaking order:* Chaitanya 1–3 → Sumant 4–10 → Chaitanya 11–13 → Sumant 14 → Amit 15–16 → Chaitanya 17 (Amit runs the demo) → Amit 18–19 → Sahil 20–21 → Chaitanya 22 → Amit 23–25 → Chaitanya 26 → Sahil 27–30.
*Hand-off line:* "… and now ‹name› will explain ‹topic›." *Clock:* slide 10 by 5:00, slide 17 by 9:30, slide 22 by 12:30, end ≈ 14:20.
If the department makes *each student present alone for 15 minutes*, each of us presents the *whole* deck using all the cards below (EXPLAIN slides properly, QUICK slides in one or two sentences, SKIP 28–30). If someone is absent, Chaitanya takes their slides.
*Claim only your own role* (Table B.1, p. 40).
]

= F1. Sumant Vetal: slides 4–10 and 14 (≈ 3.5 min)
*Your role in the book:* "The first version of the System 2 agronomy module (diagnosis and herbicide advice), later rewritten and integrated." Expect questions on literature, gaps, base paper, ICAR advice.
#slidecard(4, "EXPLAIN", "30 s", "Six objectives, three measurable questions",
  [Our six objectives come from the gaps in the literature. The three research questions are what we measured. RQ1: how well does Grounded SAM separate weed from crop? RQ2: does asking AI models about unsure plants help without making the map less safe? RQ3: which cheap addition cuts crop damage most, and what does it cost in missed weeds? The rest of the talk answers these three.],
  means: [Left: O1–O6 (Part E2). Right: RQ1–RQ3 boxes. "Measurable" = each has a number as its answer.],
  ask: [Why these objectives? Each answers one gap G1–G5 (slide 9). Answers: RQ1 fails, RQ2 safe but no gain, RQ3 rules + gate.],
  bk: [§1.4 pp. 2–3, Table 1.1])
#slidecard(5, "EXPLAIN", "40 s", "Zero-shot models segment well; text labels are the weak point",
  [Four survey slides; this is the key one. The closest work is Chong et al., IROS 2025, "Weeds are Weird": zero-shot with SAM and BioCLIP, 12.1% weed IoU against 62.7% for a trained network, and they argue text prompts are ill-defined for crop versus weed. Ren et al. 2024, Grounded SAM, is the pipeline we implement. Studies of vision-language models give 0.15 to 0.75 accuracy on weeds, so such models may advise but not decide.],
  means: [Rows: WaW [12], Grounded SAM [10], Grounding DINO [8], SAM/SAM 2 [13, 9], BioCLIP [14], few-shot DINO [15], Belissent [16], VLM survey [17], Nasir [18]. Third column = the paper's own result.],
  ask: [What is IoU? Overlap ÷ union of predicted and true pixels. What is BioCLIP? A model trained on 10 M biology images that gives species-aware features.],
  bk: [Ch. 2 pp. 5–8, Table 2.1 p. 8])
#slidecard(6, "QUICK", "15 s", "Supervised networks work but need labels from each field",
  [Supervised crop–weed networks such as Milioto, Lottes and Weyler work well, but need labelled data from the same field, and Weyler 2023 shows they lose accuracy on a new field.],
  means: [Milioto 2018 (weed IoU 20.6% RGB, 59.2% with 14 channels); Lottes FCN with row sequences; Weyler domain generalisation; PhenoBench; Chebrolu Bonn dataset; standard networks FCN, SegNet, DeepLab, ERFNet, Faster R-CNN.],
  ask: [Why not train one then? A small farm has no labelled photos; that is gap G1.],
  bk: [§2.2 p. 6])
#slidecard(7, "QUICK", "15 s", "Vegetation indices separate plant from soil; deep models need per-crop labels",
  [Woebbecke's excess-green index is the first step of our plant rules. Rahman 2023 is the source of our cotton photos, about 80% mAP when trained.],
  means: [ExG = 2G − R − B; Hamuda (Otsu); classification results 86–99% *with* training data.],
  bk: [§2.4–2.5 pp. 6–7])
#slidecard(8, "QUICK", "15 s", "Planting rows replace labels; language models must stay grounded",
  [Bah and Louargant use the planting row instead of labels; our rules 2 and 4 use the same idea. Reviews of language models in agriculture say advice must be grounded, so our doses come only from the ICAR bulletin.],
  means: [Slaughter (identification = barrier), Gerhards, Partel (smart sprayer 71%/78%), Bah (within 1.5–6% of manual labels), Louargant (89%), surveys, Kuska/Li (LLMs), Wang (agents).],
  bk: [§2.3–2.6 pp. 6–7])
#slidecard(9, "EXPLAIN", "40 s", "Five gaps the survey leaves open",
  [G1: accuracy needs labels from the same field. G2: the text-prompt pipeline was argued, not measured, to fail. G3: papers report IoU, not what a sprayer needs. G4: there is no testable safety gate between model and nozzle. G5: AI advice is not tied to Indian herbicide rules. G2 and G3 are our research gap; G4 is our design contribution.],
  means: [The orange G2 is the central gap. Mapping to objectives in Part E2.],
  ask: [Which gap is most important? G2: nobody measured Grounded SAM on crop vs weed with official labels.],
  bk: [Ch. 3 p. 9])
#slidecard(10, "EXPLAIN", "30 s", "We implement Grounded SAM and measure the weakness the closest work describes",
  [Our base pipeline is Grounded SAM: Grounding DINO tiny and SAM 2 tiny, zero-shot, prompt "weed . crop plant .". It is an arXiv report, so our peer-reviewed reference point is WaW at IROS 2025. We add the sprayer's view and a transparent safety layer, without training. We do not claim to beat WaW's IoU: different metric and data. … Now Chaitanya will show the system.],
  ask: [Did you beat the base paper? We measured its weakness and recovered most of it with rules; like-for-like with WaW on PhenoBench is future-scope item 1.],
  bk: [§3.1 p. 10])
#slidecard(14, "QUICK", "30 s", "One bounded agent, and herbicide doses only from the bulletin",
  [For each plant the gate withheld, the escalation agent asks the row rule, then Clef Flash, then the Qwen vision model, cheapest first, under a call budget. "Weed" needs 85%, so one source alone never decides, and it only advises. System 2 names the crop, weed and stage, but the herbicide and dose come only from the ICAR bulletin row for the declared crop and weed; banned herbicides are rejected; no row means "no evidence". The farmer summary is in English, Hindi and Marathi with fixed safety sentences. … Now Amit.],
  ask: [Why ICAR and not the AI? A dose must be legal and safe; AI can invent doses. We even found a dangerous rice row in our own table (20 g/75 days vs 15 g/95 days) and fixed it. Is it an agent? Yes, small and bounded: picks the next tool, budget, trace, no authority.],
  bk: [§4.5–4.7 pp. 14–15])
*Sumant's likely questions:* Part H sections H1, H7, H8 and the agent/ICAR ones in H4. If asked about code: "Chaitanya rewrote and integrated the module; the knowledge store is `src/agronomy/knowledge_store.py`, every row checked against the bulletin (§5.10)."

= F2. Amit Ingle: slides 15–16, 18–19, 23–25 and the live demo (≈ 3 min + demo)
*Your role in the book:* "The first Streamlit dashboard; system test cycle 0 (16 cases on a fresh Windows installation, 8 issues filed); system test cycle 2 on the final build (24 of 24 on Windows 11 with an RTX 3050), including install, regression and exploratory cases; the packaging bug report; the v1.0.0 release; the live demonstration." You can speak with authority about *testing, installation and the release*.
#slidecard(15, "QUICK", "20 s", "Two public datasets with official labels, and the ICAR bulletin",
  [We use public data with links: sugarbeetsAndweeds, 120 photos, 30 for design and 90 held out; CottonWeedDet3, 8 photos; the ICAR bulletin for herbicide advice; PhenoBench for future work. All labels are copied unchanged from the official files by a script.],
  ask: [Why sugar beet? Both crop and weed are labelled, so crop damage can be measured; cotton labels only weeds.],
  bk: [§4.8 p. 15, Table 4.2])
#slidecard(16, "QUICK", "15 s", "Python, two tiny vision models, a Streamlit app, 270 tests",
  [Python; the two tiny models through Hugging Face on an 8 GB laptop GPU, peak about 2.4 GB; Qwen and Clef on Cloudflare's free tier; a Streamlit app; 270 automated tests; release v1.0.0. Every screen says REAL or MOCK.],
  ask: [Why tiny models? They fit and run in 0.6 s; I verified the final build on my 4 GB RTX 3050. Why Streamlit? A Python dashboard in hours, testable headlessly with AppTest.],
  bk: [§4.9–4.11 pp. 16–17])
#slidecard(18, "QUICK", "30 s", "Every green patch gets a verdict from a piecewise rule",
  [The full model is in section 5.1. Excess green is 2G minus R minus B; Otsu picks the plant/soil threshold per photo; rows come from the vegetation profile. The classifier is a piecewise function; line 5 applies only when no crop was found, which is our known failure F1.],
  means: [Left: ExG, Otsu argmax, closing, row test. Right: f(P), six lines (Part C3).],
  ask: [What is Otsu? It tries every threshold and keeps the one that best separates the two pixel groups (maximum between-class variance). Why closing? To join leaves of one plant (radius 1% of the photo).],
  bk: [§5.1.2–5.1.5 pp. 19–20])
#slidecard(19, "QUICK", "30 s", "The gate is a predicate; the agent combines odds; metrics are pooled ratios",
  [The gate is an AND of conditions. The agent multiplies odds: if Clef at 0.70 and Qwen at 0.80 both say weed, the odds are 9.33, probability 0.90, above 0.85, so weed; one source alone tops out at 0.80. The metrics are pixel ratios, unit-tested on a 5 by 5 grid: crop 2 of 6 is 33.3%, recall 3 of 4 is 75%, saving 80%.],
  ask: [Where do 0.80/0.70/0.65 come from? Measured accuracy on 20 labelled patches: 16/20, 14/20, 13/20. Why pooled? Sum pixels over all photos, then divide once; no average of averages.],
  bk: [§5.1.6–5.1.8 pp. 20–22])
#slidecard(23, "QUICK", "25 s", "The agent is safe and precise, but adds no recall",
  [On 69 withheld plants the agent never approved a crop plant and was right 13 of 14 times when it said crop, but called 0 of 25 weeds weeds. Safe, not effective. The same Qwen model scored 16 of 20 on Groq and 12 of 20 on Cloudflare.],
  ask: [Why so low? It needs two sources agreeing on weed, and 14 of 69 Groq calls hit the free-tier rate limit. Why keep it? Off by default; it explains withheld plants.],
  bk: [§5.7–5.8 p. 27])
#slidecard(24, "QUICK", "30 s", "Rule 4 sprays a whole beet when the detector misses it",
  [We say this before anyone finds it. Rotate a photo by 90 degrees and the detector finds no crop, so rule 4 calls the largest beet an off-row weed and sprays it. A size limit fixes that but loses most of the recall, as the table shows. The rules stay frozen; a safe mode is future work.],
  ask: [Why not fix it? No unused held-out data is left to test a changed rule fairly; changing it and re-measuring on the same photos would be cheating.],
  bk: [§5.9 p. 28, Fig. 5.3, Table 5.9])
#slidecard(25, "QUICK", "15 s", "270 automated tests, three manual cycles, 30 findings traced",
  [270 automated tests and CI on every push; I ran system cycle 0 on a fresh Windows install, 7 pass and 9 fail, giving 8 issues that were all fixed; the verification run reproduced every number; in the final cycle the build passed 24 of 24 cases on my RTX 3050 laptop. Every ICAR row was checked against the PDF, and a dangerous rice dose was found and fixed. … Back to Chaitanya.],
  ask: [What did you find in testing? Cycle 0: crash on start, slider not applied, mock shown as verified, empty prompt inventing weeds, cotton herbicide for other crops. Cycle 2: F30, a page of text detected as "sugar beet plant" 0.71, safely not sprayed.],
  bk: [§5.10–5.12 pp. 28–30])
*Amit also runs the demo during slide 17: Part G.* Likely questions: Part H sections H5, H9, H10.

= F3. Sahil Chavan: slides 20–21 and 27–30 (≈ 1.5 min)
*Your role in the book:* "The dataset downloader used to fetch the public datasets." Expect questions on the data, the evaluation and the baseline.
#slidecard(20, "EXPLAIN", "30 s", "We found a fabricated evaluation set, replaced it, and held 90 photos out",
  [This is our honesty slide. The first test set had fabricated labels: the same 2 crop and 6 weed boxes on every photo, and cotton boxes that the official data never labels. We caught it, withdrew it, and rebuilt every label from the official files by a script. 30 photos were used for design; 90 were held out and run once, on 18 October; a repeat run on 23 October gave identical numbers.],
  means: [Left picture: old labels (red/green boxes in wrong places) vs official labels on the same photo. Right: the two sets (Part D3).],
  ask: [How did you notice? The boxes were identical on every image and did not match the official XML files. Why hold photos out? So the headline is not tuned to the photos it is measured on.],
  bk: [§5.2 pp. 22–23, Fig. 5.1])
#slidecard(21, "EXPLAIN", "40 s", "Text labels fail: sprays the crop or sprays nothing",
  [Spraying every SAM 2 mask hits 97.6% of the weeds, so the masks are fine. Using the detector's text labels at threshold 0.35 sprays 70.8% of the crop for 9% of the weeds. The deployed threshold 0.70 sprays nothing, because real scores never pass 0.68. Text labels cannot separate crop from weed, as WaW argued. … Back to Chaitanya for the headline.],
  means: [Table 5.3 (Part D5). Columns: crop sprayed (lower better), weed recall (higher better), saved, beets touched out of 93.],
  ask: [Then why not use 0.35? It sprays 70.8% of the crop: worse than useless. Why 97.6% for every_mask? Largely masks covering the whole photo: spraying them = blanket spraying (39% saved only).],
  bk: [§5.3–5.4 pp. 23–24])
#slidecard(27, "QUICK", "15 s", "From measurement to a field-ready system",
  [Next steps: a like-for-like comparison with WaW on PhenoBench; species-aware BioCLIP features instead of text labels; a safe mode for rule 4; few-shot adaptation; rows over time; and real deployment with GPS, nozzle latency, a field trial with an agronomist, and a farmer-facing assistant in Indian languages.],
  bk: [§6.5 p. 32])
#slidecard(28, "SKIP", "5 s", "References (1/3)",
  [We list 51 references in IEEE format with volume, pages and DOI; the report lists them in full. (Click through 29 and 30.) Thank you; we are happy to take questions.],
  ask: [How many journal papers? 35 journal + proceedings references were generated from their Crossref (DOI) records; 25 papers are surveyed in Chapter 2. Deck numbering differs from the report (Part E3).],
  bk: [References pp. 34–38])
Likely questions for Sahil: Part H sections H6 and H2; dataset facts in Part D1.

= F4. Chaitanya Shinde: slides 1–3, 11–13, 17, 22, 26 (≈ 6.5 min)
*Your role:* research questions and method; vision pipeline; gate and spray map; plant rules; escalation agent; final System 2 and ICAR store; farmer summary; app and GeoJSON; evaluation sets, audit and metrics; all experiments; tests, CI, verification and manual cycles; fixes F1–F30; report and slides. You will be asked anything.
#slidecard(1, "QUICK", "15 s", "Title", [Good morning. We are Chaitanya Shinde, Amit Ingle, Sumant Vetal and Sahil Chavan, guided by Prof. V. D. Dhore. Our project is AgriAgent, a safety-gated zero-shot vision pipeline for crop–weed spot spraying.])
#slidecard(2, "EXPLAIN", "45 s", "Introduction",
  [Farmers spray herbicide on the whole field although weeds grow in patches. A spot sprayer opens a nozzle only above a weed. The nozzle is cheap; the decision weed-or-crop is the bottleneck. The two errors are not equal: a missed weed survives one pass, but a crop plant called "weed" gets sprayed. So our main number is how much crop lands on the spray map.],
  ask: [Why is crop damage worse? A missed weed is caught next pass; a sprayed crop plant is lost yield.], bk: [§1.1 p. 1])
#slidecard(3, "EXPLAIN", "45 s", "Motivation and problem statement",
  [Trained networks do this well but need labelled photos from the same field and drop on new fields. Zero-shot models promise no labels: Grounding DINO finds objects named in text, SAM 2 outlines them; together, Grounded SAM. Our problem: given a field photo and the crop name, produce a spray map that covers weeds and leaves the crop, with pretrained models only, on a laptop GPU, every decision explainable and testable. … Sumant will present our objectives and the literature.],
  ask: [Zero-shot? Pretrained by others on huge general data; no training on our photos.], bk: [§1.2–1.3 pp. 1–2])
#slidecard(11, "EXPLAIN", "50 s", "Architecture",
  [Top to bottom: photo and crop name, Grounding DINO boxes, SAM 2 masks, plant rules, the yellow safety gate, then the app and GeoJSON. System 1 runs on the laptop in 0.6 seconds and gives the same output for the same input. System 2, in blue, is cloud AI that only advises. The yellow gate is the only part allowed to approve spraying.],
  ask: [Why two systems? Local plain code decides; cloud AI can be wrong, so it may only advise. Is the LangGraph graph used? The runtime is the `VisionWorkflowRunner` node sequence in `workflow.py`; nodes have the same names.], bk: [§4.2 p. 12, Fig. 4.1])
#slidecard(12, "EXPLAIN", "40 s", "The safety gate",
  [The gate is plain code, not AI. It sprays a mask only if the label says weed and not the crop, confidence is at least 0.70, mask quality at least 0.85, and it covers at most half the photo. If more than 85% would be sprayed, nothing is. Any error means do not spray. An early version passed confidence as 1.0 and sprayed every "weed"; we found and fixed it, and every rule now has a test with real values.],
  ask: [Why not AI here? Spraying the crop is the costly mistake; rules are testable, explainable and repeatable.], bk: [§4.3 p. 13; Eq. 5.6 p. 20])
#slidecard(13, "EXPLAIN", "45 s", "The plant rules",
  [The detector rarely boxes small weeds, so we check every green patch, found by excess green and an Otsu threshold. Rule 1: crop if at least 30% lies inside a crop mask. Rule 2: crop if on the planting row. Rule 3: weed if smaller than a quarter of the median crop plant. Rule 4: weed if no crop was found and it is off the row. Anything else is unsure and never sprayed. The rules were written on 30 photos, frozen, then run once on 90 new photos. … Sumant will explain the agent and the herbicide advice.],
  ask: [Why ¼? Self-calibrating per photo, set by design, never tuned on held-out labels; weeds here median 16 px vs crops 68 px.], bk: [§4.4 p. 14])
#slidecard(17, "EXPLAIN", "75 s", "The system on one real photo (live demo; this slide is the backup)",
  [One real development photo, crop sugar beet. The detector draws one box over the whole photo, "sugar beet plant" 0.58: its labels are useless here. SAM 2 turns it into one mask, the whole photo. Our plant rules check every green patch: plants on the row are protected, small off-row patches are weeds. The gate sprays only those patches minus every crop pixel: 1.8% of the photo. Against the official labels, 31 of 36 weeds hit and 0 of 3 beets touched. Held-out average: 77.9% recall, 8.8% crop.],
  ask: [Is it real? Real run, re-run on 4 Dec with the same result; the app always says REAL or MOCK. Why does the app show ≈ 80% saved? It counts the 10-px nozzle buffer; 98% counts the map itself. Why the "crop not recognised" warning? The only beet box was the whole photo, discarded; the rows protected the beets.], bk: [§4.12 pp. 17–18])
#slidecard(22, "EXPLAIN", "45 s", "Headline: 77.9% weed recall at 8.8% crop sprayed",
  [On 90 photos never used in design: 77.9% weed recall at 8.8% crop sprayed, against 1.8% and 65.5% for Grounded SAM, and 95% herbicide saved. The 95% intervals for weeds hit are 76.7 to 86.8% against 0.5 to 4.0%: no overlap. Cotton is weaker, 10.4%. … Amit will show the agent results, the limitation and testing.],
  ask: [Only 120 images? We trained nothing; the whole public dataset is test data; intervals do not overlap. 77.9 outside its interval? Pixels vs plants (Part C6).], bk: [§5.6 pp. 25–26])
#slidecard(26, "EXPLAIN", "30 s", "Conclusion",
  [RQ1: text labels fail. RQ2: the agent is safe but finds no weeds. RQ3: simple rules plus the gate give 77.9% recall at 8.8% crop, 95% saved, no training. It is a research prototype, not for real spraying, and every number is reproducible from the repository. … Sahil will close with future scope.], bk: [Ch. 6 pp. 31–33])

// ═══════════════════════════ PART G ═══════════════════════════
#part[PART G · LIVE DEMO RUNBOOK]
#line1[Show *one real photo* through the app in real mode in about two minutes; if anything fails, go straight to slide 17, which is the same photo.]

= G1. The day before (Sun 6 Dec), on the demo laptop
+ Update the code: `git pull` on the project folder (branch `main` or `chaitanya/blackbook-latex`).
+ Activate the environment. Linux: `source ~/.venvs/agriagent/bin/activate` (Chaitanya) · Windows: `.venv\Scripts\activate` (Amit).
+ `.env` must hold `CLOUDFLARE_ACCOUNT_ID` and `CLOUDFLARE_API_TOKEN` (never show this file on the projector).
+ Models cached: `python scripts/download_models.py` (does nothing if already present).
+ Quick health: `PYTHONPATH=. python -m unittest discover -s tests` → "OK" (270).
+ Copy the two demo photos to the Desktop: `data/datasets/sugarbeets_weeds_official/data/train/image/X2-170-0.png` and `data/outputs/test_photos/cotton_CM_17.jpg`.
+ Do the full demo once (G3) and time it. Charge the laptop; check HDMI to the projector; set display to "duplicate".

= G2. One hour before
`streamlit run app/app.py` → browser opens at `localhost:8501`. *Untick "Mock Mode (Fast Laptop Demo)"*, set *"Crop Context" = Sugar Beet*, upload X2-170-0 once so the models load (4–14 s) *before* the examiners arrive. Leave the tab open. Have the deck open in presenter view on the same laptop or the second one.

= G3. Click by click, and what to say
#table(
  columns: (36%, 64%),
  [*Do*], [*Say / point at*],
  [Show the sidebar], ["Real mode, crop sugar beet; the prompt names weed and crop. The slider below 0.70 only changes the drawing: the gate never sprays below 0.70."],
  [Upload X2-170-0.png], ["A real development photo with official labels."],
  [Wait ≈ 15 s; point at the *REAL* banner], ["Every screen says REAL or MOCK; if a model fails to load it fails loudly."],
  [Yellow warning "no plant was recognised as …"], ["The detector's only beet box is the whole photo, so we discard it; the planting-row rule protects the beets instead. This is the case our finding F1 is about."],
  [KPI cards], ["About 1.8% of the photo is weed. *Chemical Volume Saved ≈ 80% here includes the 10-pixel nozzle buffer* around each patch; the report's 98% counts the spray map itself."],
  [Photo vs spray map], ["Only small off-row patches are filled; the beets on the row stay clean."],
  [Tick "Show every plant and what the system decided"], ["Red sprayed, green protected as crop, yellow left alone. 0 of 3 beets touched, 31 of 36 weeds hit against the official labels."],
  [System 2 report], ["Qwen names the weeds; for sugar beet there is no ICAR row, so it honestly says no herbicide. It cannot invent a dose."],
  [Language → Hindi], ["Farmer summary in Hindi; safety sentences are fixed text, never the model's."],
  [Download GeoJSON], ["One shape per weed zone, 5 mm per pixel, marked not GPS."],
  [*Optional (if time):* crop Cotton, tick "Force System 2 Statutory Consultation", upload CM_17], ["Qwen names *Amaranthus*; the dose comes from the ICAR bulletin: pyrithiobac-sodium 75 g a.i. per hectare, page 35 (re-run 4 Dec). The large weeds were also boxed as 'cotton', so they are protected: the system prefers missing a weed to spraying a crop."],
)

= G4. Traps
#table(
  columns: (36%, 64%),
  [*Trap*], [*What to do*],
  [App starts in Mock mode, crop Cotton], [Untick Mock, choose Sugar Beet *before* uploading. A wrong crop setting is finding F18.],
  [Photo X2-30-0 (in `test_photos`)], [Do *not* use it for the main demo: two of its three beets are sprayed (the report's Fig. 4.3 says so). Only if asked "show a failure".],
  [No internet / Cloudflare error], [The spray map still appears (System 1 is local); say: "only the advice needs the cloud". Continue.],
  [First run slow / spinner], [Talk through slide 17 while it loads.],
  [App crashes or freezes], [Do not debug in front of the examiners. Say: "this slide shows the same real run", and go to slide 17.],
  [Someone asks to upload their own photo], [Fine, but warn: "tested on young sugar beet; other crops and lighting are outside our claims". Set the right crop.],
)
*Fallback ladder:* live app → slide 17 (same photo, same numbers) → report Fig. 4.3 / Fig. 4.2 (pp. 17–18).

// ═══════════════════════════ PART H ═══════════════════════════
#part[PART H · QUESTION BANK]
#text(9pt, fill: muted)[Answer in your own words; these are the safe versions. If you do not know: "I'd have to check; it is in the report, section …". Never invent a number.]
#set text(9.6pt)

= H1. The problem and the idea
#qa[Explain your project in one minute.][The 60-second pitch (page 2).]
#qa[What is spot spraying?][Spraying herbicide only where weeds are, using a camera and nozzles that switch per spot.]
#qa[Why is crop damage worse than a missed weed?][A missed weed survives until the next pass; a sprayed crop plant is lost yield. So crop sprayed is our first number.]
#qa[What is new in your work?][(1) The first measurement of Grounded SAM on crop vs weed with official labels and the sprayer's metrics; (2) a deterministic safety gate that alone decides; (3) four simple rules that recover most of the performance without training; (4) honest negative results (RQ2, F1).]
#qa[Why "AgriAgent" if most of it is not an agent?][The name comes from the original proposal; the project now has exactly one bounded agent (the escalation agent). We chose not to build a multi-agent system; the title says "safety-gated zero-shot vision pipeline", which is what it is.]
#qa[Who is the user?][A future spot-sprayer or a researcher evaluating zero-shot vision. Today: a research prototype that produces a map and a GeoJSON file, not a product.]
#qa[What was the original proposal and why did it change?][Several applications (weeds, disease, yield, canopy, nutrients) with promised numbers (">70% chemical saving", "\<40 ms"). Our first real results showed that could not be proven in one semester, so with our guide we narrowed to one measurable task: weed vs crop for spot spraying.]

= H2. Models
#qa[What is zero-shot?][Using a pretrained model on a new task with no training on our data.]
#qa[How does Grounding DINO work?][Image backbone + text encoder; features fused by cross-attention; the regions that best match the text become queries; a decoder outputs boxes and a score per prompt word (Part B2).]
#qa[Why does it give mixed labels like "weed sugar beet plant"?][The label is every prompt word above the text threshold (0.25); if both phrases pass, both appear. The gate rejects mixed labels.]
#qa[How does SAM 2 work?][Image encoder (Hiera) + prompt encoder (our box) + mask decoder → mask and predicted IoU. It outlines anything; it does not say what it is.]
#qa[Why tiny models?][Fit easily in 8 GB (peak ≈ 2.4 GB), 0.6 s per photo, also run on a 4 GB RTX 3050.]
#qa[Why not a bigger Grounding DINO?][It might score higher, but the problem is that the *word* "weed" does not separate young weeds from young beets; tiling and lower thresholds found more plants but labelled them no better (Table 5.4).]
#qa[Why Qwen 3.8 and Clef Flash?][Both available free on Cloudflare Workers AI; Qwen accepts images. Measured accuracy 16/20 (Groq), 12/20 (Cloudflare), Clef 14/20.]
#qa[Did you fine-tune anything?][No. Nothing was trained or fine-tuned. That is the point of the study.]

= H3. Plant rules and gate
#qa[Why excess green?][Leaves are greener than soil; ExG = 2G − R − B is among the best simple indices (Woebbecke 1995), cheap and needs no training.]
#qa[Why Otsu?][Lighting changes between photos; Otsu chooses the threshold per photo automatically.]
#qa[Why ¼ of the median crop?][Self-calibrating per photo; set by design, frozen before the held-out run, never tuned on labels.]
#qa[What if the field has no rows?][Rules 2 and 4 switch off; rules 1 and 3 still work when crop plants are detected; everything else is unsure and never sprayed. It fails safe.]
#qa[What if weeds are bigger than the crop (cotton)?][Rule 3 fails; that is why cotton recall is 10.4%. Stated limitation.]
#qa[Why is the gate threshold 0.70 if scores never pass 0.68?][0.70 is a safety bar set before measuring; we did not lower it to make a number look better. The rules provide the recall instead.]
#qa[What is the 85% infestation rule?][If more than 85% of the photo would be sprayed, spot spraying is the wrong tool (it is blanket spraying), so the map is suppressed.]
#qa[Why remove masks larger than half the photo?][They are the whole field, not a plant (like the 0.58 box on slide 17).]
#qa[What is the nozzle buffer?][The map is widened by 10 px so the nozzle covers weed edges; it lowers "Chemical Volume Saved" on screen.]

= H4. Agent, System 2, ICAR
#qa[What does the escalation agent do?][For withheld plants, asks row rule → Clef → Qwen, cheapest first, under a budget of 12 per photo; combines answers by measured accuracy; needs P ≥ 0.85 for weed; returns advice and a trace.]
#qa[Why did it find no weeds?][It needs two sources to agree; the VLMs are unreliable on tiny weeds (0.15–0.75 in the literature); 14 of 69 Groq calls were rate-limited. Safe but not effective.]
#qa[Why keep it then?][Off by default; useful to explain withheld plants; and a negative result is a result.]
#qa[Why naive Bayes?][Simple, explainable, capped by measured accuracy (Part C4).]
#qa[Where do herbicide doses come from?][Only from ICAR–DWR Bulletin No. 22, the row for the declared crop and matching weed, clamped to the maximum; banned ones rejected; otherwise "no evidence".]
#qa[Example of a real prescription?][Cotton CM_17: Amaranthus → pyrithiobac-sodium 10% EC, 75 g a.i./ha, waiting period 160 days, p. 35.]
#qa[Did you check the ICAR table?][Row by row against the PDF; a dangerous rice row (20 g/75 d instead of 15 g/95 d) and 6 other values fixed; tests fail on the old values.]
#qa[What is CIBRC?][Central Insecticides Board and Registration Committee, India's pesticide registration body; the app's help text mentions it; our doses come from the ICAR bulletin.]

= H5. Mathematics
#qa[What is your mathematical model?][§5.1: ExG + Otsu → closing + components → row profile → piecewise classifier f(P) → gate as an AND predicate → spray map with 85% ceiling → agent odds → pooled pixel metrics.]
#qa[Work the agent example.][Clef 0.70 and Qwen 0.80 say weed: O = (0.7/0.3)(0.8/0.2) = 9.33, P = 9.33/10.33 = 0.90 ≥ 0.85 → weed.]
#qa[Why can one source never decide?][Its probability of being right is at most its accuracy, ≤ 0.80 < 0.85.]
#qa[What is pooled?][Add pixels over all photos, divide once; large weed areas count more; no average of per-photo percentages.]
#qa[Complexity?][Linear in pixels O(HW) for System 1's logic; networks dominate run time.]
#qa[What is a Wilson interval and why?][A 95% confidence interval for a proportion that stays sensible near 0% and 100% (Part C6).]

= H6. Data and evaluation
#qa[Only 120 images?][We trained on zero; 120 is the whole public dataset, all test data; 90 held out, 363 crop plants and 215 weeds; the intervals do not overlap.]
#qa[How did you get ground truth?][Copied unchanged from the official Pascal VOC XML files by `build_eval_manifest_v2.py`; ground truth = vegetation inside the boxes.]
#qa[Box labels are not pixel labels: is that a problem?][Metrics are approximate (vegetation inside boxes); stated as a limitation; PhenoBench (pixel labels) is future work.]
#qa[Tell us about the fabricated set.][Part D2: same boxes on every image; found by audit; withdrawn; rebuilt from official files.]
#qa[Is the pipeline deterministic?][Yes: the 23 Oct repeat matched exactly; ten photos run twice gave zero differences.]
#qa[Why is held-out better than dev?][Variation between photos; the important thing is that it is not worse, so there is no sign of overfitting.]
#qa[Did you use the held-out set more than once?][Once, on 18 Oct. The 23 Oct run was a *reproduction* of the same frozen method, not a new design decision. The F1 experiment used the dev set only.]

= H7. Literature and base paper
#qa[What is your base paper?][Grounded SAM (Ren et al. 2024), implemented with SAM 2; peer-reviewed reference WaW (Chong et al., IROS 2025).]
#qa[Did you implement the base paper fully?][Yes, its pipeline (Grounding DINO boxes → SAM masks), with SAM 2 and the tiny models; then measured it on our task.]
#qa[Did you beat WaW?][We do not claim to: different metric and data. We confirm their argument on field photos and add the sprayer's view.]
#qa[Why not train YOLO?][That is the research question: can we avoid labels? Trained results (≈ 80% mAP on cotton, Rahman 2023) are the ceiling we compare with.]
#qa[How many references, are they real?][51 in IEEE format; the journal and proceedings ones were generated from Crossref DOI records; an earlier AI-made bibliography had fake papers, which we removed.]

= H8. Implementation and engineering
#qa[Why Python and Streamlit?][The models are Python (PyTorch, Hugging Face); Streamlit gives a testable dashboard fast.]
#qa[Does it need internet in the field?][No for the spray decision (System 1 is local); yes for System 2 advice.]
#qa[Is it real-time?][0.6 s per photo on a laptop GPU; a real sprayer needs latency tests (future).]
#qa[How is it tested?][270 automated tests, CI on 3.11/3.13, two system test cycles on Windows, a verification run, a manual cycle (Part D7).]
#qa[What is mock mode?][Deterministic synthetic output for tests and laptops without GPU; always labelled MOCK; never calls the cloud.]
#qa[How do you install it?][Appendix A: clone, venv, `pip install -r requirements-lock.txt`, download models, `.env` with Cloudflare keys, `streamlit run app/app.py`.]
#qa[Where is the code?][github.com/Chaitanya-666/agriAgent, release v1.0.0.]

= H9. Honesty, AI tools, plagiarism
#qa[Did you use AI tools?][Yes, for code and drafts. That is why every number comes from running the code, every reference was checked against its DOI, and the AI mistakes we found (fabricated labels, fake references, the 1.0 gate bug, an invented mask quality, a dangerous rice dose) were removed and are reported in §6.3.]
#qa[Plagiarism?][The report is our own text; references are cited; the guide runs the plagiarism check (department limit under 30%).]
#qa[What went wrong in the project?][§6.3: AI-written status claims, fabricated labels, fabricated references, silent fake output, a gate that ignored its inputs, unmeasured promises. All fixed and documented.]

= H10. Contribution
#qa[What did you personally do?][Your row of Table B.1 (p. 40), in your own words. Never claim a part you did not build.]
#qa[How did you divide the work?][Four tracks: (1) vision, workflow and safety gate; (2) agronomy and herbicide advice; (3) data and evaluation; (4) application, testing and release (Appendix B).]

= H11. Limits, future, hard questions
#qa[Biggest weakness?][F1: with no crop detected, rule 4 can spray a whole beet; also cotton 10.4%; one crop really tested.]
#qa[Can a farmer use it tomorrow?][No: no GPS, no sprayer integration, one crop, no field trial. It measures how far zero-shot vision gets.]
#qa[If the result is 77.9%, why not ship?][8.8% of crop pixels sprayed and 104 of 363 beets touched is too much for a real field; a sprayer needs near zero crop damage.]
#qa[Your rules are just hand-made heuristics: where is the AI?][The AI is the zero-shot detector and segmenter (and the VLMs), and our finding is precisely that their labels cannot be trusted; transparent rules on their masks recover most of the performance and stay testable. That is the contribution.]
#qa[What would you do with 3 more months?][PhenoBench weed IoU vs WaW; BioCLIP features per plant with the gate on top; safe mode for rule 4 on new held-out data.]
#qa[Would the results hold on Indian fields?][Unknown; our claims are for young sugar beet in one public dataset. Indian field data is future work.]
#set text(10.5pt)

// ═══════════════════════════ PART I ═══════════════════════════
#part[PART I · CHECKLISTS AND RULES]

= I1. Before Mon 7 Dec (co-guide check)
- ☐ Print one copy of `docs/report_latex/main.pdf` (52 pp; unbound is fine) + a pen.
- ☐ Each member: own slides aloud twice, timed; 60-second pitch by heart.
- ☐ Deck on a pen drive *and* the laptop (PPTX + PDF).
- ☐ Questions to ask (note the answers): co-guide's name on title/certificate pages? "Project Report" or "Stage I Report"? On 8 Dec: shared split or each student the whole deck? Signatures and copies (6)? Conference paper: full draft or outline on 8 Dec, author order?
- ☐ After the check: send every correction to Chaitanya the same morning.

= I2. Mon 7 Dec evening
- ☐ Corrections applied, report rebuilt, re-tagged, depot copies refreshed.
- ☐ Print and bind *6 copies*: one per student + guide + department.
- ☐ Signatures: students on the Statement of Candidate (p. i); supervisor, HoD and two examiners on the approval sheet and certificate (pp. ii–iii); no signature on the acknowledgement.

= I3. Tue 8 Dec, 10:00 (final presentation)
- ☐ Arrive 9:30. Formal clothes. Bound black books.
- ☐ Demo laptop charged, app running in REAL mode, X2-170-0 already run once (Part G2).
- ☐ Deck in presenter view; clicker or one person on the keyboard.
- ☐ Conference paper draft (as agreed on 7 Dec).
- ☐ Everyone knows the speaking order and their hand-off line.

= I4. Rules in front of the examiners
+ Say "we measured", not "we proved". Every number is in the black book; never invent one.
+ Mention the weaknesses (slides 20, 24) *before* being asked.
+ Answer the question asked, then stop. Point to the page: "Table 5.6, page 25".
+ If you do not know: "I would have to check; it is in section …". Then a teammate may add.
+ Never contradict a teammate in front of the examiner; add: "to add to that …".
+ It is a *research prototype*, not a product for real spraying.
+ Claim only your own role.

#pagebreak()
= The numbers card (tear off, keep in your pocket)
#set text(10pt)
#table(
  columns: (1fr, 1fr),
  [*Headline (90 held-out, once)*], [*77.9% weeds hit · 8.8% crop sprayed · 95% saved*],
  [*Grounded SAM (gate 0.35)*], [1.8% weeds · 65.5% crop],
  [*Deployed 0.70 gate alone*], [sprays nothing; scores ≤ 0.68],
  [*Every mask (dev)*], [97.6% weeds · 93.9% crop],
  [*Dev set, rules*], [71.5% weeds · 4.6% crop],
  [*Plants (held-out)*], [177/215 weeds hit (CI 76.7–86.8%) · 104/363 beets touched],
  [*Cotton*], [10.4% recall],
  [*Agent (69 plants)*], [0 crop approved · 13/14 crop right · 0/25 weeds],
  [*20 patches*], [Qwen Groq 16 · Qwen CF 12 · Clef 14 · row 13 → weights 0.80/0.70/0.65],
  [*Agent maths*], [two agree: O = 9.33, P = 0.90 ≥ 0.85],
  [*Gate*], [conf ≥ 0.70 · quality ≥ 0.85 · mask ≤ 50% · map off above 85%],
  [*Rules*], [crop ≥ 30% overlap · row · weed < ¼ median crop · off-row if no crop],
  [*Speed / GPU*], [0.56–0.64 s/photo · load 4–14 s · peak ≈ 2.4 GB of 8 GB],
  [*Data*], [120 beet = 30 dev + 90 held-out · 8 cotton · 0 trained],
  [*Testing*], [270 tests (235 + 35) · F1–F30 · TC2 24/24 · v1.0.0],
  [*ICAR example*], [cotton CM_17: Amaranthus → pyrithiobac-sodium 75 g a.i./ha, PHI 160 d, p. 35],
  [*Slide 17*], [1 box 0.58 · 1.8% sprayed · 31/36 weeds · 0/3 beets · app shows ≈ 80% saved (buffer)],
  [*Base paper*], [Grounded SAM (Ren 2024) · closest: WaW (Chong, IROS 2025) 12.1% vs 62.7% IoU],
)
