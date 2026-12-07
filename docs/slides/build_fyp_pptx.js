// Builds docs/slides/AgriAgent_FYP_Presentation.pptx: the 20-slide final-presentation deck.
//
// 7 Dec 2026 rework after the review with Prof. Dalvi and Prof. Dhore (the 30-slide deck of
// 18 Nov is in git history):
//   - at most 20 slides, 20-25 minutes, every member speaks his own slides;
//   - AgriAgent is a HELPER EYE: it marks likely weeds and protects the crop; the farmer decides.
//     Never present it as the one that decides to spray;
//   - sugar beet only (cotton removed), financial cost, SDGs, the innovation (the flow of
//     pretrained models, gates and escalation), flow-of-execution and sequence diagrams,
//     input photo -> flow images -> input vs output, GUI screenshots, VLM vs Clef comparison,
//     the 1/4-median sensitivity sweep; maths kept but presented fast.
// Same title as the LaTeX report. Numbers come from docs/results/*.
//
//   NODE_PATH=<folder with node_modules/pptxgenjs@3.12> PPTX_SKILL_SCRIPTS=<pptx skill>/scripts \
//     node docs/slides/build_fyp_pptx.js && uv run --with python-pptx python docs/slides/set_speaker_notes.py
//
// Assets in docs/slides/fyp_assets: equation images (*.tex -> tectonic), walk/*.png
// (scripts/make_walkthrough_figure.py --panels-dir), gui_*.png (real-mode screenshots of the
// Streamlit app, 7 Dec). The build also writes fyp_assets/speaker_notes.json.

const fs = require("fs");
const path = require("path");
const pptxgen = require("pptxgenjs");
const REFS = require("./fyp_assets/refs.json");

const OUT = path.join(__dirname, "AgriAgent_FYP_Presentation.pptx");
const ASSET = (n) => path.join(__dirname, "fyp_assets", n);

const THEME = {
  name: "AgriAgent",
  headFontFace: "Cambria",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "1C2620", lt1: "FFFFFF", dk2: "3D4741", lt2: "F4F7F2",
    accent1: "2F6B3A", accent2: "B4501A", accent3: "25466E",
    accent4: "E8EFE6", accent5: "F2A57A", accent6: "D3DFD2",
    hlink: "2F6B3A", folHlink: "6A746D",
  },
};
const MUTED = "6A746D";
const HEX = { green: "2F6B3A", orange: "B4501A", blue: "25466E", grid: "D9E0DA", text: "3D4741" };

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE"; // 13.333 x 7.5 in
pres.title = "AgriAgent: A Safety-Gated Zero-Shot Vision Pipeline for Crop-Weed Spot Spraying";
pres.author = "Chaitanya Shinde, Amit Ingle, Sumant Vetal, Sahil Chavan (VJTI)";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;
const W = 13.333, M = 0.6, CW = W - 2 * M;

// ── Layouts
const titlePh = {
  placeholder: {
    options: { name: "title", type: "title", x: M, y: 0.72, w: CW, h: 0.9, fontFace: THEME.headFontFace, fontSize: 28, bold: true, color: C.text1, align: "left", valign: "top", margin: 0 },
    text: "Title",
  },
};
const footerObjs = [
  { text: { text: "AgriAgent · B.Tech FYP · VJTI 2026–27 · a helper eye for the farmer", options: { x: M, y: 7.05, w: 7, h: 0.3, fontSize: 10, color: MUTED, margin: 0 } } },
];
const slideNo = { slideNumber: { x: W - M - 0.6, y: 7.05, w: 0.6, h: 0.3, fontSize: 10, color: MUTED, align: "right" } };
pres.defineSlideMaster({ title: "CONTENT", background: { color: C.background1 }, objects: [titlePh, ...footerObjs], ...slideNo });
pres.defineSlideMaster({ title: "CONTENT_ALT", background: { color: C.background2 }, objects: [titlePh, ...footerObjs], ...slideNo });
pres.defineSlideMaster({ title: "DARK", background: { color: C.text1 }, ...slideNo });

// ── Helpers
const order = [];
const cite = (...keys) => "[" + keys.map((k) => {
  if (!REFS[k]) throw new Error("unknown reference " + k);
  if (!order.includes(k)) order.push(k);
  return order.indexOf(k) + 1;
}).join(", ") + "]";

const NOTES = {};
const notes = (s, who, t) => { const n = pres.slides.length; NOTES[n] = `[${who}] ${t}`; s.addNotes(NOTES[n]); };
const eyebrow = (s, t, color = C.accent1) =>
  s.addText(t.toUpperCase(), { x: M, y: 0.32, w: CW, h: 0.32, fontSize: 13, bold: true, charSpacing: 2, color, margin: 0, isTextBox: true, objectName: "eyebrow" });
const card = (s, x, y, w, h, fill = C.background2, line = C.accent6, dash) =>
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.08, fill: { color: fill }, line: { color: line, width: 1, ...(dash ? { dashType: "dash" } : {}) }, objectName: "card" });
const note = (s, t, y = 6.62) =>
  s.addText(t, { x: M, y, w: CW, h: 0.35, fontSize: 11, color: MUTED, margin: 0, isTextBox: true, objectName: "source" });
const text = (s, t, x, y, w, h, o = {}) =>
  s.addText(t, { x, y, w, h, fontSize: 16, color: C.text2, valign: "top", margin: 0, isTextBox: true, ...o });
const hdr = (t) => ({ text: t, options: { bold: true, color: C.background1, fill: { color: C.accent1 } } });
const table = (s, rows, o) => s.addTable(rows, {
  x: M, y: 1.85, w: CW, fontSize: 14, color: C.text2, valign: "middle",
  border: { type: "solid", pt: 0.75, color: "C9D6CB" }, fill: { color: C.background1 }, margin: 0.06, ...o,
});
const boxCard = (s, x, y, w, h, head, body, headColor = C.accent1, size = 15, fill) => {
  card(s, x, y, w, h, fill || C.background2);
  text(s, head, x + 0.22, y + 0.15, w - 0.44, 0.45, { fontSize: 17, bold: true, color: headColor });
  text(s, body, x + 0.22, y + 0.62, w - 0.44, h - 0.75, { fontSize: size });
};
const badge = (s, x, y, label, fill = C.accent1, d = 0.5) => {
  s.addShape(pres.shapes.OVAL, { x, y, w: d, h: d, fill: { color: fill }, line: { color: fill, width: 0 }, objectName: "badge" });
  text(s, label, x, y, d, d, { fontSize: 14, bold: true, color: C.background1, align: "center", valign: "middle" });
};
const stat = (s, x, y, w, big, small, color = C.accent2) => {
  s.addText(big, { x, y, w, h: 0.8, fontFace: "Cambria", fontSize: 40, bold: true, color, margin: 0, isTextBox: true });
  text(s, small, x, y + 0.82, w, 0.75, { fontSize: 14 });
};
const img = (s, file, x, y, w, h, alt) => s.addImage({ path: file, x, y, w, h, altText: alt });
// Title: fill the layout placeholder but also pin geometry, so every renderer places it the same.
const TT = () => ({ placeholder: "title", x: M, y: 0.72, w: CW, h: 0.9, fontFace: THEME.headFontFace, fontSize: 28, bold: true, color: C.text1, align: "left", valign: "top", margin: 0 });
const slide = (master, section) => pres.addSlide({ masterName: master, sectionTitle: section });
const arrow = (s, x1, y1, x2, y2, o = {}) => s.addShape(pres.shapes.LINE, {
  x: Math.min(x1, x2), y: Math.min(y1, y2), w: Math.abs(x2 - x1) || 0.0001, h: Math.abs(y2 - y1) || 0.0001,
  flipH: x2 < x1, flipV: y2 < y1,
  line: { color: o.color || "3D4741", width: o.width || 1.25, endArrowType: o.noHead ? undefined : "triangle", ...(o.dash ? { dashType: "dash" } : {}) },
  objectName: "connector",
});
const chartText = { catAxisLabelFontFace: "+mn-lt", valAxisLabelFontFace: "+mn-lt", dataLabelFontFace: "+mn-lt", titleFontFace: "+mn-lt", legendFontFace: "+mn-lt" };

let s;

// ════════════════════════════════════════ 1 Title
pres.addSection({ title: "Title" });
s = slide("DARK", "Title");
s.addText("B.TECH FINAL YEAR PROJECT · DEPARTMENT OF COMPUTER ENGINEERING AND IT · VJTI · 2026–27", { x: M, y: 0.55, w: CW, h: 0.4, fontSize: 14, bold: true, charSpacing: 2, color: "9FC7A5", margin: 0, isTextBox: true });
s.addText("AgriAgent", { x: M, y: 1.45, w: CW, h: 1.1, fontFace: "Cambria", fontSize: 58, bold: true, color: C.background1, margin: 0, isTextBox: true });
s.addText("A Safety-Gated Zero-Shot Vision Pipeline for Crop–Weed Spot Spraying", { x: M, y: 2.55, w: 11.5, h: 0.9, fontFace: "Cambria", fontSize: 28, color: "DDE6DE", margin: 0, isTextBox: true });
s.addText("A helper eye for the farmer: it marks likely weeds and protects the crop. The farmer decides.", { x: M, y: 3.45, w: 11.5, h: 0.5, fontSize: 18, italic: true, color: "F2A57A", margin: 0, isTextBox: true });
s.addTable([
  [{ text: "Chaitanya Shinde", options: { bold: true } }, "231070066"],
  [{ text: "Amit Ingle", options: { bold: true } }, "231070020"],
  [{ text: "Sumant Vetal", options: { bold: true } }, "241070906"],
  [{ text: "Sahil Chavan", options: { bold: true } }, "241070909"],
], { x: M, y: 4.45, w: 5.2, colW: [2.9, 2.3], fontSize: 16, color: "DDE6DE", border: { type: "none" }, margin: 0.03, rowH: 0.36 });
s.addText([
  { text: "Project guide", options: { breakLine: true, color: "9FC7A5", fontSize: 13, bold: true } },
  { text: "Prof. V. D. Dhore", options: { fontSize: 22, bold: true, color: C.background1 } },
], { x: 7.4, y: 4.5, w: 5.3, h: 1.0, margin: 0, isTextBox: true });
s.addText("Veermata Jijabai Technological Institute, Matunga, Mumbai 400019", { x: 7.4, y: 5.6, w: 5.3, h: 0.6, fontSize: 14, color: "BFD0C2", margin: 0, isTextBox: true });
notes(s, "Chaitanya", "Good morning. We are Chaitanya, Amit, Sumant and Sahil, guided by Prof. Dhore. One line: AgriAgent looks at a field photo, marks the plants that are likely weeds and protects the crop, using pretrained models only. It is a helper eye: it never sprays, the farmer decides. Each of us presents one part.");

// ════════════════════════════════════════ 2 Motivation and problem
pres.addSection({ title: "Introduction" });
s = slide("CONTENT", "Introduction");
eyebrow(s, "Introduction · motivation and problem");
s.addText("Weeds are patchy, yet the whole field gets herbicide", TT());
stat(s, M, 1.85, 3.7, "₹92,000 cr", "yearly loss to weeds in 10 major Indian crops (≈ USD 11 billion) " + cite("gharde2018weedloss"));
stat(s, M, 3.5, 3.7, "₹3,700–7,900", "per acre that farmers spend on weed treatment " + cite("maity2026weedindia"), C.accent3);
text(s, "Spot treatment saves herbicide only if the camera can tell a weed from the crop: still the main barrier " + cite("slaughter2008review") + ".", M, 5.2, 3.7, 1.3, { fontSize: 15 });
card(s, 4.75, 1.85, 7.98, 2.35, C.background2, C.accent6);
text(s, [
  { text: "Problem statement", options: { bold: true, color: C.accent1, breakLine: true } },
  { text: "Given one RGB field photo and the crop name, show the farmer which plants are likely weeds and which are crop, using pretrained models only (no labelled training data), on a laptop, with every mark explainable." },
], 4.97, 2.0, 7.55, 2.1, { fontSize: 17 });
card(s, 4.75, 4.4, 7.98, 2.1, "FBE3D5", C.accent5);
text(s, [
  { text: "Our stance: a helper eye, never the decision maker", options: { bold: true, color: C.accent2, breakLine: true } },
  { text: "Spraying a crop plant costs more than missing a weed, so anything uncertain is left unmarked. AgriAgent marks and explains; the farmer looks, decides and treats." },
], 4.97, 4.55, 7.55, 1.9, { fontSize: 17 });
notes(s, "Sumant", "Why this matters: weeds cost Indian agriculture about 92,000 crore a year (Gharde et al., ICAR-DWR, Crop Protection 2018), and a farmer spends 3,700 to 7,900 rupees per acre on weed treatment. Herbicide goes on the whole field although weeds grow in patches. The hard part is not the nozzle but telling a weed from the crop. Say clearly: our system does not spray. It marks and explains; the farmer decides. That is also why uncertain plants are never marked: wrongly spraying the crop is costlier than missing a weed.");

// ════════════════════════════════════════ 3 Financial cost
s = slide("CONTENT_ALT", "Introduction");
eyebrow(s, "Introduction · financial cost");
s.addText("What spraying costs, and what our camera and compute cost", TT());
table(s, [
  [hdr("Cost item"), hdr("Figure"), hdr("Source")],
  ["Weed treatment by the farmer", "₹3,700–7,900 per acre", "Maity et al. 2026 " + cite("maity2026weedindia")],
  ["Herbicide programme (PRE + POST, incl. labour)", "₹1,780–4,640 per acre", "same, Table 2 (authors' estimate)"],
  ["Hand weeding (labour at ₹450 per day)", "₹8,100–24,300 per acre", "same, Table 2"],
  ["Spot spraying in practice (large machines)", "59% herbicide saved on 1M+ acres", "John Deere See & Spray, 2024 " + cite("deere2024seespray")],
], { x: M, y: 1.8, w: 7.55, colW: [3.05, 2.2, 2.3], fontSize: 13, rowH: 0.62 });
boxCard(s, 8.4, 1.8, 4.33, 3.15, "Running AgriAgent", "Camera: the farmer's phone (₹0 extra) or a Raspberry Pi Camera 3 (≈ ₹3,000, Indian retail)\nCompute: a laptop GPU, 0.6 s per photo; CPU only: 6–14 s (measured)\nSystem 2 cloud: free tier, ₹0", C.accent3, 14, C.background1);
card(s, M, 5.1, CW, 1.4, C.background1, C.accent2);
text(s, [
  { text: "Example: ", options: { bold: true, color: C.accent2 } },
  { text: "with ₹2,000 of herbicide per acre per spray, treating only marked patches at the 59% saving real spot-sprayers achieve would save ≈ ₹1,180 per acre per spray. A knapsack sprayer guided by our map needs no new machine. This is an estimate, not a field trial." },
], M + 0.25, 5.22, CW - 0.5, 1.2, { fontSize: 15 });
notes(s, "Sumant", "Prof. Dalvi asked for the financial side. Weed treatment costs 3,700 to 7,900 rupees an acre (Maity et al. 2026). A herbicide programme costs 1,780 to 4,640 including labour, while hand weeding costs 8,100 to 24,300 (their Table 2, based on the authors' field experience). Large spot-spraying machines save 59% herbicide on average (John Deere, 2024). Our system needs only a phone or a 3,000-rupee camera and a laptop; the cloud part runs on a free tier. The rupee saving shown is an example calculation, not something we measured in a field. If asked: our photos show 95% of the area unmarked, but real nozzles are coarser than pixels, so we quote the machine figure, not our pixel figure.");

// ════════════════════════════════════════ 4 Objectives + SDGs
s = slide("CONTENT", "Introduction");
eyebrow(s, "Introduction · objectives and SDGs");
s.addText("Six objectives, tied to four Sustainable Development Goals", TT());
const objs = [
  ["O1", "Zero-shot vision (Grounding DINO + SAM 2) on a laptop GPU, no training"],
  ["O2", "A deterministic safety gate decides what may be marked; uncertain plants stay unmarked"],
  ["O3", "Measure on official labels: crop wrongly marked, weeds found; held-out set used once"],
  ["O4", "Test one bounded escalation agent (VLMs) on unsure plants"],
  ["O5", "Herbicide advice only from the ICAR bulletin " + cite("choudhury2016icar")],
  ["O6", "Farmer-facing app: marked map, GeoJSON, summary in English, Hindi, Marathi"],
];
objs.forEach(([id, t], i) => {
  badge(s, M, 1.9 + i * 0.75, id, C.accent1, 0.5);
  text(s, t, M + 0.65, 1.9 + i * 0.75, 5.4, 0.6, { fontSize: 15, valign: "middle" });
});
const sdgs = [
  ["SDG 2 · Zero Hunger", "Target 2.4, sustainable food production: protect yield from weeds.", "O1, O3"],
  ["SDG 3 · Good Health", "Target 3.9, fewer illnesses from hazardous chemicals: less herbicide handled.", "O2, O5"],
  ["SDG 6 · Clean Water", "Target 6.3, less release of hazardous chemicals: less runoff into water.", "O3"],
  ["SDG 12 · Responsible Consumption", "Target 12.4, sound management of chemicals: dose only from the bulletin.", "O5, O6"],
];
sdgs.forEach(([h, b, o], i) => {
  const x = 6.95 + (i % 2) * 2.95, y = 1.85 + Math.floor(i / 2) * 2.35;
  card(s, x, y, 2.8, 2.2, C.background2, C.accent6);
  text(s, h, x + 0.18, y + 0.12, 2.45, 0.6, { fontSize: 15, bold: true, color: C.accent3 });
  text(s, b, x + 0.18, y + 0.72, 2.45, 1.05, { fontSize: 13 });
  text(s, "→ " + o, x + 0.18, y + 1.78, 2.45, 0.3, { fontSize: 13, bold: true, color: C.accent2 });
});
note(s, "SDG targets from the UN 2030 Agenda " + cite("un2015sdg") + ".", 6.62);
notes(s, "Sumant", "Six objectives. O2 is the heart: a fixed, testable gate decides what may be marked, and anything uncertain is left alone. On the right, four of the 17 SDGs our work touches, each with the exact UN target: 2.4 sustainable food production, 3.9 fewer illnesses from hazardous chemicals, 6.3 less chemical release into water, 12.4 sound management of chemicals. The orange line says which objectives serve that goal.");

// ════════════════════════════════════════ 5 Literature survey
pres.addSection({ title: "Literature survey" });
s = slide("CONTENT_ALT", "Literature survey");
eyebrow(s, "Literature survey");
s.addText("Supervised models need labels; zero-shot models struggle with weed vs crop", TT());
table(s, [
  [hdr("Work"), hdr("Approach"), hdr("Result / limitation")],
  ["Milioto et al. 2018, ICRA " + cite("milioto2018realtime"), "Real-time CNN, crop–weed in sugar beet", "Accurate, but trained on labels of that field"],
  ["Weyler et al. 2023, IEEE RA-L " + cite("weyler2023domain"), "Domain generalisation for crop–weed", "Trained models drop on new fields"],
  ["Hasan et al. 2021, Comput. Electron. Agric. " + cite("hasan2021survey"), "Survey of deep weed detection", "Labelled data is the main cost"],
  ["Liu et al. 2024, ECCV " + cite("liu2024groundingdino") + "; Ravi et al. 2025 " + cite("ravi2025sam2"), "Grounding DINO (text → boxes); SAM 2 (masks)", "Strong zero-shot, label = prompt word"],
  ["Ren et al. 2024, Grounded SAM " + cite("ren2024groundedsam"), "DINO boxes → SAM masks", "The pipeline we start from"],
  ["Chong et al. 2025, IROS " + cite("chong2025zeroshot"), "SAM + BioCLIP, weeds as outliers", "Weed IoU 12.1% vs 62.7% supervised"],
  ["Bah 2018 " + cite("bah2018unsupervised") + "; Louargant 2018 " + cite("louargant2018rowcrops") + ", Remote Sens.", "Planting rows replace labels", "Off-row plants = weed candidates"],
  ["Woebbecke et al. 1995, Trans. ASAE " + cite("woebbecke1995color"), "Excess-green colour index", "Separates plant from soil"],
  ["Partel et al. 2019, Comput. Electron. Agric. " + cite("partel2019sprayer"), "Low-cost smart sprayer", "Nozzles are cheap; the decision is hard"],
  ["Nasir et al. 2026, Front. Plant Sci. " + cite("nasir2026vlmweed"), "Six commercial VLMs on weeds", "Accuracy 0.15–0.75: advise, not decide"],
], { colW: [4.1, 3.85, CW - 7.95], fontSize: 12.5, rowH: 0.41 });
notes(s, "Sahil", "Three groups. Supervised networks (Milioto, Weyler) work but need labelled photos of the same field and degrade on new fields. Zero-shot foundation models (Grounding DINO, SAM 2, Grounded SAM) need no labels, but the closest work, Chong et al. IROS 2025, reaches only 12.1% weed IoU against 62.7% supervised. Classical tools (excess green, planting rows) need no labels at all. And VLMs, tested by Nasir 2026, are too unreliable to decide alone. The full 25-paper survey is in Chapter 2 of the report.");

// ════════════════════════════════════════ 6 Gaps + base paper
pres.addSection({ title: "Literature gaps" });
s = slide("CONTENT", "Literature gaps");
eyebrow(s, "Literature gaps and base paper");
s.addText("Four gaps, and the base pipeline we build on", TT());
[
  ["G1", "Supervised accuracy needs labels from the same field " + cite("hasan2021survey", "weyler2023domain") + "."],
  ["G2", "Text-prompted zero-shot was argued, not measured, to fail for crop vs weed " + cite("chong2025zeroshot") + "."],
  ["G3", "Papers report IoU / mAP, not what matters in the field: crop wrongly marked, weeds found."],
  ["G4", "No transparent, testable layer between the models and the farmer; VLMs unreliable alone " + cite("nasir2026vlmweed") + "."],
].forEach(([id, t], i) => {
  badge(s, M, 2.0 + i * 1.12, id, i === 1 ? C.accent2 : C.accent1, 0.55);
  text(s, t, M + 0.75, 2.0 + i * 1.12 - 0.175, 5.6, 0.9, { fontSize: 15, valign: "middle" });
});
boxCard(s, 7.2, 1.85, 5.53, 1.85, "Base pipeline: Grounded SAM " + cite("ren2024groundedsam"), "Grounding DINO-tiny → SAM 2-tiny, prompt “weed . sugar beet plant .”, no training.", C.accent1, 15);
boxCard(s, 7.2, 3.9, 5.53, 2.15, "Closest work: Chong et al. 2025 " + cite("chong2025zeroshot"), "Zero-shot crop–weed with SAM + BioCLIP; says text prompts are ill-defined for weeds. We measure that claim on the field metrics and add the safety layer.", C.accent3, 15);
notes(s, "Sahil", "Four gaps. G2 and G3 are the research gap: nobody measured Grounded SAM on the numbers a farmer cares about. G4 is our design gap: nothing sits between the model and the farmer that can be tested rule by rule. Base paper: Grounded SAM (Ren et al. 2024), with SAM 2 in place of SAM. Closest peer-reviewed work: Chong et al., IROS 2025. We do not claim to beat their IoU; different metric and data.");

// ════════════════════════════════════════ 7 Innovation
pres.addSection({ title: "Proposed system" });
s = slide("CONTENT_ALT", "Proposed system");
eyebrow(s, "Our innovation", C.accent2);
s.addText("What is new: a safety-gated flow of pretrained models, not a new network", TT());
[
  ["1", "Cheap first, models last", "Local models and plain rules first; the slow VLMs only for plants still unsure, under a call budget."],
  ["2", "One gate decides what is marked", "Fixed, unit-tested checks. Anything uncertain or failing stays unmarked, with a reason."],
  ["3", "Self-calibrating plant rules", "Planting row and size against the crop in the same photo: no training, no labels."],
  ["4", "Grounded advice only", "Doses come from the ICAR bulletin, never from the model; safety sentences are fixed text."],
].forEach(([n, h, b], i) => {
  const x = M + i * 3.07;
  card(s, x, 1.85, 2.9, 2.3, C.background1, C.accent6);
  badge(s, x + 0.2, 2.0, n, C.accent2, 0.48);
  text(s, h, x + 0.8, 2.0, 1.95, 0.6, { fontSize: 15, bold: true, color: C.text1, valign: "middle" });
  text(s, b, x + 0.2, 2.68, 2.55, 1.4, { fontSize: 13.5 });
});
table(s, [
  [hdr(""), hdr("Needs labelled data"), hdr("Explains each mark"), hdr("Runs on a laptop"), hdr("Who decides")],
  ["Supervised crop–weed CNN", "yes", "no", "yes", "the model"],
  ["Grounded SAM alone", "no", "no", "yes", "the prompt word"],
  ["AgriAgent", "no", "yes: rule + reason", "yes, 0.6 s/photo", "the farmer (gate only marks)"],
], { y: 4.4, colW: [3.0, 2.15, 2.4, 2.1, CW - 9.65], fontSize: 13, rowH: 0.42 });
note(s, "Innovation category: our own flow of pretrained models (gates, rules, escalation), since no model is trained or changed.", 6.42);
notes(s, "Chaitanya", "Our innovation is the flow, not a new network. A project can train its own model, modify one, or build a unique flow around pretrained models: ours is the third. Four ideas. One: cheap evidence first, the slow cloud models only for what is still unsure, with a budget. Two: a single deterministic gate decides what may be marked, and failure always means 'do not mark'. Three: plant rules calibrate themselves on each photo, using the row and the crop's own size. Four: herbicide doses come only from the ICAR bulletin. The table shows the difference: we need no labels, every mark has a reason, and the farmer stays the decision maker.");

// ════════════════════════════════════════ 8 Flow of execution (activity diagram)
s = slide("CONTENT", "Proposed system");
eyebrow(s, "Proposed system · flow of execution (activity diagram)");
s.addText("One photo, from upload to the farmer's decision", TT());
const act = (x, y, w, h, t, fill = "E8EFE6", line = HEX.green, o = {}) => {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.1, fill: { color: fill }, line: { color: line, width: 1.2, ...(o.dash ? { dashType: "dash" } : {}) }, objectName: "activity" });
  text(s, t, x + 0.06, y, w - 0.12, h, { fontSize: o.size || 12, align: "center", valign: "middle", color: o.color || "1C2620", bold: !!o.bold });
};
const dec = (x, y, w, h, t) => {
  s.addShape(pres.shapes.DIAMOND, { x, y, w, h, fill: { color: "FFF6D8" }, line: { color: HEX.orange, width: 1.2 }, objectName: "decision" });
  text(s, t, x + 0.15, y + 0.1, w - 0.3, h - 0.2, { fontSize: 11, align: "center", valign: "middle", color: "1C2620" });
};
// row 1 (left to right)
const R1 = 2.55, R2 = 4.3, R3 = 5.85;
s.addShape(pres.shapes.OVAL, { x: M, y: R1 + 0.3, w: 0.3, h: 0.3, fill: { color: "1C2620" }, line: { color: "1C2620" }, objectName: "start" });
act(1.15, R1, 1.65, 0.9, "Farmer: photo + crop name");
act(3.15, R1, 1.65, 0.9, "1 Detect\nGrounding DINO");
act(5.15, R1, 1.65, 0.9, "2 Segment\nSAM 2");
dec(7.15, R1 - 0.1, 1.6, 1.1, "quality < 0.85?");
act(7.2, R1 - 0.95, 1.5, 0.55, "re-prompt with a point", "F4F7F2", HEX.green, { size: 11 });
act(9.15, R1, 1.75, 0.9, "3 Plant rules: crop / weed / unsure");
arrow(s, 0.9, R1 + 0.45, 1.15, R1 + 0.45);
arrow(s, 2.8, R1 + 0.45, 3.15, R1 + 0.45);
arrow(s, 4.8, R1 + 0.45, 5.15, R1 + 0.45);
arrow(s, 6.8, R1 + 0.45, 7.15, R1 + 0.45);
arrow(s, 8.75, R1 + 0.45, 9.15, R1 + 0.45);
text(s, "no", 8.75, R1 + 0.1, 0.4, 0.3, { fontSize: 11, color: MUTED });
arrow(s, 7.8, R1 - 0.1, 7.8, R1 - 0.4);
text(s, "yes", 7.42, R1 - 0.42, 0.4, 0.3, { fontSize: 11, color: MUTED });
arrow(s, 8.15, R1 - 0.4, 8.15, R1 - 0.02);
// row 2 (right to left)
dec(9.2, R2 - 0.15, 1.65, 1.2, "4 Safety gate: all checks pass?");
arrow(s, 10.02, R1 + 0.9, 10.02, R2 - 0.15);
act(11.25, R2, 1.45, 0.9, "withhold, with a reason", "F4F7F2");
arrow(s, 10.85, R2 + 0.45, 11.25, R2 + 0.45);
text(s, "no", 10.85, R2 + 0.08, 0.4, 0.3, { fontSize: 11, color: MUTED });
act(11.15, R1, 1.6, 0.9, "optional agent: row → Clef → Qwen (advice)", "E6ECF5", HEX.blue, { dash: true, size: 11 });
arrow(s, 11.97, R2, 11.97, R1 + 0.9, { dash: true, color: HEX.blue });
arrow(s, 11.15, R1 + 0.7, 10.6, R2 + 0.05, { dash: true, color: HEX.blue });
act(6.95, R2, 1.85, 0.9, "marked weed patches, minus every crop pixel", "FBE3D5", HEX.orange, { size: 11.5 });
arrow(s, 9.2, R2 + 0.45, 8.8, R2 + 0.45);
text(s, "yes", 8.8, R2 + 0.08, 0.4, 0.3, { fontSize: 11, color: MUTED });
dec(4.95, R2 - 0.15, 1.65, 1.2, "weeds or unsure found?");
arrow(s, 6.95, R2 + 0.45, 6.6, R2 + 0.45);
act(2.9, R2, 1.7, 0.9, "5 System 2: Qwen VLM names the weed", "E6ECF5", HEX.blue, { size: 11.5 });
arrow(s, 4.95, R2 + 0.45, 4.6, R2 + 0.45);
text(s, "yes", 4.6, R2 + 0.08, 0.4, 0.3, { fontSize: 11, color: MUTED });
dec(M, R2 - 0.15, 1.95, 1.2, "ICAR row for crop + weed?");
arrow(s, 2.9, R2 + 0.45, 2.55, R2 + 0.45);
// row 3 (left to right)
act(M, R3, 1.95, 0.75, "yes: bulletin dose (clamped)\nno: “ask the agri officer”", "E6ECF5", HEX.blue, { size: 11 });
arrow(s, M + 0.97, R2 + 1.05, M + 0.97, R3);
act(3.4, R3, 3.2, 0.75, "6 Show the farmer: marked map, summary EN/HI/MR, GeoJSON", "D3DFD2", HEX.green, { size: 11.5 });
arrow(s, 2.55, R3 + 0.37, 3.4, R3 + 0.37);
arrow(s, 5.77, R2 + 1.05, 5.77, R3, { color: HEX.text });
text(s, "no", 5.82, R2 + 1.1, 0.4, 0.3, { fontSize: 11, color: MUTED });
act(7.0, R3, 2.5, 0.75, "Farmer reviews and decides", "1C2620", "1C2620", { color: "FFFFFF", bold: true, size: 13 });
arrow(s, 6.6, R3 + 0.37, 7.0, R3 + 0.37);
s.addShape(pres.shapes.OVAL, { x: 9.9, y: R3 + 0.2, w: 0.35, h: 0.35, fill: { color: "FFFFFF" }, line: { color: "1C2620", width: 3 }, objectName: "end" });
arrow(s, 9.5, R3 + 0.37, 9.9, R3 + 0.37);
text(s, "Green: local, deterministic (System 1) · Blue: cloud, advisory only (System 2) · Dashed: optional", 10.4, R3 - 0.05, 2.35, 0.95, { fontSize: 11, color: MUTED });
notes(s, "Chaitanya", "Follow the arrows. The farmer gives a photo and the crop name. Grounding DINO finds boxes, SAM 2 draws masks; a weak mask is re-prompted with a point, at most twice. The plant rules then judge every green patch. The yellow diamond is the gate: only patches that pass every check are marked, and the crop pixels are cut out; everything else is withheld with a reason. The dashed blue path is the optional escalation agent: it can only advise, the gate still decides. If weeds were found, System 2 names the weed and looks up the ICAR row; with no row it says 'ask your agriculture officer'. The last box is the farmer, who decides. This is VisionWorkflowRunner.run in src/workflow.py.");

// ════════════════════════════════════════ 9 Sequence diagram
s = slide("CONTENT_ALT", "Proposed system");
eyebrow(s, "Proposed system · sequence diagram");
s.addText("Who calls whom, in order", TT());
const lanes = ["Farmer", "Streamlit app", "Workflow runner", "DINO + SAM 2", "Rules + safety gate", "System 2 + ICAR"];
const lx = (i) => M + 0.98 + i * 2.034;
const TOP = 1.72, BOT = 6.3;
lanes.forEach((name, i) => {
  const fill = i === 0 ? "1C2620" : i === 5 ? "E6ECF5" : i === 4 ? "FFF6D8" : "E8EFE6";
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: lx(i) - 0.93, y: TOP, w: 1.86, h: 0.5, rectRadius: 0.08, fill: { color: fill }, line: { color: i === 5 ? HEX.blue : i === 4 ? HEX.orange : HEX.green, width: 1 }, objectName: "lifeline-head" });
  text(s, name, lx(i) - 0.93, TOP, 1.86, 0.5, { fontSize: 12, bold: true, align: "center", valign: "middle", color: i === 0 ? "FFFFFF" : "1C2620" });
  s.addShape(pres.shapes.LINE, { x: lx(i), y: TOP + 0.5, w: 0.0001, h: BOT - TOP - 0.5, line: { color: "9AA59D", width: 1, dashType: "dash" }, objectName: "lifeline" });
});
const msgs = [
  [0, 1, "photo + crop name"],
  [1, 2, "run(state)"],
  [2, 3, "detect → boxes"],
  [2, 3, "segment → masks"],
  [2, 4, "spray_map: plant rules on every green patch + gate"],
  [4, 4, "optional agent (advice)"],
  [4, 2, "marked patches + withheld reasons"],
  [2, 5, "only if needed: name weed, ICAR lookup"],
  [5, 2, "bulletin row, or “no evidence”"],
  [2, 1, "final state"],
  [1, 0, "marked map + summary"],
];
const step = (BOT - TOP - 0.85) / msgs.length;
msgs.forEach(([a, b, label], k) => {
  const y = TOP + 0.85 + k * step;
  const back = b < a;
  if (a === b) {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: lx(a), y: y - 0.12, w: 0.35, h: 0.3, rectRadius: 0.05, fill: { type: "none" }, line: { color: HEX.blue, width: 1.1, dashType: "dash" }, objectName: "self-call" });
    text(s, label, lx(a) + 0.42, y - 0.17, 2.2, 0.38, { fontSize: 10.5, color: HEX.blue, valign: "middle" });
    return;
  }
  arrow(s, lx(a), y + 0.1, lx(b), y + 0.1, { color: back ? "6A746D" : "1C2620", dash: back });
  const x0 = Math.min(lx(a), lx(b));
  text(s, `${k + 1}. ${label}`, x0 + 0.08, y - 0.2, Math.abs(lx(b) - lx(a)) - 0.12, 0.28, { fontSize: 10.5, color: "1C2620" });
});
note(s, "Solid arrow = call, dashed = return. Steps 3–4 re-prompt SAM 2 when mask quality q < 0.85; step 8 runs only when weeds or unsure plants were found. No message goes to a sprayer.", 6.45);
notes(s, "Chaitanya", "The same run as a UML sequence diagram. Solid arrows are calls, dashed arrows are returns. The app calls the workflow runner once; the runner calls the vision models, then the spray-map node, which runs the plant rules and the gate (and, if switched on, the escalation agent). System 2 is called only when weeds or unsure plants were found. The app then shows the marked map, the summary in three languages and a GeoJSON file. Nothing in this chain sends a command to a sprayer.");

// ════════════════════════════════════════ 10 Input
s = slide("CONTENT", "Proposed system");
eyebrow(s, "Proposed system · input");
s.addText("The input: one field photo and the crop name", TT());
img(s, ASSET("walk/1_input.png"), M, 1.75, 4.8, 4.8, "Input photo X2-170-0: young sugar beet seedlings with many small weeds on dry soil");
boxCard(s, 5.7, 1.8, 7.03, 1.45, "What the farmer gives", "One top-down RGB photo (phone or field camera) and the crop name, here sugar beet.", C.accent1, 15);
boxCard(s, 5.7, 3.4, 7.03, 1.35, "What the system builds", "The text prompt “weed . sugar beet plant .” for the detector. Nothing else: no labels, no training.", C.accent1, 15);
const link = (label, url) => ({ text: label, options: { hyperlink: { url }, color: C.accent3, underline: { style: "sng" } } });
card(s, 5.7, 4.9, 7.03, 1.65, C.background2, C.accent6);
text(s, [
  { text: "Photos we tested on ", options: { bold: true, color: C.accent1 } },
  { text: cite("data_sugarbeets"), options: { bold: true, color: C.accent1, breakLine: true } },
  { text: "sugarbeetsAndweeds, 120 photos with official crop and weed boxes: ", options: {} },
  link("kaggle.com/datasets/wangyongkun/sugarbeetsandweeds", "https://www.kaggle.com/datasets/wangyongkun/sugarbeetsandweeds"),
  { text: ". 30 for development, 90 held out and run once. Labels are used only to score.", options: {} },
], 5.92, 5.02, 6.6, 1.45, { fontSize: 14 });
notes(s, "Amit", "This is exactly what goes in: one ordinary photo, here development photo X2-170-0, young sugar beet with many small weeds, and the crop name. From the crop name the system builds the detector prompt. No labels and no training. The photos come from the public sugarbeetsAndweeds set on Kaggle: 120 photos with official boxes, 30 used to develop and 90 kept aside and run only once. The labels are used only to score the result, never by the system.");

// ════════════════════════════════════════ 11 Flow images
s = slide("CONTENT_ALT", "Proposed system");
eyebrow(s, "Proposed system · the photo through each step");
s.addText("Five steps on the same photo: the models alone cannot tell weed from beet", TT());
const steps = [
  ["walk/1_input.png", "1 Photo + crop name", "the input"],
  ["walk/2_boxes.png", "2 Grounding DINO", "one box over the whole photo, “sugar beet plant” 0.58"],
  ["walk/3_masks.png", "3 SAM 2", "one mask for the whole field: no weed found"],
  ["walk/4_verdicts.png", "4 Plant rules", "red weed · green crop · yellow unsure"],
  ["walk/5_map.png", "5 Safety gate", "marked patches only, crop removed"],
];
steps.forEach(([f, h, b], i) => {
  const x = M + i * 2.45;
  img(s, ASSET(f), x, 1.85, 2.3, 2.3, h);
  text(s, h, x, 4.25, 2.3, 0.4, { fontSize: 15, bold: true, color: C.text1 });
  text(s, b, x, 4.65, 2.3, 0.9, { fontSize: 13 });
  if (i < 4) arrow(s, x + 2.31, 3.0, x + 2.44, 3.0, { color: HEX.orange, width: 2 });
});
card(s, M, 5.65, CW, 0.85, C.background1, C.accent2);
text(s, "Steps 2–3 show the gap: the detector boxes the whole photo as crop, so text labels alone mark no weed. Step 4, our rules, finds them.", M + 0.25, 5.72, CW - 0.5, 0.75, { fontSize: 15, valign: "middle" });
notes(s, "Amit", "Left to right on the same photo. Grounding DINO draws one box over the entire photo and calls it 'sugar beet plant' with 0.58: the label is useless here. SAM 2 then masks the whole field. So Grounded SAM alone would mark nothing, or everything. Step 4 is our plant rules, judging every green patch: red weed, green crop, yellow unsure. Step 5 is what the gate allows to be marked: the red patches minus every crop pixel. This is a real run, not a mock-up.");

// ════════════════════════════════════════ 12 Input vs output
s = slide("CONTENT", "Proposed system");
eyebrow(s, "Proposed system · input vs output");
s.addText("Input vs output, checked against the official labels", TT());
[["walk/1_input.png", "Input photo"], ["walk/4_verdicts.png", "Output: red marked, green protected"], ["walk/6_truth.png", "Official labels: red = weed, green = beet"]]
  .forEach(([f, cap], i) => {
    const x = M + i * 4.1;
    img(s, ASSET(f), x, 1.7, 3.95, 3.95, cap);
    text(s, cap, x, 5.7, 3.95, 0.4, { fontSize: 14, bold: i === 1, color: i === 1 ? C.accent2 : C.text2 });
  });
text(s, [
  { text: "31 of 36 weeds marked (76.8%)", options: { bold: true, color: C.accent2 } },
  { text: " · 0 of 3 beets touched · 98.2% of the photo left unmarked", options: { bold: true, color: C.text1 } },
], M, 6.15, CW, 0.4, { fontSize: 17 });
notes(s, "Amit", "Left: what went in. Middle: what comes out, red patches are marked as likely weeds, green is protected crop. Right: the official labels, which the system never saw. Against them: 31 of 36 weeds marked, none of the 3 beets touched, and 98.2% of the photo is not marked at all. This is one development photo; the averages over 90 unseen photos come in the results.");

// ════════════════════════════════════════ 13 Decision logic + maths
s = slide("CONTENT_ALT", "Proposed system");
eyebrow(s, "Proposed system · decision logic and mathematical model");
s.addText("The whole decision in four formulas", TT());
const eqs = [
  ["eq_veg.png", 2.9, "Plants: excess green ExG = 2G − R − B, Otsu threshold per photo " + cite("woebbecke1995color") + "; patches = connected components"],
  ["eq_rules.png", 2.44, "Plant rules f(P), first match wins: crop if ≥ 30% inside a crop mask or on the row; if the photo has crop masks, weed if < ¼ of the median crop plant, else unsure; with no crop masks, off the row = weed"],
  ["eq_gate.png", 3.43, "Gate: mark mask i only if its label names a weed, not the crop, score ≥ 0.70, quality ≥ 0.85, size ≤ 50%; whole map ≤ 85%"],
  ["eq_metrics.png", 11.13, "Metrics: crop wrongly marked = crop ∩ marked / crop; weed recall = weed ∩ marked / weed (pixels, pooled)"],
];
eqs.forEach(([f, ar, cap], i) => {
  const x = M + (i % 2) * 6.15, y = 1.75 + Math.floor(i / 2) * 2.45;
  card(s, x, y, 5.95, 2.3, C.background1, C.accent6);
  const bw = 5.6, bh = 1.45;
  const w = Math.min(bw, bh * ar), h = w / ar;
  img(s, ASSET(f), x + 0.175 + (bw - w) / 2, y + 0.12 + (bh - h) / 2, w, h, cap);
  text(s, cap, x + 0.2, y + 1.62, 5.55, 0.65, { fontSize: 12 });
});
note(s, "Escalation agent (optional): odds product of each source's measured accuracy; “weed” needs P ≥ 0.85, so one source alone never decides.", 6.62);
notes(s, "Amit", "Go fast here: one sentence per box. One: plant pixels are found by the excess-green index with an automatic Otsu threshold. Two: each green patch gets a verdict by four ordered rules. Three: the gate is a single AND of simple checks. Four: the metrics are pooled pixel ratios, crop wrongly marked and weed recall. Only if asked, derive one: e.g. the agent's worked example, Clef 0.70 and Qwen 0.80 both saying weed: odds 2.33 x 4 = 9.33, P = 0.90, above 0.85, so weed; one source alone tops out at 0.80. Report Chapter 5 has every symbol.");

// ════════════════════════════════════════ 14 GUI 1
pres.addSection({ title: "Implementation" });
s = slide("CONTENT", "Implementation");
eyebrow(s, "Implementation · the app (real run)");
s.addText("The app on a real run: settings, warning, numbers, map", TT());
img(s, ASSET("gui_sidebar.png"), M, 1.68, 4.85 * 480 / 1072, 4.85, "App sidebar: Mock Mode off, Crop Context Sugar Beet, prompt, detector threshold, nozzle buffer, System 2 and agent switches");
img(s, ASSET("gui_main.png"), M + 2.32, 1.68, 4.4 * 1840 / 1632, 4.4, "App main area in real mode on photo X2-170-0: REAL banner, crop warning, metrics, original photo and marked map");
const gx = M + 2.32 + 4.4 * 1840 / 1632 + 0.3, gw = W - M - gx;
[
  ["1", "Controls", "Mock off = real models; crop = Sugar Beet; detector threshold; nozzle buffer; optional agent."],
  ["2", "Honesty banners", "REAL OUTPUT label; a warning when no plant matched the chosen crop: check before using the map."],
  ["3", "Numbers", "1.8% of the field marked, 47 weed patches, a buffer of 10 px around each patch."],
  ["4", "Before and after", "Photo and marked patches side by side; every plant's verdict on request."],
].forEach(([n, h, b], i) => {
  const y = 1.72 + i * 1.22;
  badge(s, gx, y, n, C.accent1, 0.42);
  text(s, h, gx + 0.55, y - 0.02, gw - 0.55, 0.4, { fontSize: 15, bold: true, color: C.text1 });
  text(s, b, gx + 0.55, y + 0.36, gw - 0.55, 0.85, { fontSize: 13 });
});
note(s, "Streamlit app (app/app.py), real Grounding DINO + SAM 2 on an RTX 5050 laptop, 7 Dec 2026, photo X2-170-0.", 6.62);
notes(s, "Sahil", "Screenshot of a real run, not mock mode. In the sidebar the farmer or demonstrator sets real mode and the crop. On top, a REAL OUTPUT banner, and here also a yellow warning: no plant was recognised as sugar beet, because the detector boxed the whole photo. The app tells the farmer to check before using the map; it does not hide its uncertainty. The numbers: 1.8% of the field is marked, 47 weed patches. The app's 'saved' figure includes the 10-pixel buffer, which is why it differs from the 98.2% on the previous slide.");

// ════════════════════════════════════════ 15 GUI 2 farmer-facing
s = slide("CONTENT_ALT", "Implementation");
eyebrow(s, "Implementation · what the farmer sees");
s.addText("Every plant explained, advice in the farmer's language", TT());
img(s, ASSET("gui_verdicts.png"), M, 1.68, 4.75 * 1680 / 1800, 4.75, "Every-plant view: red = marked weed, green = protected crop, yellow = left alone");
const fx = M + 4.75 * 1680 / 1800 + 0.3;
img(s, ASSET("gui_farmer_marathi.png"), fx, 1.68, W - M - fx, (W - M - fx) * 1040 / 2000, "System 2 status 'no statutory evidence, zero chemicals prescribed', advisory notice and the farmer summary in Marathi, plus the GeoJSON download");
text(s, [
  { text: "Red", options: { bold: true, color: "C0392B" } }, { text: " marked weed · " },
  { text: "green", options: { bold: true, color: C.accent1 } }, { text: " protected crop · " },
  { text: "yellow", options: { bold: true, color: "B7950B" } }, { text: " left alone. Sugar beet has no ICAR row, so System 2 prescribes nothing and says so; the Marathi summary repeats the warning." },
], fx, 1.68 + (W - M - fx) * 1040 / 2000 + 0.2, W - M - fx, 1.2, { fontSize: 14 });
notes(s, "Sahil", "Left: the 'show every plant' view, the farmer sees every verdict, red marked, green protected, yellow left alone. Right: System 2. For sugar beet the ICAR bulletin has no herbicide row, so the system prescribes nothing and says 'no statutory evidence'; it never invents a dose. Below, the summary in Marathi (also Hindi and English), written by Qwen from the result, with the warning repeated and the safety sentence fixed in code. The GeoJSON button exports the marked patches for a map tool.");

// ════════════════════════════════════════ 16 Results headline
pres.addSection({ title: "Results" });
s = slide("CONTENT", "Results");
eyebrow(s, "Results · 90 held-out photos, run once");
s.addText("Plant rules find 77.9% of weed pixels, wrongly marking 8.8% of crop", TT());
s.addChart(pres.charts.BAR, [
  { name: "Grounded SAM (gate 0.35)", labels: ["Weed pixels found %", "Crop wrongly marked %"], values: [1.8, 65.5] },
  { name: "AgriAgent plant rules", labels: ["Weed pixels found %", "Crop wrongly marked %"], values: [77.9, 8.8] },
], {
  x: M, y: 1.75, w: 7.2, h: 4.75, barDir: "col", barGrouping: "clustered", chartColors: ["9AA59D", HEX.orange],
  showValue: true, dataLabelPosition: "outEnd", dataLabelFontSize: 14, dataLabelColor: HEX.text, dataLabelFormatCode: "0.0",
  catAxisLabelColor: HEX.text, catAxisLabelFontSize: 14, valAxisLabelColor: HEX.text, valAxisLabelFontSize: 11, valAxisMaxVal: 100, valAxisMinVal: 0,
  valGridLine: { color: HEX.grid, size: 0.5 }, catGridLine: { style: "none" }, showLegend: true, legendPos: "b", legendFontSize: 13, legendColor: HEX.text,
  showTitle: false, ...chartText,
});
stat(s, 8.2, 1.85, 4.5, "177 / 215", "weeds hit (95% CI 76.7–86.8%) vs 3 / 215 for Grounded SAM (0.5–4.0%)");
stat(s, 8.2, 3.5, 4.5, "0.6 s", "per photo on a laptop GPU, no training, no model calls", C.accent1);
text(s, "Cost: 104 of 363 beets touched, mostly edge specks. Dev set 71.5% / 4.6%: no sign of overfitting. The deployed 0.70 gate on labels alone marks nothing (scores never exceed 0.68).", 8.2, 5.1, 4.5, 1.45, { fontSize: 13.5 });
note(s, "Crop wrongly marked = “crop sprayed %” in the report. Sources: docs/results/holdout_plant_rules_v3_20261018.md, baseline_v2_20261018.md.", 6.62);
notes(s, "Chaitanya", "The headline, on 90 photos the system had never seen, run once on 18 October with the rules frozen. Grounded SAM alone, at its best setting, finds 1.8% of weed pixels while marking 65% of the crop. Our plant rules find 77.9% of weed pixels and wrongly mark 8.8% of crop pixels. 177 of 215 weeds hit; the confidence intervals do not overlap. Honest cost: 104 of 363 beets have at least one pixel marked, mostly edge specks. If asked about only 120 photos: we trained nothing, so all 120 are test data, and the 90 held-out photos were used once.");

// ════════════════════════════════════════ 17 Quarter-median sweep
s = slide("CONTENT_ALT", "Results");
eyebrow(s, "Results · why one quarter of the median?");
s.addText("We swept the ¼-median rule: recall never moves, only crop damage grows", TT());
const factors = ["0 (off)", "0.10", "0.15", "0.20", "0.25", "0.33", "0.50", "0.75", "1.0", "1.5"];
const chartOpt = (title, color, min, max) => ({
  lineSize: 2.5, lineDataSymbol: "circle", lineDataSymbolSize: 7, chartColors: [color],
  showTitle: true, title, titleFontSize: 14, titleColor: HEX.text,
  catAxisLabelColor: HEX.text, catAxisLabelFontSize: 11, valAxisLabelColor: HEX.text, valAxisLabelFontSize: 11,
  valAxisMinVal: min, valAxisMaxVal: max, valGridLine: { color: HEX.grid, size: 0.5 }, catGridLine: { style: "none" },
  showLegend: false, showCatAxisTitle: true, catAxisTitle: "factor × median crop plant (held-out, 90 photos)", catAxisTitleFontSize: 11, catAxisTitleColor: HEX.text, ...chartText,
});
s.addChart(pres.charts.LINE, [{ name: "Weed recall %", labels: factors, values: [76.25, 77.93, 77.93, 77.93, 77.93, 77.93, 77.93, 77.93, 77.93, 77.93] }],
  { x: M, y: 1.75, w: 6.0, h: 3.0, ...chartOpt("Weed recall %: flat from 0.10 to 1.5", HEX.green, 70, 80) });
s.addChart(pres.charts.LINE, [{ name: "Crop wrongly marked %", labels: factors, values: [8.24, 8.38, 8.53, 8.63, 8.84, 8.87, 9.42, 10.22, 10.53, 10.68] }],
  { x: 6.73, y: 1.75, w: 6.0, h: 3.0, ...chartOpt("Crop wrongly marked %: rises with the factor", HEX.orange, 7, 11) });
boxCard(s, M, 4.95, 3.9, 1.55, "Why ¼", "Area ¼ = width ½: a weed less than half as wide as a typical beet in the same photo. Fixed before any test.", C.accent1, 13.5);
boxCard(s, 4.72, 4.95, 3.9, 1.55, "What the sweep shows", "Weeds caught by this rule are tiny, so any factor ≥ 0.10 finds them; bigger factors only add beet pieces.", C.accent2, 13.5);
boxCard(s, 8.83, 4.95, 3.9, 1.55, "Not tuned", "Dev set: identical results for every factor 0.10–0.50. We did not re-pick from held-out data.", C.accent3, 13.5);
note(s, "scripts/experiment_quarter_median.py, 7 Dec 2026; 0.25 reproduces the published headline exactly. docs/results/quarter_median_sweep_20261207.md", 6.62);
notes(s, "Amit", "Prof. Dalvi asked why one quarter. Rule 3 says: a patch off the row, smaller than a quarter of the median beet in the same photo, is a weed. A quarter of the area is half the width, so it means 'clearly smaller'. We fixed it before testing and, after the review, swept it from 0 to 1.5 on the same detections. Left: weed recall is flat at 77.9% from 0.10 to 1.5, because the weeds this rule catches are tiny. Right: crop wrongly marked rises from 8.4% to 10.7% as the factor grows, because bigger factors start catching pieces of beets. So the number only matters for safety, smaller is safer, and 0.25 sits on a flat part. On the development set, 0.10 to 0.50 give identical results, so it was not tuned. If asked 'why not pick 0.10 now?': that would tune on the test set; it is listed as future work, to confirm on new photos.");

// ════════════════════════════════════════ 18 VLM vs Clef comparison
s = slide("CONTENT", "Results");
eyebrow(s, "Results · vision-language models vs Clef vs rules");
s.addText("No model is reliable alone, so models only advise", TT());
s.addChart(pres.charts.BAR, [
  { name: "Beets called crop (of 10)", labels: ["Qwen 3.8 VLM (Groq)", "Qwen 3.8 VLM (Cloudflare)", "Clef Flash", "Row rule (no model)"], values: [9, 5, 8, 7] },
  { name: "Weeds called weed (of 6)", labels: ["Qwen 3.8 VLM (Groq)", "Qwen 3.8 VLM (Cloudflare)", "Clef Flash", "Row rule (no model)"], values: [3, 3, 2, 4] },
], {
  x: M, y: 1.75, w: 7.0, h: 4.25, barDir: "bar", barGrouping: "clustered", chartColors: [HEX.green, HEX.orange],
  showValue: true, dataLabelPosition: "outEnd", dataLabelFontSize: 13, dataLabelColor: HEX.text,
  catAxisLabelColor: HEX.text, catAxisLabelFontSize: 13, valAxisLabelColor: HEX.text, valAxisLabelFontSize: 11, valAxisMinVal: 0, valAxisMaxVal: 10, valAxisMajorUnit: 2,
  valGridLine: { color: HEX.grid, size: 0.5 }, catGridLine: { style: "none" }, showLegend: true, legendPos: "b", legendFontSize: 13, legendColor: HEX.text,
  catAxisOrientation: "maxMin", showTitle: true, title: "16 labelled plant patches from sugar beet photos, one call each", titleFontSize: 14, titleColor: HEX.text, ...chartText,
});
text(s, "Correct of 16: Qwen (Groq) 12 · Clef 10 · row rule 11 · Qwen (Cloudflare) 8", M, 6.1, 7.0, 0.4, { fontSize: 13.5, bold: true, color: C.text1 });
boxCard(s, 7.95, 1.8, 4.78, 2.35, "Interpretation", "Best single source: 12 of 16, and it still calls a beet a weed. The same Qwen model scores 12 on Groq and 8 on Cloudflare, so trust must be measured per provider. This agrees with Nasir et al. " + cite("nasir2026vlmweed") + ".", C.accent2, 13.5);
boxCard(s, 7.95, 4.3, 4.78, 2.2, "Escalation agent (RQ2)", "Reviewed 50 withheld plants in the beet photos: 0 called weed, 13 crop, 37 unsure. Safe (never approved a beet) but adds no weeds; kept off by default.", C.accent3, 13.5);
notes(s, "Amit", "We cut 16 labelled plant patches from sugar beet photos (10 beets, 6 weeds) and gave them to each source. Green bars: beets correctly called crop, orange: weeds correctly called weed. The Qwen 3.8 vision-language model on Groq is best with 12 of 16; Clef Flash 10; our plain row rule, with no model at all, 11. The same Qwen model on Cloudflare only 8, and it called 5 of 10 beets weeds: the provider matters. Interpretation: no source is reliable enough to mark alone, which is exactly why our agent needs two sources to agree with P at least 0.85, and why in practice it never called a weed. Safe, not effective. These are beet-only counts; the report's 16/20 etc. include 4 cotton weed patches.");

// ════════════════════════════════════════ 19 Conclusion + future scope
pres.addSection({ title: "Conclusion" });
s = slide("DARK", "Conclusion");
s.addText("CONCLUSION AND FUTURE SCOPE", { x: M, y: 0.45, w: CW, h: 0.4, fontSize: 14, bold: true, charSpacing: 2, color: "9FC7A5", margin: 0, isTextBox: true });
s.addText("Zero-shot labels cannot judge weeds; a transparent, gated flow recovers most of it, and the farmer stays in charge", { x: M, y: 0.9, w: CW, h: 1.15, fontFace: "Cambria", fontSize: 24, bold: true, color: C.background1, margin: 0, isTextBox: true });
[["RQ1", "Grounded SAM alone: 1.8% weed recall at 65.5% crop marked (held-out)."],
 ["RQ2", "VLM escalation: never approved a beet, but added no weeds. Safe, not effective."],
 ["RQ3", "Plant rules + gate: 77.9% recall at 8.8% crop, 0.6 s per photo, no training."],
 ["Limit", "When the detector misses the crop, the off-row rule can mark a whole beet (F1)."]]
  .forEach(([id, t], i) => {
    s.addText(id, { x: M, y: 2.3 + i * 0.72, w: 1.0, h: 0.6, fontSize: 18, bold: true, color: i === 3 ? "F2A57A" : "9FC7A5", margin: 0, isTextBox: true });
    s.addText(t, { x: M + 1.05, y: 2.3 + i * 0.72, w: 6.1, h: 0.65, fontSize: 15, color: "DDE6DE", margin: 0, isTextBox: true });
  });
s.addText([
  { text: "Future scope", options: { bold: true, color: "F2A57A", breakLine: true } },
  { text: "Like-for-like weed IoU on PhenoBench " + cite("weyler2024phenobench"), options: { bullet: true, breakLine: true } },
  { text: "Species-aware features (BioCLIP " + cite("stevens2024bioclip") + ") under the same gate", options: { bullet: true, breakLine: true } },
  { text: "Safer defaults (smaller ¼ factor, size-limited off-row rule) on new photos", options: { bullet: true, breakLine: true } },
  { text: "A few labelled photos per field " + cite("singh2025fewshot"), options: { bullet: true, breakLine: true } },
  { text: "Field trial with an agronomist; GPS-tagged maps for a knapsack sprayer", options: { bullet: true } },
], { x: 7.75, y: 2.3, w: 4.98, h: 3.3, fontSize: 14.5, color: "DDE6DE", margin: 0, valign: "top", isTextBox: true, paraSpaceAfter: 5 });
s.addText("A research prototype and a helper eye: it marks and explains; the farmer decides. Every number is reproducible from the repository.", { x: M, y: 5.9, w: CW, h: 0.7, fontSize: 15, italic: true, color: "BFD0C2", margin: 0, isTextBox: true });
notes(s, "Chaitanya", "Three answers. RQ1: text-prompted zero-shot labels cannot separate weed from beet. RQ2: escalating to vision-language models is safe but finds no extra weeds. RQ3: plain rules plus one gate recover 77.9% of weed pixels at 8.8% crop, in 0.6 s, with no training. Main limitation, said before you find it: when the detector misses the crop, the off-row rule can mark a whole beet. Future scope on the right. Close: it is a helper eye, the farmer decides. Then: thank you; we will now show the conference paper, and we welcome your questions.");

// ════════════════════════════════════════ 20 References
pres.addSection({ title: "References" });
s = slide("CONTENT", "References");
s.addText("References (IEEE)", TT());
const lens = order.map((k) => REFS[k].length + 40);
const total = lens.reduce((a, b) => a + b, 0);
let half = 1, acc = lens[0];
while (half < order.length - 1 && acc + lens[half] / 2 < total / 2) { acc += lens[half]; half++; }
[order.slice(0, half), order.slice(half)].forEach((col, ci) => {
  s.addText(col.map((k, i) => ({
    text: `[${order.indexOf(k) + 1}] ${REFS[k]}`,
    options: { breakLine: i < col.length - 1, paraSpaceAfter: 3 },
  })), { x: M + ci * 6.15, y: 1.45, w: 5.95, h: 5.5, fontSize: 8.5, color: C.text2, valign: "top", margin: 0, isTextBox: true, objectName: "references" });
});
notes(s, "Sahil", "References in IEEE style, numbered by first citation in this deck. The report has the full list of 51 references with its own numbering.");

(async () => {
  await pres.writeFile({ fileName: OUT });
  if (process.env.PPTX_SKILL_SCRIPTS) {
    const { applyTheme } = require(path.join(process.env.PPTX_SKILL_SCRIPTS, "apply_theme.js"));
    await applyTheme(OUT, THEME);
  } else {
    console.warn("PPTX_SKILL_SCRIPTS not set: theme colours not applied");
  }
  fs.writeFileSync(path.join(__dirname, "fyp_assets", "speaker_notes.json"), JSON.stringify(NOTES, null, 1) + "\n");
  console.log(OUT, "| slides:", pres.slides.length, "| references:", order.length);
})();
