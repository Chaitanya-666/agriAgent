"""Build the AICCoNS 2027 paper inside the conference's own Springer CCIS Word template.

Template: splnproc2510.docm from https://aiccons.com (MicrosoftWordProceedingsTemplateZIP.zip), kept in
docs/paper/template/. The macros are removed and the file is saved as .docx, as Springer requires.
Every style used is the template's own: papertitle, author, address, abstract, keywords, heading1,
heading2, p1a, Normal, bulletitem, equation, image, figurecaption, tablecaption, acknowlegments,
referenceitem.

Run from the repository root:  python3 docs/paper/build_paper.py
Needs pandoc (LaTeX equations -> Word OMML) and LibreOffice (PDF).
"""

import re
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent
TEMPLATE = ROOT / "template" / "splnproc2510.docm"
OUT = ROOT / "Shinde_SafetyGatedZeroShotSpotSpraying.docx"
FIG = ROOT / "figures"
TEXT_W = 6918  # dxa: A4 width 11906 minus 2 x 2494 margins (12.2 cm)
EMU_PER_DXA = 635
PANDOC = (
    shutil.which("pandoc")
    or subprocess.run(
        [
            "uv",
            "run",
            "--quiet",
            "--with",
            "pypandoc-binary",
            "python",
            "-c",
            "import pypandoc; print(pypandoc.get_pandoc_path())",
        ],
        capture_output=True,
        text=True,
        check=True,
    ).stdout.strip()
)

# ----------------------------------------------------------------------------- references (Springer style)
REFS = {
    "gerhards": "Gerhards, R., Andújar Sanchez, D., Hamouz, P., Peteinatos, G.G., Christensen, S., Fernandez-Quintanilla, C.: Advances in site-specific weed management in agriculture—A review. Weed Research **62**(2), 123–133 (2022). https://doi.org/10.1111/wre.12526",
    "partel": "Partel, V., Kakarla, S.C., Ampatzidis, Y.: Development and evaluation of a low-cost and smart technology for precision weed management utilizing artificial intelligence. Computers and Electronics in Agriculture **157**, 339–350 (2019). https://doi.org/10.1016/j.compag.2018.12.048",
    "slaughter": "Slaughter, D., Giles, D., Downey, D.: Autonomous robotic weed control systems: A review. Computers and Electronics in Agriculture **61**(1), 63–78 (2008). https://doi.org/10.1016/j.compag.2007.05.008",
    "milioto": "Milioto, A., Lottes, P., Stachniss, C.: Real-time semantic segmentation of crop and weed for precision agriculture robots leveraging background knowledge in CNNs. In: 2018 IEEE International Conference on Robotics and Automation (ICRA), pp. 2229–2235. IEEE (2018). https://doi.org/10.1109/ICRA.2018.8460962",
    "lottes": "Lottes, P., Behley, J., Milioto, A., Stachniss, C.: Fully convolutional networks with sequential information for robust crop and weed detection in precision farming. IEEE Robotics and Automation Letters **3**(4), 2870–2877 (2018). https://doi.org/10.1109/LRA.2018.2846289",
    "weyler23": "Weyler, J., Läbe, T., Magistri, F., Behley, J., Stachniss, C.: Towards domain generalization in crop and weed segmentation for precision farming robots. IEEE Robotics and Automation Letters **8**(6), 3310–3317 (2023). https://doi.org/10.1109/LRA.2023.3262417",
    "olsen": "Olsen, A., et al.: DeepWeeds: A multiclass weed species image dataset for deep learning. Scientific Reports **9**, 2058 (2019). https://doi.org/10.1038/s41598-018-38343-3",
    "rahman": "Rahman, A., Lu, Y., Wang, H.: Performance evaluation of deep learning object detectors for weed detection for cotton. Smart Agricultural Technology **3**, 100126 (2023). https://doi.org/10.1016/j.atech.2022.100126",
    "dang": "Dang, F., Chen, D., Lu, Y., Li, Z.: YOLOWeeds: A novel benchmark of YOLO object detectors for multi-class weed detection in cotton production systems. Computers and Electronics in Agriculture **205**, 107655 (2023). https://doi.org/10.1016/j.compag.2023.107655",
    "liu": "Liu, S., et al.: Grounding DINO: Marrying DINO with grounded pre-training for open-set object detection. In: Computer Vision – ECCV 2024. LNCS, pp. 38–55. Springer, Cham (2025). https://doi.org/10.1007/978-3-031-72970-6_3",
    "kirillov": "Kirillov, A., et al.: Segment anything. In: 2023 IEEE/CVF International Conference on Computer Vision (ICCV), pp. 3992–4003. IEEE (2023). https://doi.org/10.1109/ICCV51070.2023.00371",
    "ravi": "Ravi, N., et al.: SAM 2: Segment anything in images and videos. In: International Conference on Learning Representations (ICLR) (2025). https://arxiv.org/abs/2408.00714",
    "ren": "Ren, T., et al.: Grounded SAM: Assembling open-world models for diverse visual tasks. arXiv:2401.14159 (2024). https://arxiv.org/abs/2401.14159",
    "chong": "Chong, Y.L., Nunes, L., Magistri, F., Zhong, X., Behley, J., Stachniss, C.: Zero-shot semantic segmentation for robots in agriculture. In: 2025 IEEE/RSJ International Conference on Intelligent Robots and Systems (IROS), pp. 5432–5439. IEEE (2025). https://doi.org/10.1109/IROS60139.2025.11246227",
    "stevens": "Stevens, S., et al.: BioCLIP: A vision foundation model for the tree of life. In: 2024 IEEE/CVF Conference on Computer Vision and Pattern Recognition (CVPR), pp. 19412–19424. IEEE (2024). https://doi.org/10.1109/CVPR52733.2024.01836",
    "singh": "Singh, R., Bidese Puhl, R., Dhakal, K., Sornapudi, S.: Few-shot adaptation of Grounding DINO for agricultural domain. arXiv:2504.07252 (2025). https://arxiv.org/abs/2504.07252",
    "belissent": "Belissent, N., Peña, J.M., Mesías-Ruiz, G.A., Shawe-Taylor, J., Pérez-Ortiz, M.: Transfer and zero-shot learning for scalable weed detection and classification in UAV images. Knowledge-Based Systems **292**, 111586 (2024). https://doi.org/10.1016/j.knosys.2024.111586",
    "nasir": "Nasir, M.F., Rehman, M.U., Hussain, I.: Vision-language models for zero-shot weed detection and visual reasoning in UAV-based precision agriculture. Frontiers in Plant Science **16**, 1735096 (2026). https://doi.org/10.3389/fpls.2025.1735096",
    "woebbecke": "Woebbecke, D.M., Meyer, G.E., Von Bargen, K., Mortensen, D.A.: Color indices for weed identification under various soil, residue, and lighting conditions. Transactions of the ASAE **38**(1), 259–269 (1995). https://doi.org/10.13031/2013.27838",
    "hamuda": "Hamuda, E., Glavin, M., Jones, E.: A survey of image processing techniques for plant extraction and segmentation in the field. Computers and Electronics in Agriculture **125**, 184–199 (2016). https://doi.org/10.1016/j.compag.2016.04.024",
    "bah": "Bah, M.D., Hafiane, A., Canals, R.: Deep learning with unsupervised data labeling for weed detection in line crops in UAV images. Remote Sensing **10**(11), 1690 (2018). https://doi.org/10.3390/rs10111690",
    "louargant": "Louargant, M., et al.: Unsupervised classification algorithm for early weed detection in row-crops by combining spatial and spectral information. Remote Sensing **10**(5), 761 (2018). https://doi.org/10.3390/rs10050761",
    "chebrolu": "Chebrolu, N., Lottes, P., Schaefer, A., Winterhalter, W., Burgard, W., Stachniss, C.: Agricultural robot dataset for plant classification, localization and mapping on sugar beet fields. The International Journal of Robotics Research **36**(10), 1045–1052 (2017). https://doi.org/10.1177/0278364917720510",
    "phenobench": "Weyler, J., et al.: PhenoBench: A large dataset and benchmarks for semantic image interpretation in the agricultural domain. IEEE Transactions on Pattern Analysis and Machine Intelligence **46**(12), 9583–9594 (2024). https://doi.org/10.1109/TPAMI.2024.3419548",
    "kuska": "Kuska, M.T., Wahabzada, M., Paulus, S.: AI for crop production – Where can large language models (LLMs) provide substantial value? Computers and Electronics in Agriculture **221**, 108924 (2024). https://doi.org/10.1016/j.compag.2024.108924",
    "li": "Li, H., Wu, H., Li, Q., Zhao, C.: A review on enhancing agricultural intelligence with large language models. Artificial Intelligence in Agriculture **15**(4), 671–685 (2025). https://doi.org/10.1016/j.aiia.2025.05.006",
    "icar": "Choudhury, P.P., Singh, R., Ghosh, D., Sharma, A.R.: Herbicide Use in Indian Agriculture. Information Bulletin No. 22. ICAR–Directorate of Weed Research, Jabalpur, India (2016)",
    "beetdata": "wangyongkun: sugarbeetsandweeds (120 images, 512×512, Pascal VOC boxes). Kaggle dataset (2020). https://www.kaggle.com/datasets/wangyongkun/sugarbeetsandweeds, last accessed 2026/10/17",
    "cottondata": "Rahman, A., Lu, Y., Wang, H.: CottonWeedDet3: A 3-class weed detection dataset for cotton cropping systems. Kaggle dataset (2022). https://www.kaggle.com/datasets/yuzhenlu/cottonweeddet3, last accessed 2026/10/17",
}

# ----------------------------------------------------------------------------- equations (LaTeX -> OMML via pandoc)
EQS = [
    r"\text{ExG}(p)=2G(p)-R(p)-B(p),\qquad V=\{p:\text{ExG}(p)>\tau^{*}\}",
    r"\tau^{*}=\arg\max_{t}\;\omega_0(t)\,\omega_1(t)\,\bigl(\mu_0(t)-\mu_1(t)\bigr)^{2}",
    r"V'=(V\oplus B_r)\ominus B_r,\qquad r=\max\bigl(1,\,\text{round}(0.01\,\max(H,W))\bigr)",
    r"\pi=\frac{\max_y \tilde{h}(y)}{\text{mean}_y \tilde{h}(y)},\qquad \text{onrow}(P)\iff \tilde{h}(c_P)\ge 0.5\max_y \tilde{h}(y)",
    r"f(P)=\begin{cases}\text{crop} & \text{if } o(P)\ge 0.3\\ \text{crop} & \text{else if rows and onrow}(P)\\ \text{weed} & \text{else if } C\neq\emptyset \text{ and } |P|<0.25\,\tilde{m}\\ \text{unsure} & \text{else if } C\neq\emptyset\\ \text{weed} & \text{else if rows and not onrow}(P)\\ \text{unsure} & \text{otherwise}\end{cases}",
    r"g_i=W(\ell_i)\wedge\neg C(\ell_i)\wedge s_i\ge 0.70\wedge q_i\ge 0.85\wedge |M_i|/|\Omega|\le 0.5",
    r"S=\begin{cases}S_0 & |S_0|/|\Omega|\le 0.85\\ \emptyset & \text{otherwise}\end{cases},\qquad S_0=\bigcup_{i:g_i} M_i\;\cup\;(W_r\cap\overline{K})",
    r"r_k=a_k c_k+(1-a_k)(1-c_k),\qquad O=\prod_k \frac{p_k}{1-p_k},\qquad P(\text{weed})=\frac{O}{1+O}",
    r"\text{CS}=100\,\frac{\sum|S\cap G_c|}{\sum|G_c|},\quad \text{WR}=100\,\frac{\sum|S\cap G_w|}{\sum|G_w|},\quad \text{HS}=100\Bigl(1-\frac{\sum|S|}{\sum|\Omega|}\Bigr)",
]

# ----------------------------------------------------------------------------- the paper
TITLE = (
    "When Text Prompts Fail: A Safety-Gated Zero-Shot Vision Pipeline for Crop–Weed Spot Spraying"
)
RUNNING_TITLE = "A Safety-Gated Zero-Shot Pipeline for Crop–Weed Spot Spraying"
AUTHORS = ["Chaitanya Shinde", "Amit Ingle", "Sumant Vetal", "Sahil Chavan", "V. D. Dhore"]
RUNNING_AUTHORS = "C. Shinde et al."
ADDRESS = "Department of Computer Engineering and Information Technology, Veermata Jijabai Technological Institute (VJTI), Matunga, Mumbai 400019, India"
ABSTRACT = (
    "A spot sprayer saves herbicide only if its camera can tell weeds from crop plants, and supervised "
    "detectors that make this decision need labelled images from every new field. We ask whether zero-shot "
    "foundation models can make it with no training at all. We implement the Grounded SAM pipeline "
    "(Grounding DINO with SAM 2) on a laptop GPU and judge it the way a sprayer is judged: the share of crop "
    "sprayed, the share of weeds hit, and the herbicide saved, measured against the official labels of a "
    "public sugar beet dataset. Trusting its text labels, the pipeline sprays 65.5% of the crop while "
    "hitting only 1.8% of the weeds on 90 held-out images, although its masks reach over 93% of the weed "
    "pixels: segmentation is adequate, text-based classification is not. We therefore place a deterministic "
    "safety gate between the models and the nozzle and add four frozen, training-free plant rules based on "
    "crop-mask overlap, planting rows and size relative to the crop in the same image. Evaluated once on the "
    "held-out set, the system sprays 77.9% of the weed pixels and 8.8% of the crop pixels, saves 95.0% of "
    "the herbicide and runs in 0.6 s per image. A bounded escalation agent that consults vision-language "
    "models about withheld plants approved no crop plant but found no additional weeds."
)
KEYWORDS = "Zero-Shot Segmentation, Foundation Models, Vision-Language Models, Weed Detection, Precision Agriculture, Safety Gate"

# Block types: ("h1", text) ("h2", text) ("p", text) (paragraph; first after a heading/float gets p1a)
# ("bullets", [..]) ("eq", n) ("fig", file, width_cm, caption) ("table", caption, widths, rows, aligns)
BODY = [
    ("h1", "Introduction"),
    (
        "p",
        "Broadcast spraying applies herbicide to the whole field although weeds usually grow in patches, so much of the chemical lands on soil and crop [@gerhards]. A spot sprayer opens a nozzle only above a weed. The hardware is no longer the obstacle: low-cost prototypes already switch individual nozzles in real time [@partel]. The obstacle is the decision whether a given plant is a weed or a crop plant [@slaughter]. The two possible errors are not symmetric. A missed weed survives until the next pass, whereas a crop plant classified as a weed receives herbicide and is lost. A useful system must therefore keep the crop off the spray map first and hit as many weeds as possible second.",
    ),
    (
        "p",
        'Supervised networks make this decision well when they are trained on labelled images of the same field [@milioto, @lottes], but their accuracy falls on fields with different soil, light or growth stage [@weyler23], and smallholder farms have no labelled images. Zero-shot foundation models promise to remove the labelling step. Grounding DINO detects objects named in a free-text prompt [@liu], and the Segment Anything models turn a box into an accurate mask [@kirillov, @ravi]; chained together they form Grounded SAM [@ren]. For crop–weed segmentation, Chong et al. argue that text prompts are ill-defined, because "weed" describes where a plant grows rather than what it looks like [@chong]. That argument, however, has not been tested with the metrics that matter to a sprayer.',
    ),
    (
        "p",
        "This paper tests it and asks what must be added to make a zero-shot pipeline usable. We make four contributions:",
    ),
    (
        "bullets",
        [
            "A measurement of Grounded SAM for crop–weed spot spraying against official labels, reported as crop sprayed, weed recall and herbicide saved, on images held out from all design decisions.",
            "A deterministic safety gate, written as plain code, that is the only component allowed to approve a spray zone; every uncertain case is withheld.",
            "Four frozen, training-free plant rules that recover most of the missing weed recall while keeping crop damage low.",
            "An evaluation of a bounded escalation agent that consults vision-language models about withheld plants, together with an analysis of the failure modes of the rules.",
        ],
    ),
    (
        "p",
        "We pose three research questions. RQ1: how well does Grounded SAM separate weeds from crop? RQ2: does escalating withheld plants to vision-language models make the spray map more complete without making it less safe? RQ3: which inexpensive addition reduces crop damage most, and at what cost in missed weeds?",
    ),
    ("h1", "Related Work"),
    ("h2", "Supervised Crop–Weed Recognition"),
    (
        "p",
        "Convolutional networks dominate crop–weed recognition. Milioto et al. segment sugar beet and weeds in real time and add vegetation indices as extra input channels [@milioto]; Lottes et al. exploit image sequences along the crop row [@lottes]. Species classifiers exceed 95% accuracy with sufficient labelled data [@olsen], and benchmarks of trained detectors on cotton weeds report about 80% mAP at an IoU of 0.5 [@rahman, @dang]. All of these require labels from a similar field, and Weyler et al. show that performance degrades under domain shift [@weyler23].",
    ),
    ("h2", "Zero-Shot and Foundation Models in Agriculture"),
    (
        "p",
        "The work closest to ours, Weeds are Weird, combines SAM masks with BioCLIP features [@stevens] and treats weeds as anomalies relative to a crop model, reaching a weed IoU of 12.1% against 62.7% for a supervised network [@chong]. Few-shot adaptation of Grounding DINO improves agricultural detection [@singh], transfer learning outperforms zero-shot classification of UAV weed images [@belissent], and commercial vision-language models reach only 0.15–0.75 accuracy on weed images [@nasir]. Together, these results suggest that foundation models segment plants well but cannot be trusted to name them.",
    ),
    ("h2", "Label-Free Cues and Grounded Advice"),
    (
        "p",
        "Two cues need no labels. Colour indices such as excess green separate vegetation from soil [@woebbecke], usually with an automatic threshold [@hamuda]. Crops are sown in rows, so inter-row vegetation can be labelled as weed automatically [@bah, @louargant]. For advice, reviews of large language models in agriculture stress that recommendations must be grounded in authoritative sources [@kuska, @li]; we therefore take herbicide doses only from the national bulletin [@icar] and restrict the single agent in our system to an advisory role.",
    ),
    ("h1", "Method"),
    ("h2", "Overview"),
    (
        "p",
        "The system has two parts (Fig. 1). System 1 runs locally on a laptop GPU and is deterministic: detection, segmentation, plant rules and the safety gate. System 2 runs in the cloud and only advises: the escalation agent, a vision-language diagnosis of the weed, herbicide advice drawn from the bulletin, and a farmer summary. Only System 1 can place a pixel on the spray map.",
    ),
    (
        "fig",
        "arch.png",
        7.6,
        "Architecture. Green blocks run locally and are deterministic or pretrained; the yellow safety gate is the only component that approves spraying; blue blocks run in the cloud and only advise.",
    ),
    ("h2", "Grounded SAM Baseline"),
    (
        "p",
        'The user supplies an image and the crop name. The prompt names both classes, for example "weed . sugar beet plant .", so that crop plants have a label to fall under. Grounding DINO-tiny returns boxes whose label is every prompt phrase scoring at least 0.25 and whose confidence is the box score, kept if at least 0.35. SAM 2-tiny converts each box into a mask with a predicted quality (IoU) score; when that score is below 0.85, the mask is refined with a corrective point prompt. Under the baseline label policy, a mask is sprayed when its label names the weed and not the crop and its confidence exceeds a floor.',
    ),
    ("h2", "Plant Rules"),
    (
        "p",
        "The detector rarely boxes small weeds, so the rules classify every patch of vegetation, not only detected objects. Vegetation is found with the excess-green index and a per-image Otsu threshold (Eqs. 1–2), where ω and μ are the fractions and mean index values of the pixels below and above a candidate threshold t:",
    ),
    ("eq", 1),
    ("eq", 2),
    (
        "p",
        "Leaves of one plant often separate in the vegetation mask, so small gaps are closed with a square structuring element whose radius is 1% of the longer image side (Eq. 3), and 8-connected components of at least 12 pixels form the patches P. Rows are detected from the smoothed vegetation profile h̃ along each axis; the axis with the higher peakiness π is the row direction, rows count as present when π ≥ 2, and a patch whose centre c_{P} lies where the profile exceeds half its maximum is on the row (Eq. 4):",
    ),
    ("eq", 3),
    ("eq", 4),
    (
        "p",
        "Let C be the union of SAM 2 masks labelled with the crop word (masks covering more than half the image are discarded), o(P) the fraction of a patch inside C, and m̃ the median size of the crop plants in the same image. Each patch is classified by the first rule that applies (Eq. 5): substantial overlap with a crop mask, position on the row, size below a quarter of the median crop plant, and, only when no crop mask exists, position off the row. Everything else is unsure and is never sprayed.",
    ),
    ("eq", 5),
    (
        "p",
        "The size rule calibrates itself to each image, so no pixel threshold is tuned on labels. The rules were developed on the development images and frozen before the held-out evaluation.",
    ),
    ("h2", "Safety Gate"),
    (
        "p",
        "The gate is plain code and the only authority over the nozzle. A detector mask M_{i} with label ℓ_{i}, confidence s_{i} and predicted quality q_{i} is approved only when all conditions in Eq. 6 hold: the label names the weed, it does not name the crop (mixed labels are withheld), the confidence and quality clear their floors, and the mask covers at most half of the image Ω. Weed patches W_{r} from the rules are approved after every crop pixel K (crop masks and crop patches) is removed. If the approved area exceeds 85% of the image, spot spraying is the wrong tool and the whole map is suppressed (Eq. 7). Any exception or missing input results in withholding.",
    ),
    ("eq", 6),
    ("eq", 7),
    (
        "p",
        "The confidence floor of 0.70 was fixed before any measurement and was not lowered afterwards.",
    ),
    ("h2", "Escalation Agent and Grounded Advice"),
    (
        "p",
        "For plants the gate withholds, an optional agent gathers evidence from the cheapest source first: a row rule (no model), the Clef Flash model and then the Qwen 3.8 27B vision-language model shown a crop of the plant, under a budget of 12 cost units per image (costs 0, 1 and 3). Because a model's stated confidence c_{k} is not its accuracy, each answer is weighted by the source's accuracy a_{k}, measured on 20 labelled patches, and the answers are combined as odds under a naive independence assumption (Eq. 8), where p_{k} is r_{k} for a weed answer and 1 − r_{k} for a crop answer:",
    ),
    ("eq", 8),
    (
        "p",
        "A plant is reported as a weed if P(weed) ≥ 0.85 and as crop if P(weed) ≤ 0.15. Because no single source is more than 80% accurate, no single answer can decide. The agent returns advice and a trace; the gate still decides. Separately, the vision-language model names the weed and growth stage, but the herbicide and dose come only from the row of the ICAR–DWR bulletin [@icar] that matches the declared crop and weed, clamped to the bulletin maximum; banned products are rejected, and without a matching row the system reports that no evidence is available.",
    ),
    ("h1", "Experimental Setup"),
    ("h2", "Data and Protocol"),
    (
        "p",
        "We use two public datasets with official annotations. The sugarbeetsandweeds set [@beetdata] contains 120 RGB images of 512 × 512 px with boxes for sugar beet and weeds; the images resemble the Bonn sugar beet recordings [@chebrolu]. We split it once into 30 development images (93 beets, 282 weeds) and 90 held-out images (363 beets, 215 weeds). Eight images from CottonWeedDet3 [@cottondata] (19 weeds) serve as a second crop; cotton itself is not annotated there, so crop damage cannot be measured on it. All boxes were copied unchanged from the published annotation files by a script, after an audit found that an earlier evaluation set in our project repeated template boxes on every image; that set was discarded. Every design decision, including all rule constants, was taken on the development images, and the frozen rules were then run once on the held-out images. Nothing was trained.",
    ),
    ("h2", "Metrics"),
    (
        "p",
        "Because the annotations are boxes, the ground-truth plant pixels are the vegetation pixels (Eq. 1) inside the boxes; a pixel inside both a crop box and a weed box counts as crop. With G_{c} and G_{w} the crop and weed pixels and S the spray map, we report crop sprayed (CS, lower is better), weed recall (WR) and herbicide saved (HS), pooled over all images of a set (Eq. 9). At the plant level, a crop plant is touched if any of its pixels is sprayed, and a weed is hit if at least half of its pixels are sprayed. Ninety-five per cent confidence intervals for plant-level proportions use the Wilson score interval.",
    ),
    ("eq", 9),
    (
        "p",
        "All experiments ran on a laptop with an 8 GB NVIDIA RTX 5050 GPU, using the tiny Grounding DINO and SAM 2 checkpoints through Hugging Face Transformers. Repeating the held-out run reproduced every number exactly.",
    ),
    ("h1", "Results"),
    ("h2", "RQ1: Grounded SAM Separates Plants but Not Classes"),
    (
        "p",
        "Table 1 shows the development results. Spraying every SAM 2 mask, whatever its label, reaches 97.6% of the weed pixels, so the masks cover the weeds. Trusting the labels, however, sprays 70.8% of the crop for 9.0% of the weeds at a confidence floor of 0.35: the detector calls crop plants weeds far more often than it finds weeds. Raising the floor removes both together, and at the deployed floor of 0.70 nothing is sprayed, because no detection on our images scored above 0.68. Subtracting crop-labelled masks reduces crop damage at a floor of 0.50 to 5.3% without restoring recall, while a lower box threshold or 2 × 2 tiling finds more plants but labels them no better, at up to 6.5 times the run time. The bottleneck is classification, not detection.",
    ),
    (
        "table",
        "Development set (30 sugar beet images). CS: crop pixels sprayed; WR: weed recall; HS: herbicide saved (all %).",
        [3018, 900, 900, 900, 1200],
        [
            ["Setting", "CS", "WR", "HS", "s / image"],
            ["Spray every SAM 2 mask", "93.9", "97.6", "39.3", "0.58"],
            ["Label policy, floor 0.35", "70.8", "9.0", "93.0", "0.58"],
            ["Floor 0.35 + crop exclusion", "50.1", "9.0", "94.9", "0.58"],
            ["2 × 2 tiles, floor 0.35", "74.6", "10.1", "–", "3.76"],
            ["Label policy, floor 0.50", "20.5", "6.8", "98.0", "0.58"],
            ["Floor 0.50 + crop exclusion", "5.3", "6.8", "99.3", "0.58"],
            ["Label policy, floor 0.70 (deployed)", "0.0", "0.0", "100", "0.58"],
            ["Plant rules + gate (ours)", "4.6", "71.5", "90.5", "0.6"],
        ],
        ["l", "c", "c", "c", "c"],
    ),
    (
        "p",
        "Fig. 2 illustrates the same behaviour on one development image. The detector returns a single box over the whole image labelled as the crop with confidence 0.58, and SAM 2 converts it into a near-complete mask with a predicted quality of 0.99: an accurate mask of the wrong object. The plant rules discard that mask, protect the patches on the row and mark small off-row patches as weeds; the gate approves 1.8% of the image, which hits 31 of the 36 annotated weeds and touches none of the 3 beets.",
    ),
    (
        "fig",
        "walkthrough.png",
        12.2,
        "One development image through the pipeline: input, detector box, SAM 2 mask, plant-rule verdicts (red weed, green crop) and the gated spray map.",
    ),
    ("h2", "RQ3: Plant Rules and the Gate on Held-Out Images"),
    (
        "p",
        "Table 2 and Fig. 3 give the held-out results, obtained once with the frozen rules. Every label-policy setting lies along the bottom of the trade-off plot: it either sprays much of the crop or almost nothing. The plant rules raise weed recall to 77.9% at 8.8% crop sprayed and save 95.0% of the herbicide. At the plant level, 177 of 215 weeds are hit (82.3%, 95% CI 76.7–86.8%) against 3 of 215 for the label policy at 0.35 (1.4%, CI 0.5–4.0%); the intervals do not overlap. Held-out recall is higher than development recall (71.5%), which gives no sign of overfitting. The cost is that 104 of 363 beets (28.7%) receive at least one sprayed pixel, mostly small specks at leaf edges, against 242 of 363 for the label policy at 0.35.",
    ),
    (
        "table",
        "Held-out set (90 sugar beet images), evaluated once after the rules were frozen.",
        [2618, 800, 800, 800, 950, 950],
        [
            ["Setting", "CS", "WR", "HS", "Beets touched", "Weeds hit"],
            ["Spray every SAM 2 mask", "94.4", "93.2", "60.2", "334/363", "204/215"],
            ["Label policy, floor 0.35", "65.5", "1.8", "85.0", "242/363", "3/215"],
            ["Floor 0.35 + crop exclusion", "41.9", "1.8", "89.6", "216/363", "3/215"],
            ["Label policy, floor 0.50", "22.5", "0.0", "95.5", "49/363", "0/215"],
            ["Floor 0.50 + crop exclusion", "5.5", "0.0", "98.8", "24/363", "0/215"],
            ["Label policy, floor 0.70", "0.0", "0.0", "100", "0/363", "0/215"],
            ["Plant rules + gate (ours)", "8.8", "77.9", "95.0", "104/363", "177/215"],
        ],
        ["l", "c", "c", "c", "c", "c"],
    ),
    (
        "fig",
        "tradeoff_holdout.png",
        8.6,
        "Held-out trade-off between crop pixels sprayed and weed recall. The label-policy settings remain near zero recall; the plant rules move to the high-recall, low-damage region.",
    ),
    ("h2", "RQ2: The Escalation Agent"),
    (
        "p",
        "The evidence sources differ considerably (Table 3). The same Qwen model reached 16 of 20 correct answers through one provider and 12 of 20 through another, so accuracy must be measured for the exact endpoint used; the agent's weights (0.80, 0.70 and 0.65) come from these measurements. On the development set, the agent reviewed 69 plants withheld by the gate (44 crop, 25 weed). It never approved a crop plant, and 13 of its 14 crop verdicts were correct, but it labelled none of the 25 weeds as weeds, leaving the spray map unchanged. Requiring two agreeing sources keeps the agent safe, but the sources' modest accuracy on small weeds, and 14 of 69 calls lost to provider rate limits, prevent it from adding recall: for RQ2 the agent is safe but not effective, and it is disabled by default.",
    ),
    (
        "table",
        "Evidence sources on 20 labelled patches (10 crop, 10 weed) and the agent's verdicts on 69 withheld plants.",
        [3618, 1100, 1100, 1100],
        [
            ["Source / agent outcome", "Correct", "Crop", "Weed"],
            ["Qwen 3.8 27B (provider A)", "16/20", "9/10", "7/10"],
            ["Clef Flash", "14/20", "8/10", "6/10"],
            ["Row rule (no model)", "13/20", "7/10", "6/10"],
            ["Qwen 3.8 27B (provider B)", "12/20", "5/10", "7/10"],
            ["Agent on 44 crop plants: weed / crop / unsure", "", "0 / 13 / 31", ""],
            ["Agent on 25 weeds: weed / crop / unsure", "", "0 / 1 / 24", ""],
        ],
        ["l", "c", "c", "c"],
    ),
    ("h2", "Failure Analysis and Run Time"),
    (
        "p",
        "The rules have one serious failure mode. When the detector finds no crop, the off-row rule is the only one that can call a plant a weed, and a crop plant lying off the estimated row band is then sprayed entirely. Rotating a development image by 90° reproduces this case (Fig. 4). Restricting the off-row rule to patches smaller than the median on-row plant removes most whole-plant errors but also most of the recall: on the development set, limits of 0.25, 1.0 and 1.5 times the median on-row plant give 12.9%, 31.3% and 39.1% weed recall at 0.25%, 0.98% and 1.20% crop sprayed, with 0, 3 and 4 beets mostly sprayed, against 71.5%, 4.55% and 11 without a limit. The off-row rule thus supplies both most of the recall and most of the damage. We kept the frozen rules for the reported results, because no unused held-out data remained to test a modified rule fairly. On the cotton images, weed recall is only 10.4%: the size rule assumes that weeds are smaller than the crop, which does not hold for close-ups in which a single large weed fills the frame.",
    ),
    (
        "fig",
        "verify_rotation_X-10-0.jpg",
        8.4,
        "Failure case. Left: original image, beets untouched. Right: the same image rotated by 90°; the detector returns no crop box and the off-row rule sprays the largest beet (red).",
    ),
    (
        "p",
        "After the models are loaded, System 1 processes an image in 0.56–0.64 s on the RTX 5050 (detection 0.21 s, segmentation 0.27–0.37 s), with a peak GPU memory of about 2.4 GB; the rules and the gate are linear in the number of pixels and add little. The same build ran on a 4 GB RTX 3050 laptop and, more slowly (11–18 s per image), on a CPU.",
    ),
    ("h1", "Discussion and Limitations"),
    (
        "p",
        "The results confirm the concern of Chong et al. [@chong] with sprayer-level measurements: the useful part of a zero-shot pipeline is its segmentation, and classification must come from elsewhere. Simple agronomic knowledge (crop masks, planting rows, relative plant size) recovers most of the recall without training, and a deterministic gate keeps every decision explainable and testable.",
    ),
    (
        "p",
        "The study has clear limits. The ground truth is approximated by vegetation inside boxes rather than pixel-level labels, so our metrics are not directly comparable with the IoU reported for Weeds are Weird; a comparison on pixel-labelled data such as PhenoBench [@phenobench] is future work. Only young sugar beet was tested in depth, and the size rule fails on cotton close-ups. Touching 28.7% of the beets, even mostly at leaf edges, remains too much for deployment. The agent's naive combination assumes independent errors. Finally, the system has not been tested on a sprayer or with field GPS, so it is a research prototype rather than a product.",
    ),
    ("h1", "Conclusion"),
    (
        "p",
        "We measured a zero-shot Grounded SAM pipeline for crop–weed spot spraying with the quantities a sprayer cares about. Its text labels fail (RQ1): on held-out images they spray 65.5% of the crop for 1.8% of the weeds, while the masks themselves are adequate. Escalating uncertain plants to vision-language models is safe but adds no weeds (RQ2). A deterministic safety gate combined with four frozen plant rules reaches 77.9% weed recall at 8.8% crop sprayed and saves 95% of the herbicide, with no training and in 0.6 s per image on a laptop (RQ3). Future work will compare the pipeline with Weeds are Weird on pixel-labelled data, replace text labels with species-aware features [@stevens], add a size-limited safe mode for the off-row rule tested on new held-out data, study few-shot adaptation [@singh], and run a field trial.",
    ),
]

ACK = "The authors thank the Department of Computer Engineering and Information Technology, VJTI, Mumbai, for its support of this work."
DISCLOSURE = "The authors have no competing interests to declare that are relevant to the content of this article."


# ============================================================================= helpers
def runs(text, base=""):
    """**bold**, _italic_ -> w:r runs; base = extra run properties (e.g. font size) for every run."""
    out = []
    for part in re.split(r"(\*\*.+?\*\*|_\{[^}]*\})", text):
        if not part:
            continue
        props = base
        if part.startswith("**") and part.endswith("**"):
            part, props = part[2:-2], "<w:b/>" + base.replace("<w:b/>", "")
        elif part.startswith("_{") and part.endswith("}"):
            part, props = part[2:-1], base + '<w:vertAlign w:val="subscript"/>'
        rpr = f"<w:rPr>{props}</w:rPr>" if props else ""
        out.append(f'<w:r>{rpr}<w:t xml:space="preserve">{escape(part)}</w:t></w:r>')
    return "".join(out)


def para(style, text, extra_ppr=""):
    st = f'<w:pStyle w:val="{style}"/>' if style else ""
    return f"<w:p><w:pPr>{st}{extra_ppr}</w:pPr>{runs(text)}</w:p>"


ORDER = []


def cite(text):
    def rep(m):
        keys = [k.strip().lstrip("@") for k in m.group(1).split(",")]
        nums = []
        for k in keys:
            if k not in REFS:
                raise KeyError(k)
            if k not in ORDER:
                ORDER.append(k)
            nums.append(ORDER.index(k) + 1)
        return "[" + ", ".join(str(n) for n in sorted(nums)) + "]"

    return re.sub(r"\[(@[^\]]+)\]", rep, text)


def omml_equations():
    with tempfile.TemporaryDirectory() as d:
        md = Path(d) / "eq.md"
        md.write_text("\n\n".join(f"$${e}$$" for e in EQS), encoding="utf-8")
        docx = Path(d) / "eq.docx"
        subprocess.run([PANDOC, str(md), "-o", str(docx)], check=True)
        xml = zipfile.ZipFile(docx).read("word/document.xml").decode("utf-8")
    # schema order fixes for pandoc's OMML: m:nor and m:sty are alternatives; m:count precedes m:mcJc
    xml = re.sub(r"<m:nor\s*/>\s*<m:sty [^>]*/>", "<m:nor/>", xml)
    xml = re.sub(r"(<m:mcJc [^>]*/>)\s*(<m:count [^>]*/>)", r"\2\1", xml)
    maths = re.findall(r"<m:oMath>.*?</m:oMath>", xml, flags=re.S)
    assert len(maths) == len(EQS), (len(maths), len(EQS))
    return maths


def equation(math, n):
    return (
        f'<w:p><w:pPr><w:pStyle w:val="equation"/></w:pPr><w:r><w:tab/></w:r>{math}'
        f"<w:r><w:tab/><w:t>({n})</w:t></w:r></w:p>"
    )


IMAGES = []


def figure(fname, width_cm, caption, n):
    from PIL import Image

    w_px, h_px = Image.open(FIG / fname).size
    cx = int(width_cm / 2.54 * 914400)
    cy = int(cx * h_px / w_px)
    rid = f"rIdImg{len(IMAGES) + 1}"
    IMAGES.append((rid, fname))
    pid = 100 + len(IMAGES)
    drawing = (
        f'<w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="{cx}" cy="{cy}"/>'
        f'<wp:docPr id="{pid}" name="Figure {n}"/><wp:cNvGraphicFramePr>'
        f'<a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/>'
        f'</wp:cNvGraphicFramePr><a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">'
        f'<a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
        f'<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:nvPicPr>'
        f'<pic:cNvPr id="{pid}" name="{escape(fname)}"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill>'
        f'<a:blip r:embed="{rid}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr>'
        f'<a:xfrm><a:off x="0" y="0"/><a:ext cx="{cx}" cy="{cy}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/>'
        f"</a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r>"
    )
    img = f'<w:p><w:pPr><w:pStyle w:val="image"/><w:keepNext/></w:pPr>{drawing}</w:p>'
    cap = (
        f'<w:p><w:pPr><w:pStyle w:val="figurecaption"/></w:pPr><w:r><w:rPr><w:b/></w:rPr><w:t xml:space="preserve">Fig. {n}.</w:t></w:r>'
        f"{runs(' ' + caption)}</w:p>"
    )
    return img + cap


def table(caption, widths, rows, aligns, n):
    assert sum(widths) <= TEXT_W, sum(widths)
    cap = (
        f'<w:p><w:pPr><w:pStyle w:val="tablecaption"/><w:keepNext/></w:pPr><w:r><w:rPr><w:b/></w:rPr>'
        f'<w:t xml:space="preserve">Table {n}.</w:t></w:r>{runs(" " + caption)}</w:p>'
    )
    grid = "".join(f'<w:gridCol w:w="{w}"/>' for w in widths)
    trs = []
    for ri, row in enumerate(rows):
        tcs = []
        for ci, (cell, w) in enumerate(zip(row, widths)):
            b = []
            if ri == 0:
                b += [
                    '<w:top w:val="single" w:sz="12" w:space="0" w:color="000000"/>',
                    '<w:bottom w:val="single" w:sz="6" w:space="0" w:color="000000"/>',
                ]
            if ri == len(rows) - 1:
                b.append('<w:bottom w:val="single" w:sz="12" w:space="0" w:color="000000"/>')
            borders = f"<w:tcBorders>{''.join(b)}</w:tcBorders>" if b else ""
            jc = "center" if aligns[ci] == "c" else "left"
            bold = "<w:b/>" if ri == 0 or "(ours)" in row[0] else ""
            rpr = f'<w:rPr>{bold}<w:sz w:val="18"/><w:szCs w:val="18"/></w:rPr>'
            text = runs(cell, bold + '<w:sz w:val="18"/><w:szCs w:val="18"/>')
            keep = "<w:keepNext/>" if ri < len(rows) - 1 else ""
            tcs.append(
                f'<w:tc><w:tcPr><w:tcW w:w="{w}" w:type="dxa"/>{borders}</w:tcPr><w:p><w:pPr>{keep}'
                f'<w:spacing w:before="20" w:after="20"/><w:ind w:firstLine="0"/><w:jc w:val="{jc}"/>'
                f"{rpr}</w:pPr>{text}</w:p></w:tc>"
            )
        trs.append(
            f'<w:tr><w:trPr><w:cantSplit/><w:jc w:val="center"/></w:trPr>{"".join(tcs)}</w:tr>'
        )
    tbl = (
        f'<w:tbl><w:tblPr><w:tblW w:w="{sum(widths)}" w:type="dxa"/><w:jc w:val="center"/><w:tblLayout w:type="fixed"/>'
        f'<w:tblCellMar><w:left w:w="70" w:type="dxa"/><w:right w:w="70" w:type="dxa"/></w:tblCellMar>'
        f'<w:tblLook w:val="0000"/></w:tblPr><w:tblGrid>{grid}</w:tblGrid>{"".join(trs)}</w:tbl>'
    )
    return (
        cap
        + tbl
        + '<w:p><w:pPr><w:spacing w:before="0" w:after="0"/><w:rPr><w:sz w:val="8"/></w:rPr></w:pPr></w:p>'
    )


# ============================================================================= build
def build_body():
    maths = omml_equations()
    xml = [para("papertitle", TITLE)]
    xml.append(
        f'<w:p><w:pPr><w:pStyle w:val="author"/></w:pPr>{runs(", ".join(AUTHORS[:-1]) + ", and " + AUTHORS[-1])}</w:p>'
    )
    xml.append(para("address", ADDRESS))
    xml.append(
        '<w:p><w:pPr><w:pStyle w:val="abstract"/><w:spacing w:after="0"/><w:ind w:firstLine="0"/></w:pPr>'
        f'<w:r><w:rPr><w:b/><w:bCs/></w:rPr><w:t xml:space="preserve">Abstract. </w:t></w:r>{runs(ABSTRACT)}</w:p>'
    )
    xml.append(
        '<w:p><w:pPr><w:pStyle w:val="keywords"/></w:pPr><w:r><w:rPr><w:b/><w:bCs/></w:rPr><w:t>Keywords:</w:t></w:r>'
        f"{runs(' ' + KEYWORDS + '.')}</w:p>"
    )
    first = True
    fig_n = tab_n = 0
    for block in BODY:
        kind = block[0]
        if kind == "h1":
            xml.append(para("heading1", block[1]))
            first = True
        elif kind == "h2":
            xml.append(para("heading2", block[1]))
            first = True
        elif kind == "p":
            xml.append(para("p1a" if first else None, cite(block[1])))
            first = False
        elif kind == "bullets":
            xml += [para("bulletitem", cite(b)) for b in block[1]]
            first = True
        elif kind == "eq":
            xml.append(equation(maths[block[1] - 1], block[1]))
            first = True
        elif kind == "fig":
            fig_n += 1
            xml.append(figure(block[1], block[2], cite(block[3]), fig_n))
            first = True
        elif kind == "table":
            tab_n += 1
            rows = [[cite(c) for c in r] for r in block[3]]
            xml.append(table(cite(block[1]), block[2], rows, block[4], tab_n))
            first = True
    xml.append(
        f'<w:p><w:pPr><w:pStyle w:val="acknowlegments"/></w:pPr><w:r><w:rPr><w:rStyle w:val="heading3"/></w:rPr>'
        f"<w:t>Acknowledgments.</w:t></w:r>{runs(' ' + ACK)}</w:p>"
    )
    xml.append(
        f'<w:p><w:pPr><w:pStyle w:val="acknowlegments"/></w:pPr><w:r><w:rPr><w:rStyle w:val="heading3"/></w:rPr>'
        f"<w:t>Disclosure of Interests.</w:t></w:r>{runs(' ' + DISCLOSURE)}</w:p>"
    )
    xml.append(
        '<w:p><w:pPr><w:pStyle w:val="heading1"/><w:numPr><w:ilvl w:val="0"/><w:numId w:val="0"/></w:numPr>'
        '<w:ind w:left="567" w:hanging="567"/></w:pPr><w:r><w:t>References</w:t></w:r></w:p>'
    )
    xml += [para("referenceitem", REFS[k]) for k in ORDER]
    return "".join(xml)


def main():
    work = Path(tempfile.mkdtemp())
    zipfile.ZipFile(TEMPLATE).extractall(work)
    doc = (work / "word/document.xml").read_text(encoding="utf-8")
    head, rest = doc.split("<w:body>", 1)
    sect = re.search(r"<w:sectPr[ >].*?</w:sectPr>", rest, flags=re.S).group(0)
    body = build_body()
    (work / "word/document.xml").write_text(
        f"{head}<w:body>{body}{sect}</w:body></w:document>", encoding="utf-8"
    )

    # drop macros, the custom ribbon and the sample chart: Springer accepts .docx only
    for p in ("word/vbaProject.bin", "word/vbaData.xml", "word/_rels/vbaProject.bin.rels"):
        (work / p).unlink(missing_ok=True)
    shutil.rmtree(work / "customUI", ignore_errors=True)
    shutil.rmtree(work / "word/charts", ignore_errors=True)
    rels = (work / "_rels/.rels").read_text(encoding="utf-8")
    (work / "_rels/.rels").write_text(
        re.sub(r"<Relationship [^>]*customUI[^>]*/>", "", rels), encoding="utf-8"
    )
    drels = (work / "word/_rels/document.xml.rels").read_text(encoding="utf-8")
    drels = re.sub(
        r"\s*<Relationship [^>]*(vbaProject|charts/chart1|springer.com/lncs)[^>]*/>", "", drels
    )
    (work / "word/media").mkdir(exist_ok=True)
    for rid, fname in IMAGES:
        shutil.copy(FIG / fname, work / "word/media" / fname)
        drels = drels.replace(
            "</Relationships>",
            f'<Relationship Id="{rid}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/{fname}"/></Relationships>',
        )
    (work / "word/_rels/document.xml.rels").write_text(drels, encoding="utf-8")
    ct = (work / "[Content_Types].xml").read_text(encoding="utf-8")
    ct = ct.replace(
        "application/vnd.ms-word.document.macroEnabled.main+xml",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml",
    )
    ct = re.sub(
        r'\s*<Default Extension="bin"[^>]*/>|\s*<Default Extension="ICO"[^>]*/>|\s*<Override PartName="/word/(vbaData|charts/chart1)\.xml"[^>]*/>',
        "",
        ct,
    )
    ct = ct.replace('ContentType="image/.png"', 'ContentType="image/png"')
    ct = ct.replace(
        '<Default Extension="xml"',
        '<Default Extension="jpg" ContentType="image/jpeg"/><Default Extension="xml"',
    )
    (work / "[Content_Types].xml").write_text(ct, encoding="utf-8")

    # running heads: even pages authors, odd pages short title
    for hf, old, new in (
        ("header1.xml", "F. Author and S. Author", RUNNING_AUTHORS),
        ("header2.xml", "Contribution Title (shortened if too long)", RUNNING_TITLE),
    ):
        p = work / "word" / hf
        s = p.read_text(encoding="utf-8")
        assert old in s, hf
        p.write_text(s.replace(old, new), encoding="utf-8")
    core = work / "docProps/core.xml"
    s = core.read_text(encoding="utf-8")
    s = re.sub(r"<dc:title>.*?</dc:title>|<dc:title/>", f"<dc:title>{escape(TITLE)}</dc:title>", s)
    s = re.sub(
        r"<dc:creator>.*?</dc:creator>", f"<dc:creator>{escape(', '.join(AUTHORS))}</dc:creator>", s
    )
    s = re.sub(
        r"<cp:lastModifiedBy>.*?</cp:lastModifiedBy>",
        f"<cp:lastModifiedBy>{escape(AUTHORS[0])}</cp:lastModifiedBy>",
        s,
    )
    core.write_text(s, encoding="utf-8")

    OUT.unlink(missing_ok=True)
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
        ct_path = work / "[Content_Types].xml"
        z.write(ct_path, "[Content_Types].xml")
        for f in sorted(work.rglob("*")):
            if f.is_file() and f != ct_path:
                z.write(f, f.relative_to(work).as_posix())
    shutil.rmtree(work)
    print("wrote", OUT, "| references:", len(ORDER), "| unused:", sorted(set(REFS) - set(ORDER)))


if __name__ == "__main__":
    main()
