// Who does what in front of the panel on Tue 8 Dec 2026, the real work Sumant and Sahil add before the print, and the plan Fri 4 – Tue 8 Dec.
//   cd docs/guides && typst compile --root .. 13_Roles_and_Run_of_Show.typ
#import "../template.typ": *
#show: doc.with(
  title: "AgriAgent: Roles, Tasks and Run of Show",
  subtitle: "Who presents, who answers, who does which task before the print, and the plan from Fri 4 to Tue 8 Dec 2026",
  date: "4 December 2026",
)
#set heading(numbering: "1.")
#set text(9.6pt)
#set par(justify: false)

#warn(title: "Superseded for the 10 Dec presentation (note added 7 Dec)")[
  After the 7 Dec review the deck has *20 slides* and a new speaker split. Slide numbers and the split in this guide refer to the old 30-slide deck. For the talk, use *guide 15* (`docs/guides/15_Final_Presentation_10Dec.pdf`). The presentation is now on Thu 10 Dec, 10:00.
]

= The plan on one page

*What we are presenting.* AgriAgent is a *research prototype that answers three questions*: can modern vision-language models tell weeds from crop without training (RQ1: no, the labels fail), does a model-based agent help (RQ2: safe, but it found no extra weeds), and what makes the system usable (RQ3: four plant rules behind a deterministic safety gate, giving 77.9% of weed pixels sprayed at 8.8% crop on 90 unseen photos). The build is finished: no new features before 8 Dec.

*Who is in the room.* One external examiner, Prof. V. D. Dhore (our guide), and the final-year project mentor. Three or four other people watch.

#table(
  columns: (auto, 1fr),
  [*Day*], [*What happens*],
  [Fri 4 Dec, evening], [This plan goes to the group. Sumant and Sahil confirm by 22:00 that they have the repo cloned and Python set up (Appendix A of the report). They read their task (§3) and the handbook.],
  [Sat 5 Dec], [Morning: Sumant and Sahil work on their tasks (§3). 16:00 call: each member presents their slides once, timed. Then the first grilling round, 10 min each, on their own area (§5).],
  [Sun 6 Dec], [By 18:00: Sumant and Sahil open a PR from *their own* GitHub accounts. 18:00–20:00: Chaitanya reviews and merges, regenerates `CONTRIBUTIONS.md`, updates Table B.1 and the slide-14 and slide-27 notes with the real results. 20:00: full run-through with the live demo on the presentation laptop, then the second grilling round. Print one review copy of the report.],
  [Mon 7 Dec, 9:30], [Co-guide check (Prof. Saurabh Dalvi, AR VR Lab) with the printed copy. Apply corrections the same day. Print 6 copies, bind them, get signatures.],
  [Tue 8 Dec, 9:15], [Arrive. Setup checklist from guide 12 (demo strategy). 10:00: present.],
)

#note(title: "The rule behind the new split")[
  Every member presents and defends *work they actually did*. Sumant and Sahil get a bigger part *because they do a real task this weekend* (§3), committed under their own names, so the git history, `CONTRIBUTIONS.md` and Table B.1 all agree. If a task is not finished by Sunday 18:00, Table B.1 stays as it is and that member presents the original split. An examiner's second follow-up question always exposes a claim nobody can back up; work you did yourself holds up.
]

= Who presents what

The deck stays at 30 slides in the same order, and the split is the one in guide 08. Everyone presents. Chaitanya *opens* (problem), presents the *design* (architecture, gate, rules), the *live walkthrough*, the *headline result* (slide 22) and the *conclusion*, and leads the questions. What is new is the evidence behind the others' slides: Sumant presents his ICAR re-check on slide 14, and Sahil presents his reproduction and error analysis on slide 27, where it motivates the future-scope fixes. On slide 22 Chaitanya adds one line: "Sahil reproduced this result independently from our written instructions."

#table(
  columns: (auto, auto, auto, 1fr),
  [*Order*], [*Slides*], [*Presenter*], [*About*],
  [1], [1–3], [Chaitanya], [Title and team; background; problem statement (≈ 2 min)],
  [2], [4–10], [Sumant], [Objectives and RQ1–RQ3; survey; gaps; base paper (≈ 3 min)],
  [3], [11–13], [Chaitanya], [Architecture; safety gate; plant rules (≈ 2.5 min)],
  [4], [14], [Sumant], [Agent and ICAR advice, plus his re-check of the ICAR rows (≈ 1 min)],
  [5], [15–16], [Amit], [Datasets; implementation (≈ 1 min)],
  [6], [17], [Chaitanya narrates, Amit drives], [System walkthrough + live demo (≈ 2 min)],
  [7], [18–19], [Amit], [Maths 1/2 and 2/2 (≈ 1.5 min)],
  [8], [20–21], [Sahil], [Evaluation method; RQ1 baseline (≈ 1.5 min)],
  [9], [22], [Chaitanya], [Headline result on 90 unseen photos; credits Sahil's reproduction (≈ 1 min)],
  [10], [23–25], [Amit], [Agent results; limitation F1; testing (≈ 1.5 min)],
  [11], [26], [Chaitanya], [Conclusion (≈ 0.5 min)],
  [12], [27–30], [Sahil], [His error analysis (10 photos cause most of the crop damage, and why) → the future-scope fixes; references only mentioned. Hand-over: "Our work is also written up as a research paper. Chaitanya will present it." (≈ 1.5 min)],
  [13], [Paper PDF], [Chaitanya, Sumant, Amit, Sahil], [The AICCoNS 2027 paper, which Prof. Dhore asked us to present: shown as the PDF itself, scripts and page map in guide 14 (WhatsApp file 10). Chaitanya ends: "Thank you. We're happy to take questions on the project or the paper." (≈ 5 min; 2-min solo version if time is short)],
)
About 24 minutes in total with the paper. If the panel asks for less, cut the survey (slides 6–8) to one sentence each and give the paper's 2-minute version, never the results.

*Hand-over lines.* End your part by naming the next person and topic: "…that is the problem. Sumant will take you through what we set out to do and what others have tried." Keep them short. The person who presents a slide also clicks for it; Amit sits at the laptop for slide 17.

= Tasks this weekend (real work, own commits)

Each task takes about 4–6 hours. It produces a file in `docs/results/`, is committed from the member's own GitHub account, and is pushed as a PR by *Sunday 18:00*. Chaitanya reviews it but does not rewrite it. Ask him when stuck; he can point you to where things are, but the work and the write-up are yours.

== Sumant: independent check of the ICAR advice (owner of System 2 and literature)

Why it matters: System 2 prints herbicide doses for a farmer. A wrong dose is the most dangerous output the project has. On 20 Oct one check found a rice overdose (20 g against a 15 g maximum). A *second, independent* check by another person is standard practice for safety-critical tables.

+ *S1. Re-check every row against the bulletin.* Open `data/knowledge_base/icar_dwr_herbicide_use_bulletin22.pdf` (printed page = PDF page − 8). For every row in `CANONICAL_ICAR_TABLE_ROWS` (`src/agronomy/knowledge_store.py`), every entry of `BANNED_HERBICIDES` and every value of `STATUTORY_DOSAGE_CEILINGS_G_PER_HA` (`src/agronomy/prescription.py`), compare the crop, herbicide, dose, water volume, waiting period, weeds and page with the bulletin. Do it *without* looking at `docs/results/icar_table_check_20261020.md` first; compare with it only at the end.
+ *S2. Test the refusals.* With `--mock` off and the cloud key set, run
  ```
  python scripts/run_live_pipeline.py --crop cotton \
      --image data/outputs/test_photos/cotton_CM_17.jpg
  ```
  and record the advice. Then design and run at least 6 cases where System 2 *must refuse or stay silent*, for example: a banned herbicide asked for by name, a dose above the ceiling, a crop that is not in the bulletin, no internet or no key, and an unknown weed. For each, write expected vs actual.
+ *Write up* `docs/results/icar_recheck_sumant_20261206.md`: one table per check (row, bulletin value, code value, page, verdict), the test-case table, and a 3-line summary ("N rows checked, M agree, K differences: …"). If you find a real difference, report it to Chaitanya at once; it is a finding, not a failure.

*What you can then say:* "I independently re-checked all N rows of the ICAR table and the M dose ceilings against the bulletin, and tested K refusal cases; result: …". Use your real numbers.

== Sahil: reproduce the headline and find where it fails (owner of data and evaluation)

Why it matters: the headline (77.9% / 8.8% / 95.0%) is our main claim. A result only counts when *someone other than its author* can reproduce it from the written instructions. Your first contribution was the dataset downloader, so you are the natural person to start from a fresh clone.

+ *H1. Independent reproduction.* On your own laptop (a GPU is not required; CPU is slower but works), or at the keyboard of the team laptop: follow Appendix A of the report from a fresh clone. Then run:
  ```
  python scripts/run_baseline.py --exclusion --name repro_sahil \
      --manifest data/manifests/eval_manifest_v2_holdout.json
  ```
  Compare every number in the summary with `docs/results/holdout_plant_rules_v3_20261018.md`. Write down anything in Appendix A that did not work as written.
+ *H2. Error analysis.* The crop damage is concentrated: *10 of the 90 photos cause 79% of all crop pixels sprayed*. The worst one, `X5-510-0`, alone causes 21% (99.7% of its crop sprayed). Five photos cause 85% of the missed weed pixels. Open the overlay of each of these 15 photos (`data/outputs/baseline/repro_sahil/figures/`) next to the official label. For each photo write *why* it failed in one line, then group the reasons. Example groups to check (find your own): no crop recognised so the size rule has no reference (limitation F1), beets touching weeds, very small beets, rows not detected. Count how many photos fall in each group.
+ *Write up* `docs/results/holdout_error_analysis_sahil_20261206.md`: the reproduction table (report value vs your value), the 15-photo table (photo, crop % sprayed, weed recall, cause), the counts per cause, and a 3-line conclusion: which fix would remove the most crop damage? This links straight to slide 24 (F1) and slide 27 (future scope).

*What you can then say:* "I reproduced the held-out result from the written instructions, and found that most of the crop damage comes from a few photos, mainly because …". Use your real finding.

== Amit and Chaitanya

- *Amit:* no new task. Rehearse slides 15–16, 18–19 and 23–25, and the demo (guide 12). On Sunday, run the demo once on your own 4 GB laptop too, so we have a second machine.
- *Chaitanya:* review and merge the two PRs; regenerate `CONTRIBUTIONS.md` with `python scripts/contributions.py`; update Table B.1 and the slide 14 and 27 notes with exactly what was done; rebuild the report, deck and kits; run both grilling rounds.

= Questions: who answers what

Chaitanya leads the questions: he takes any question put to the whole team, and he is the backup on every topic. A question put to a named member is answered by that member first. If you get stuck, say "Let me hand that to Chaitanya" (or to the owner below). Each person should pass at most once: a lead who answers everything makes the others look like passengers, and the mentor watches for exactly that.

#table(
  columns: (1fr, auto, auto),
  [*Topic*], [*First*], [*Backup*],
  [Motivation, problem, why zero-shot], [Chaitanya], [Sumant],
  [Literature, base paper (Grounded SAM), WaW, research gap], [Sumant], [Chaitanya],
  [Grounding DINO / SAM 2 inside, thresholds, why tiny models], [Chaitanya], [Sumant],
  [Plant rules, safety gate, why 0.70 if scores stop at 0.68], [Chaitanya], [Amit],
  [System 2, ICAR bulletin, doses, banned list, cloud models], [Sumant], [Chaitanya],
  [Datasets, fabricated labels, dev vs held-out split, metrics], [Sahil], [Chaitanya],
  [Headline numbers, confidence intervals], [Chaitanya], [Sahil],
  [Reproduction, where the rules fail (error analysis)], [Sahil], [Chaitanya],
  [Agent results (0/25), odds formula, maths slides], [Amit], [Chaitanya],
  [Testing, 270 tests, test cycles, release, the app], [Amit], [Chaitanya],
  [Future scope, field trial, product readiness], [Sahil], [Chaitanya],
  [The conference paper (AICCoNS 2027): status, novelty, constants, validity (guide 14 §5)], [Chaitanya], [the author of that section],
  ["What did *you* do?"], [Each for themselves], [Nobody else],
)

== What each panel member is likely to probe

- *External examiner:* novelty ("is this just Grounded SAM?"), rigour ("how do you know the labels are right; did you tune on the test set?"), and each member's own part ("show me your code").
- *Prof. Dhore:* knows the project. Expect the conference paper, the meaning of the results, future work, and whether everyone understands the whole story.
- *Final-year mentor:* process and fairness: timeline, documentation, report format, plagiarism, and *individual contribution*. Expect "who did what?" and "how did you split the work?".

== "What did you do?": answers in 30 seconds

Say what you did, show one piece of evidence, and give one thing you learned. Never claim another member's row.

- *Chaitanya:* "I set the research questions and built the pipeline, the safety gate, the plant rules and the agent, and ran the evaluation. Evidence: Chapter 5 and the repository. Lesson: measure against official labels before trusting any number; our first evaluation set was fabricated."
- *Sumant:* "I wrote the first version of System 2, the herbicide advice module, and this weekend I independently re-checked the whole ICAR table and tested the refusal cases: [your numbers]. Evidence: `docs/results/icar_recheck_sumant_…md`. Lesson: [yours]."
- *Amit:* "I built the first dashboard, ran both system test cycles on a fresh Windows machine (8 issues found, then 24 of 24 passing), prepared the v1.0.0 release and run the demo. Evidence: the test sheets and the release. Lesson: [yours]."
- *Sahil:* "I wrote the dataset downloader, and this weekend I reproduced the headline result from the written instructions and analysed where it fails: [your finding]. Evidence: `docs/results/holdout_error_analysis_sahil_…md`. Lesson: [yours]."

#warn(title: "Do not")[
  - Do not claim work outside your row, and do not say "we all did everything equally". The mentor has the git history.
  - Do not guess a number. Say "It is in the report, Table 5.x" and turn to it.
  - Do not call the system field-ready. It is a research prototype tested on public photos.
  - Do not debug live. If the demo fails, go to the fallback in guide 12.
]

= Grilling rounds (Sat and Sun)

Chaitanya plays examiner for 10 minutes per member, on that member's area, using handbook 11 Part H and the probe boxes. Score each answer *solid / shaky / wrong*. Anything shaky or wrong is re-asked on Sunday. Three questions everyone must answer without notes:
+ The project in 60 seconds: problem → what we built → one number → one finding.
+ RQ1, RQ2 and RQ3 with their answers.
+ Why the safety gate is plain code and not a model.

= What to read

Read *only* these: the deck with speaker notes, guide 07 (presentation kit, your slides), this plan, handbook 11, and guide 12 (demo strategy, Amit and Chaitanya). The older guides 00–06 and the week dossiers predate the final results; where they disagree, the report wins.
