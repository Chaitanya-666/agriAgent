// AgriAgent DEMO STRATEGY for the final presentation (Tue 8 Dec 2026, 10:00, VJTI); co-guide check Mon 7 Dec 9:30.
// Builds on guide 04 (Demo Playbook), guide 07/08 (who says what), guide 11 Part G (demo runbook) and the 4 Dec diagnostic.
// Every number is from the black book (docs/report_latex/main.pdf, printed pages) or from the real runs on 4 Dec 2026
// (RTX 5050 laptop, app code path, main at d972af1).
//   cd docs/guides && typst compile --root .. 12_Demo_Strategy.typ
#import "../template.typ": *
#show: doc.with(
  title: "Guide 12 · Demo Strategy",
  subtitle: "The live demo inside slide 17: the plan, the checklists, the fallback ladder, the traps and the answers",
  date: "4 December 2026",
)
#set heading(numbering: none)
#set text(9.8pt)
#set par(leading: 0.56em, justify: false)

#let red = rgb("#b3261e")
#let blue = rgb("#1f6fb2")
#let amber = rgb("#c27c0e")
#let say(body) = text(fill: rgb("#1d4f8a"))[“#body”]
#let qa(q, a) = block(breakable: false, below: 5pt)[#text(fill: rgb("#8a5a00"))[*Q: #q*] \ #a]
#let box2(title, color, body) = block(width: 100%, fill: color.lighten(90%), stroke: (left: 3pt + color), inset: 8pt, radius: (right: 3pt), below: 7pt)[*#title* #body]

#note(title: "The goal in one sentence")[
Show *one real photo* (X2-170-0, the photo of slide 17) going through the app in *real mode* in about *two minutes*, so the
examiners see with their own eyes that the detector's label is useless on it, and that our plant rules and safety gate
still spray the weeds and leave the beets alone: *1.8% of the photo sprayed, 47 weed patches, 0 of 3 beets touched*.
]

#box2("What the demo does NOT try to prove.", red)[
(1) *Accuracy.* One photo proves nothing statistically; the accuracy claim is slide 22 (90 held-out photos, Table 5.6,
p. 25). (2) That it works on *any crop or any photo*: our claims are for young sugar beet in one public dataset.
(3) That the cloud AI is fast or always right: it only advises. (4) That the escalation agent finds weeds (it does not:
0 of 25, slide 23). (5) That it is ready for a farm: no GPS, no sprayer, no field trial. If the demo shows something
odd, say so calmly; the honest explanation is worth more than a perfect screen.
]

#warn(title: "Superseded for the 10 Dec presentation (note added 7 Dec)")[
  After the 7 Dec review the deck has *20 slides* and a new speaker split. Slide numbers and the split in this guide refer to the old 30-slide deck. For the talk, use *guide 15* (`docs/guides/15_Final_Presentation_10Dec.pdf`). The panel said no demo video is needed and a live demo is unlikely; keep this only as a fallback if they ask to see the app.
]

= 1. Who does what
#table(
  columns: (18%, 82%),
  [*Who*], [*Job during slide 17*],
  [*Amit*], [Runs the laptop: every click, upload and scroll. Says nothing unless asked about testing or installation (his real role, Table B.1, p. 40).],
  [*Chaitanya*], [Narrates slide 17 live: says every line below and points at the screen. Answers questions during the demo. Decides on a fallback (section 4).],
  [*Sumant*], [Keeps time. Raises one finger at *1:30* and a closed hand at *2:15* (= "wrap up now").],
  [*Sahil*], [Holds the backup: the *printed slide 17* and the *printed black book open at p. 17*. Hands them over only if Chaitanya says "Plan C".],
)

= 2. The two minutes, step by step (inside slide 17)
Clock check from the run of show in guide 13: slides 1–16 take about 9.5 minutes, so slide 17 starts at about *9:30* and
gets about *2 minutes*: finish by about *11:30*. Then Amit switches back to the deck and continues with his slide 18.
#table(
  columns: (8%, 30%, 62%),
  [*Time*], [*Amit does*], [*Chaitanya says (and points at)*],
  [0:00], [Slide 17 is on screen. Press *Alt+Tab* to the browser (already open, sidebar visible).], [#say[This slide is a real run. Instead of reading it, Amit will run the same photo live.]],
  [0:10], [Nothing; leave the sidebar visible.], [Point at the sidebar, top to bottom: #say[Mock Mode is off, so these are the real models. Crop is sugar beet, so the prompt is "weed . sugar beet plant ." The slider under 0.70 only changes the drawing: the gate never sprays below 0.70.]],
  [0:25], [Drag *X2-170-0.png* from the Desktop onto "Upload Field Drone / Handheld Photo".], [#say[A real photo from the public sugar beet dataset, with official labels for every weed and beet.] While the spinner runs (usually 4–5 s; once 18 s when the cloud was slow): #say[Detection and segmentation take under a second on this laptop GPU; the extra seconds are the cloud advice.]],
  [0:40], [Nothing. Point the mouse at the green banner.], [#say[The banner says REAL OUTPUT: Grounding DINO and SAM 2 ran on this image. In mock mode it says MOCK; nothing can pass as real.]],
  [0:50], [Point at the yellow warning.], [#say[This warning is expected. The detector drew one box over the whole photo, "sugar beet plant" 0.58. A box that covers more than half the photo is thrown away, so no beet example is left; the planting-row rule protects the beets instead.]],
  [1:05], [Point at the four KPI cards.], [#say[1.8% of the photo is weed, in 47 clusters. Chemical Volume Saved says 79.6% because it counts the 10-pixel nozzle buffer around every patch; the 98% on our slide counts the spray map itself. Both are right.]],
  [1:20], [Point at the right image ("Detections (boxes) and approved spray zones").], [#say[The thin green frame is that one useless box. The red patches with magenta rings are the only places the gate approved: small plants off the row. The beets on the row are untouched.]],
  [1:35], [Tick *"Show every plant and what the system decided"*. Scroll to the picture.], [#say[Red sprayed, green protected as crop, yellow left alone; the caption says 50.5%, 48.2% and 1.4% of plant pixels. Against the official labels: 31 of 36 weeds hit, 0 of 3 beets touched.]],
  [1:50], [Scroll to "System 2". Point at the yellow status line.], [#say[The cloud model names the weeds, but the ICAR bulletin has no row for sugar beet and these weeds, so it says no evidence and prescribes nothing. It cannot invent a dose.]],
  [2:05], [*Optional*, only if Sumant has not closed his hand: Language → Hindi (about 4 s).], [#say[The farmer summary in Hindi. The safety sentences are fixed text, never the model's words.]],
  [2:15], [*Alt+Tab* back to the slideshow (still on slide 17). Next slide.], [#say[Same photo, same numbers as the slide. Amit will now show the mathematics behind it.]],
)
#text(8.8pt, fill: muted)[*Do not* show the GeoJSON download or the cotton photo in the 2-minute slot. Show them only if an examiner asks (answers in section 6).]

= 3. Setup checklists
== Sun 6 Dec, the day before, on the laptop that will present
- ☐ Decide *one* demo laptop (Chaitanya's RTX 5050 was verified on 4 Dec; Amit's RTX 3050 last on 8 Nov). Run everything below on *that* laptop.
- ☐ `git pull` on `main`; `PYTHONPATH=. python -m unittest discover -s tests` → *OK* (278 tests on `main` of 4 Dec: the report's 270 plus 8 for the demo preset).
- ☐ `.env` holds `CLOUDFLARE_ACCOUNT_ID` and `CLOUDFLARE_API_TOKEN`. Check with the app (System 2 answers), *never* by opening the file on a shared screen.
- ☐ `python scripts/download_models.py` (does nothing if the weights are cached). Then the models also load *without internet*.
- ☐ Copy `X2-170-0.png` (`data/datasets/sugarbeets_weeds_official/data/train/image/`) and `cotton_CM_17.jpg` (`data/outputs/test_photos/`) to the Desktop. Do *not* copy X2-30-0.
- ☐ Full rehearsal of section 2, *three times*, Amit clicking and Chaitanya talking, with Sumant's timer. Write the cold and warm times of *this* laptop here: cold ..... s · warm ..... s.
- ☐ *Offline test:* Wi-Fi off, upload X2-170-0 again: the spray map must still show 1.8% / 47. (Section 4 says what the screen shows.)
- ☐ Projector rehearsal if possible: HDMI cable *and* adapter, display set to *duplicate* (Windows: Win+P → Duplicate). Browser zoom so the four KPI cards fit in one row. Turn on Do Not Disturb; close WhatsApp, mail and download pop-ups; set sleep and screen lock to "never" while plugged in.
- ☐ Print *slide 17* on one A4 page (colour if possible) and pack the printed black book. Deck PPTX + PDF on the laptop *and* a pen drive.
- ☐ *Optional, if available on the demo laptop's copy of `main`* (added 4 Dec; never depend on it): `AGRIAGENT_DEMO=1 streamlit run app/app.py`, or opening `localhost:8501/?demo=1`, starts the app with Mock off and Crop Context = Sugar Beet. Even then, check both by eye; without it, do step 3 below by hand.

== Tue 8 Dec, on arrival (9:15, guide 13), at least 30 minutes before 10:00
+ Plug in the charger, connect the projector, set *duplicate*. Decide the network now: a working connection (or phone hotspot), *or Wi-Fi fully off*. A half-working network (login page, weak signal) is the worst case, because cloud calls then wait for a timeout.
+ Start the app: `source ~/.venvs/agriagent/bin/activate` (Linux) or `.venv\Scripts\activate` (Windows), then `streamlit run app/app.py`. Minimise the terminal; never put it on the projector.
+ In the browser: *Crop Context → Sugar Beet*, then *untick "Mock Mode (Fast Laptop Demo)"* (the optional demo preset does both). The app now runs the real models once on its synthetic sample: this is the warm-up (up to about 30 s the first time in the day). It shows 0.0% and a warning about the sample. Ignore it.
+ Upload X2-170-0 once. Check: REAL banner · yellow warning · *1.8% / 79.6% / 47 / 10 px* · verdict caption 50.5 / 48.2 / 1.4 · System 2 status "NO STATUTORY EVIDENCE FOUND". If any number differs, see trap T6.
+ Reset the stage: language back to English, untick the verdict view, remove the photo (× on the uploader), untick "Or use sample field photo for instant preview". The page now says "Please upload a field photo". Leave the tab open; open the deck at slide 1.

== 5 minutes before
☐ Sidebar: Mock *unticked*, Crop *Sugar Beet*, prompt `weed . sugar beet plant .`, slider *0.30* (default), buffer *10 px*, Force System 2 *unticked*, agent *unticked* ·
☐ X2-170-0 on the Desktop · ☐ charger in · ☐ display duplicated, deck on slide 1 · ☐ Do Not Disturb on · ☐ terminal minimised, `.env` not open anywhere ·
☐ Sahil has printed slide 17 + black book at p. 17 · ☐ Sumant has a watch · ☐ *nobody touches the browser* until slide 17.

= 4. The fallback ladder
#table(
  columns: (22%, 40%, 38%),
  [*Rung*], [*Use it when (trigger)*], [*Chaitanya says*],
  [*A. Live app* (plan)], [Everything in the 5-minute check passed.], [Section 2.],
  [*B. Slide 17*: same photo, same numbers], [Before the talk: the 9:00 check failed (no REAL banner, model error, projector does not show the browser): tell the team "*Plan B*", skip the demo, present slide 17 normally (75 s).
  During the demo: the spinner runs *more than 30 s* · a red box ("Pipeline Execution Failed", "Pipeline stopped") · a *MOCK* banner that one untick does not fix · numbers other than 1.8% / 47 after one check of the crop · the page reloads to Mock + Cotton.], [#say[The live run is taking too long; this slide is the same real run on the same photo, re-run on 4 December with identical numbers.] Then Alt+Tab and talk slide 17 as in guide 07. *Never retry more than once.*],
  [*C. Report Fig. 4.2 and 4.3* (pp. 17–18)], [The laptop or the projector is dead, and the deck cannot be shown from another laptop either.], [Hand over the printed slide 17 first. Then the book: #say[Figure 4.2 is the plain Grounded SAM baseline: nothing reached 0.70, so nothing was sprayed. Figure 4.3 is the app's plant view: on the left a photo where two beets are wrongly sprayed, which we analyse as finding F1; on the right cotton.] Say this honestly; these figures are *other photos*.],
)

#box2("No internet?", blue)[
*System 1, the spray decision, is fully local*; only the System 2 advice and the farmer-summary wording need the cloud.
Checked on 4 Dec with the network cut: the models load from the local cache, and X2-170-0 gives the *same* 1 box 0.58,
47 weed / 13 crop patches and 1.78%, in 0.38 s per photo. What changes on screen: the System 2 status says "NO STATUTORY
EVIDENCE FOUND — ZERO CHEMICALS PRESCRIBED" with weed "unidentified weed", and choosing Hindi shows the English template
with a note that the model did not answer. Say: #say[There is no network here, so only the advice is missing; the spray
map you see was decided on this laptop.] Skip the Hindi step and the cotton photo. (If the network is half-working,
switch Wi-Fi *off*; on Sunday a start with `HF_HUB_OFFLINE=1` also loaded both models correctly from the cache.)
]

= 5. Traps, and what to say
#table(
  columns: (4%, 32%, 64%),
  [*\#*], [*Trap*], [*What to do / say*],
  [T1], [The app *starts in Mock mode with crop Cotton* (both are defaults). A browser refresh (F5) or a new tab resets both (unless the optional demo preset is on).], [Set Sugar Beet and untick Mock *before* uploading (section 3). Never refresh the tab. If MOCK appears on the projector: #say[That banner says MOCK; one moment, real mode.] Untick once; if it does not turn REAL, go to rung B.],
  [T2], [*Chemical Volume Saved = 79.6%* while slide 17 says *98.2%*.], [Say it *before* anyone asks (step 1:05). The app counts the nozzle footprint, the spray map widened by the 10-px buffer (report p. 21, the line after Eq. 5.7); slide 17 and the report's "herbicide saved" (Eq. 5.13, p. 22) count the spray map itself: 100 − 1.78 = 98.2%. Not a bug.],
  [T3], [Yellow *"No plant in this photo was recognised as Sugar Beet"* on X2-170-0.], [Expected (step 0:50). The only beet box is the whole photo and is discarded by the more-than-half rule; the row rule protects the 13 on-row patches. With a *wrong* crop setting the same warning protects against finding F18 (p. 30).],
  [T4], [Using photo *X2-30-0*.], [*Never* for the main demo: two of its three beets are sprayed (Fig. 4.3, p. 18). Only if an examiner asks "show us a failure", and then say: #say[This is our finding F1, section 5.9.]],
  [T5], [Someone moves the *Detection Confidence Threshold* slider.], [Below 0.70 it only changes which boxes are drawn; the gate never sprays below 0.70 (the slider's own help text says so). But any slider change *reruns* the photo (about 4 s). Leave all sliders alone.],
  [T6], [Numbers on screen differ from 1.8% / 79.6% / 47.], [Almost always the crop setting (Cotton) or a moved slider. One check of the sidebar; if still different, rung B. Do not reason about it in front of the examiners.],
  [T7], [The cloud *diagnosis wording* changes (4 Dec: "Poa annua or similar annual grasses" in one run, "Poaceae family" in the next).], [Normal: the language model is not deterministic. The spray map is: same input, same map. The prescription comes from a fixed ICAR table row.],
  [T8], [An examiner asks to *upload their own photo*.], [Allowed, *after* the main demo, one photo, JPG/PNG only. Set the crop they name (the list has Cotton, Sugar Beet, Wheat, Rice). Before uploading, say: #say[We tested on young sugar beet from one public dataset; other crops, ages and lighting are outside our claims, and with no rows and no crop found the rules leave plants alone.] Whatever appears, explain it with the rules; never promise it is right.],
  [T9], [*Questions during the demo.*], [Amit keeps his hands still. Model and result questions: Chaitanya; testing, installation and the app: Amit (routing table, guide 13). One sentence (section 6), then continue, or: #say[Good question; may I finish the photo in 30 seconds and come back to it?] Only one person talks.],
  [T10], [The *terminal* shows errors with the Cloudflare account ID in a URL (seen in the offline test).], [Keep the terminal minimised. The app screen itself never prints it.],
)

= 6. Ten likely examiner questions during the demo
#columns(2, gutter: 12pt)[
#set text(9.3pt)
#qa[Is this real or a recording?][Real: the REAL banner means Grounding DINO and SAM 2 ran on this laptop's GPU just now; a failed model load stops with an error instead of faking output (§4.11).]
#qa[Why 79.6% saved here but 98% on your slide?][The app counts the 10-pixel nozzle buffer around each of the 47 patches; the slide counts the spray map itself, 1.8% of the photo (Eq. 5.13, p. 22).]
#qa[The detector says 0.58 and the gate needs 0.70; why was anything sprayed?][The sprayed patches come from the plant rules, not the detector's label; a mask labelled with the crop word is never sprayed. The highest detector score we ever saw was 0.68 (p. 24).]
#qa[How fast is it?][0.56–0.64 s per photo on this RTX 5050 after loading; loading takes 4–14 s once (§5.11, p. 29). The rest of the wait is the cloud advice.]
#qa[How do you know 31 of 36 weeds were hit?][The dataset's official labels, copied unchanged from its XML files by a script. On 90 held-out photos: 77.9% weed recall at 8.8% crop sprayed (Table 5.6, p. 25).]
#qa[What if I choose the wrong crop?][The warning appears; with a wrong crop, rule 4 can mark whole crop plants off the row as weeds. That is finding F18; the warning is the fix (p. 30).]
#qa[Does it need the internet?][Not for spraying: System 1 runs on the laptop. Only the System 2 advice uses Qwen on Cloudflare's free tier.]
#qa[Could the AI recommend a wrong herbicide or dose?][No: doses come only from the ICAR–DWR bulletin row for the declared crop and weed, clamped to its maximum, and the 9 banned, withdrawn or refused herbicides are rejected. For sugar beet there is no row, so it prescribes nothing.]
#qa[Show a case with a real prescription.][(Optional, about 10 s.) Crop Cotton, tick "Force System 2 Statutory Consultation", upload CM_17: Amaranthus → pyrithiobac-sodium 10% EC, 75 g a.i./ha, PHI 160 days, bulletin page 35 (§5.10).]
#qa[Can a farmer use this tomorrow?][No. It is a research prototype: no GPS (the GeoJSON uses a placeholder point at VJTI, 5 mm per pixel), no sprayer, no field trial, one crop really tested.]
]

= 7. Do not
#grid(
  columns: (1fr, 1fr),
  column-gutter: 14pt,
  [
    #set text(9.5pt)
    - *Do not debug live.* One retry at most, then rung B.
    - *Do not show `.env`*, the terminal or any key on the projector.
    - *Do not claim field readiness*, "accuracy" from one photo, or "proved"; say "we measured".
    - Do not use *X2-30-0* or the command-line script (it prints "SPRAYED" next to the whole-photo beet mask: display wording only, diagnostic §4).
  ],
  [
    #set text(9.5pt)
    - Do not refresh the browser tab, move a slider or tick the escalation agent (about 10 s per plant, 0 of 25 weeds found).
    - Do not open the old report or old viva deck (`docs/thesis/`, `AgriAgent_Final_Viva.pptx`).
    - Do not invent a number. If unsure: #say[It is in the report, section …]
    - Do not let two people answer the same question.
  ],
)

= Measured on 4 Dec 2026 (RTX 5050 laptop; `main` at d972af1, X2-170-0 re-checked at 119dd70)
#text(8.5pt)[
#table(
  columns: (34%, 66%),
  inset: 3.5pt,
  [*Run (app code path unless stated)*], [*Result*],
  [X2-170-0, crop sugar beet, real models], [1 box "sugar beet plant" 0.58 · 47 weed / 13 crop / 0 unsure patches · *1.78%* sprayed · app saved 79.6% · official labels: *31/36 weeds hit, 0/3 beets*, 0 crop pixels sprayed, 98.22% saved],
  [CM_17, crop cotton, Force System 2], [Amaranthus (Pigweed) → pyrithiobac-sodium 10% EC, *75 g a.i./ha*, PHI *160 days*, ICAR row page 35 · 3 weed patches, 0.06% of the photo],
  [First run of the day (command line, cold disk)], [≈ 28 s from start to spray map, + 4.3 s System 2],
  [First run in a fresh app process], [13.0–15.4 s in 3 runs (≈ 9–11 s loading + first inference, 3.6–4.3 s System 2)],
  [Warm, X2-170-0], [*4.0–4.7 s* in 5 of 6 runs (System 1 0.33–0.56 s, rest System 2); *once 17.9 s* (slow cloud)],
  [Warm, CM_17 + Force System 2], [9.9–11.3 s (two System 2 calls)],
  [No network (cut on purpose)], [cold 6.9 s, warm *0.38 s*, same spray map],
  [Farmer summary · app server · tests], [summary English 2.0 s, Hindi 4.2 s · headless Streamlit server healthy in 0.85 s (models load on the first real run) · 278 tests OK],
)
]
