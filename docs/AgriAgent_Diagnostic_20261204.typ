// Full project diagnostic on Fri 4 Dec 2026, three days before the co-guide check (7 Dec) and four before the final presentation (8 Dec).
//   cd docs && typst compile AgriAgent_Diagnostic_20261204.typ
#import "template.typ": *
#show: doc.with(
  title: "AgriAgent Diagnostic, 4 December 2026",
  subtitle: "Where the project stands, what was checked today, and everything still pending before 7 and 8 December",
  date: "4 December 2026",
)
#set heading(numbering: "1.")
#let ok = badge("OK", rgb("#2f8f46"))
#let todo = badge("TO DO", rgb("#b3261e"))
#let watch = badge("WATCH", rgb("#c27c0e"))
#let info = badge("INFO", rgb("#1f6fb2"))
#let p1 = badge("P1", rgb("#b3261e"))
#let p2 = badge("P2", rgb("#c27c0e"))
#let p3 = badge("P3", rgb("#5b6470"))

#note(title: "Bottom line")[
The *project itself is finished and healthy*: code frozen at release v1.0.0, 270 tests pass today, the black book (52 pp)
rebuilds identically, the 30-slide deck is in place, and a *real run on the laptop GPU today reproduces slide 17 exactly*.
What is left is *people and paper work*, not engineering: (1) the co-guide check on *Mon 7 Dec 9:30* with a *printed* report,
(2) a *conference paper* that Prof. Dhore asked for on 3 Dec (not started), (3) making sure the three teammates and the
demo laptop are ready for *Tue 8 Dec 10:00*, and (4) small housekeeping (PR #41, two slide blemishes, licence, calendar).
]

= Timeline from today
#table(
  columns: (24%, 76%),
  [*When*], [*What happens*],
  [Fri 4 Dec (today)], [Diagnostic + Complete Project Handbook (guide 11) built and shared to the depot.],
  [Sat 5 Dec 10:00], [Calendar: "FYP checkup before the showcase (with Claude)". Use it for: your 9 slides aloud, mock questions, decisions in §4.],
  [Sun 6 Dec], [Print *one review copy* of `docs/report_latex/main.pdf` (unbound is fine). Demo dry run on the demo laptop (handbook Part G). Team rehearsal call.],
  [*Mon 7 Dec 9:30*], [AR VR Lab: Prof. Saurabh Dalvi (co-guide, with Prof. Dhore) checks report + PPT. Note every correction.],
  [Mon 7 Dec evening], [Apply corrections → rebuild → re-tag → re-copy depot → print and bind *6 copies* (4 students + guide + dept).],
  [*Tue 8 Dec 10:00*], [Final presentation, project stage 1: deck + live demo + black book; per student up to 15 min + 5–10 min questions. Show the conference paper draft.],
  [31 Jan 2027], [AICCoNS 2027 paper submission deadline (CMT). Notification 28 Feb, camera-ready 1–10 Apr, conference 28–30 Apr 2027.],
)

= What was checked today, and the result
#table(
  columns: (24%, 1fr, auto),
  [*Check*], [*How / result*], [],
  [Unit + end-to-end tests], [`PYTHONPATH=. python3 -m unittest discover -s tests` → *270 tests OK* in 10.7 s.], [#ok],
  [Lint], [`ruff check .` → all checks passed.], [#ok],
  [Black book], [`tectonic main.tex` → 52 pages; extracted text *identical* to the committed PDF (only overfull-box warnings of 2–17 pt, invisible in print).], [#ok],
  [Deck], [30 slides, speaker notes = presenter lines; PPTX in repo identical to the depot copy.], [#ok],
  [Real pipeline, slide-17 photo], [X2-170-0, crop sugar beet, real Grounding DINO + SAM 2 on the RTX 5050: *1 box "sugar beet plant" 0.58, 1.78% of the photo sprayed, 47 weed / 13 crop patches* = exactly slide 17.], [#ok],
  [Cloud reasoning], [Cloudflare Qwen 3.8 answered (diagnosis "grass weeds … seedling"; no ICAR row for sugar beet → "no evidence", as designed).], [#ok],
  [Release], [v1.0.0 published 8 Nov, source zip + SHA-256 attached.], [#ok],
  [PR #41], [Open, CI 4/4 green, mergeable, *blocked only by the 1-review ruleset*.], [#watch],
  [Depot copies], [All 7 PDFs/PPTX in `labworksdepot/FYP_AgriAgent/` byte-identical to the repo (`cmp`).], [#ok],
  [Calendar], [7 Dec 9:30 and 8 Dec 10:00 IST correct. 5 Dec checkup text still said "9 or 10 Dec" → updated today.], [#ok],
  [Branch], [`chaitanya/blackbook-latex` = origin (b3a45f1); nothing unpushed. Two untracked folders (§5).], [#ok],
)

= Pending, in priority order
#table(
  columns: (auto, 1fr, 2.6cm, 1.6cm),
  [*P*], [*Item and what exactly to do*], [*Who*], [*By*],
  [#p1], [*Printed review copy* of the black book for the 7 Dec check (unbound is fine). Bring a pen; write every correction on it.], [Chaitanya], [Sun 6],
  [#p1], [*Conference paper, AICCoNS 2027* (Springer CCIS). Prof. Dhore (3 Dec, via the CFP mail): "prepare paper for the above conference, use the template provided at the conference, present paper at the time of presentation". *Not started.* Facts read from aiccons.com today: Springer CCIS format (Word template on the site; LaTeX `llncs` is the same Springer format), *7–13 pages* (USD 50 per extra page, max 16), similarity *15–20%* excluding references, single-blind, submit PDF via Microsoft CMT, *deadline 31 Jan 2027*. Best-fit track: Track 1 "Foundation Models, Agentic Intelligence, and Multimodal AI", subtopic "AI for Smart Agriculture". Student fee (SAARC, early bird to 15 Mar 2027): USD 210 online / 270 in person. *Decide:* author order (4 students + Prof. Dhore; co-guide?), and whether 8 Dec needs a full draft or an outline. Content can be condensed from the report (Ch. 1, 3–6) in about a day of work.], [Chaitanya (+ Claude)], [draft 8 Dec],
  [#p1], [*Team readiness.* No evidence yet that Amit, Sumant, Sahil have practised. Send them the new *Complete Project Handbook* (guide 11) today with their chapter page numbers; hold one timed run-through on Sun 6.], [Chaitanya], [Sun 6],
  [#p1], [*Demo laptop.* Real mode verified today on your laptop (RTX 5050). Amit's (RTX 3050) last verified 8 Nov. Do the Part G dry run on whichever laptop presents. *Five demo traps* are listed in §4.], [Amit / Chaitanya], [Sun 6],
  [#p2], [*Slide 29* (references 2/3): the last reference ([26] Faster R-CNN) runs into the footer text. *Slide 22* chart: the labels "gate 0.50" and "gate 0.50 + exclusion" overlap. 10-minute fix in `build_fyp_pptx.js`, then re-export and re-copy to the depot.], [Claude on request], [Sun 6],
  [#p2], [*Questions for 7 Dec* (ask Prof. Dalvi / Prof. Dhore): (a) add the co-guide's name to the title, approval and certificate pages? (b) title "Project Report" or "Stage I Report" (his message says "project stage 1")? (c) on 8 Dec, does each student present the whole deck alone for 15 min, or do we split it? (d) who signs which page; 6 copies right? (e) conference paper: full draft by 8 Dec or outline; author list.], [Chaitanya], [Mon 7],
  [#p2], [*PR #41* (project details + reference materials, 7/8 Dec dates). Run: `! gh pr merge 41 --merge --admin`. Today's diagnostic + handbook go on the same branch.], [Chaitanya], [any time],
  [#p3], [*Licence.* Repo is public with no licence (asked Prof. Dhore as Q11 on 7 Nov, no answer). A conference paper usually states code availability; add MIT once he agrees.], [Chaitanya], [before paper],
  [#p3], [`conferencepaperReq/` holds Prof. Dhore's forwarded email: keep it out of git (add to `.git/info/exclude`). `ui_tests/` is leftover output of the Software Testing lab (Selenium, 23/23 on 10 Nov): not part of the FYP; leave or exclude.], [Chaitanya], [any time],
)

= Risks for 8 December, and the answer to each
#table(
  columns: (32%, 68%),
  [*Risk*], [*Answer / mitigation*],
  [App opens in *Mock mode* with crop *Cotton*], [Both are the defaults. Before uploading: untick "Mock Mode (Fast Laptop Demo)", set "Crop Context" = Sugar Beet. A wrong crop is exactly finding F18.],
  [Screen says *"Chemical Volume Saved ≈ 80%"* while slide 17 says 98%], [Both are right. The app counts the 10-px *nozzle buffer* around each of the 47 patches (`compute_herbicide_savings`, `spray_footprint`); slide 17 and the report (Eq. 5.13) count the spray map itself (1.8% sprayed → 98.2% saved). Say so before anyone asks.],
  [Yellow warning *"no plant was recognised as sugar beet"* on the slide-17 photo], [Expected. The detector's only beet box covers the whole photo, so it is discarded (> 50% rule); the plant rules then protect the 13 on-row beets by the *row rule*. This is the same situation as F1; rows save it here.],
  [Using photo *X2-30-0* in the demo], [Avoid unless you want to show F1 live: two of its three beets are sprayed (report Fig. 4.3 caption says so). Use X2-170-0 (slide 17) or cotton CM_17.],
  [CLI prints *"SPRAYED"* next to the crop mask], [The CLI marks a mask "SPRAYED" if *any* pixel of it is on the map: the whole-photo beet mask overlaps the weed patches (0.3–1.8%). Display wording only; use the app, not the CLI, in the demo.],
  [Code reader sees `route(detection_confidence=1.0, predicted_iou=1.0, …)` in `workflow.py`], [That call checks *only the map-level 85% infestation rule*; per-mask confidence and quality were already checked mask by mask just above it (comment in the code). It is *not* the old 1.0 bug (Section 4.3 of the report).],
  [No internet / Cloudflare quota], [System 1 (the spray decision) is fully local. Only the System 2 text needs the cloud (free tier: 10,000 neurons/day; one photo ≈ 16–40). If the network fails the gate still works and the screen says System 2 failed.],
  [First real run is slow], [Model load 4–14 s once per app process; afterwards about 0.6 s per photo plus about 15 s of cloud diagnosis. Run one photo *before* the examiners arrive.],
  [Teammate asked a deep technical question], [Handbook Part F gives each member their slides, their real role (Table B.1) and safe answers; anything deeper: "Chaitanya built that part; I can show where it is in the report: section …".],
  [Deck reference numbers differ from the report], [The deck numbers its 51 references in slide order (Chong = [12]); the report uses its own order (Chong = [1]). Both are complete IEEE entries. Handbook §E.3 has the mapping of the key ones.],
)

= State of the deliverables
#table(
  columns: (28%, 72%),
  [*Deliverable*], [*State*],
  [Code], [v1.0.0 (tag on 8c4afe7, main). Python 3.11–3.13; 235 unit + 35 end-to-end tests; CI on 3.11 and 3.13.],
  [Black book], [`docs/report_latex/main.pdf`, 52 pp, LaTeX, Prof. Dhore's 18 Nov review applied (tag `blackbook-review-2026-11-18`). 51 IEEE references, 25 surveyed papers, all checked against DOI records.],
  [Deck], [`docs/slides/AgriAgent_FYP_Presentation.pptx`, 30 slides in the department order; speaker notes; slide split locked 17 Nov.],
  [Co-guide pack], [`docs/AgriAgent_Project_Details.pdf` (2 pp) + `docs/report_latex/reference_materials.pdf` (5 pp); in depot `4_send_to_prof_dalvi/`.],
  [Team guides], [10 Master Guide (15 pp), 07 Presentation Kit (team 14 pp, Chaitanya 15 pp), 08 Slide Distribution (2 pp), *new 11 Complete Project Handbook*.],
  [Old files that must NOT be printed or shown], [`docs/thesis/AgriAgent_Final_Report.pdf` (old Typst report, 36 pp), `docs/slides/AgriAgent_Final_Viva.pptx` (old 14-slide viva deck), everything under `submission/` (dated review snapshots).],
  [Conference paper], [#todo Not started (see §3).],
)

= Known technical limits (frozen, stated in the report)
- *F1:* when the detector finds no crop, rule 4 sprays off-row plants of any size, so a whole beet can be sprayed (§5.9; size-limit trade-off in Table 5.9).
- *Cotton:* plant rules reach only 10.4% weed recall (rule 3 assumes weeds are smaller than the crop).
- *RQ2:* the escalation agent adds no recall (0 of 25 weeds).
- *F25:* the same Qwen model scored 16/20 on Groq and 12/20 on Cloudflare; the agent's weights belong to the provider they were measured on.
- No GPS, no sprayer, no field trial; claims are for young sugar beet in one public dataset.
- Observed today, not in the report: the CLI's "SPRAYED" wording (§4). Not worth a code change during the freeze.

= Team contribution, as recorded
Locked 7 Nov (`CONTRIBUTIONS.md`, `scripts/contributions.py`); report Appendix B is a *roles* table without numbers.
Chaitanya: about 97% of the code and all experiments, report and slides. Amit: first dashboard, both system test cycles,
release v1.0.0, live demo. Sumant: first version of the System 2 agronomy module. Sahil: the dataset downloader. Each
member must claim exactly their Table B.1 row (p. 40), nothing more.

= What was done today
+ This diagnostic (`docs/AgriAgent_Diagnostic_20261204.pdf`).
+ `docs/guides/11_Complete_Project_Handbook.pdf`: the full project documentation for all four authors (story, every component, maths with worked numbers, results, literature, one chapter per presenter, demo runbook, question bank, day-of checklists).
+ Live verification runs (tests, lint, report rebuild, two real GPU runs, cloud check), AICCoNS 2027 requirements read from aiccons.com.
+ Calendar: 5 Dec checkup description updated to the 7/8 Dec dates.
+ Depot `labworksdepot/FYP_AgriAgent/`: handbook in `1_share_with_team_whatsapp/`, diagnostic in `3_chaitanya_only/`, README updated.
