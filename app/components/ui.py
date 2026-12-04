"""
app/components/ui.py
Streamlit UI presentation components for AgriAgent dashboard.
Renders KPI metric cards, two-column visualizers, and System 2 statutory prescription reports.
"""

import json
import os
from typing import Any, Dict, Optional, Tuple
from PIL import Image

from src.agronomy.providers import reasoning_provider
from src.agronomy.farmer_summary import LANGUAGES, farmer_summary
from src.evaluation.crop_protection import vegetation_mask
from src.vision.visualization import verdict_view
from src.workflow import crop_pixels, default_prompt

try:
    import streamlit as st
except ImportError:
    st = None

CROP_OPTIONS = ["Cotton", "Sugar Beet", "Wheat", "Rice"]

# Opt-in demo preset for the live presentation: start in real mode on the sugar beet photos.
# Without it the app keeps the documented defaults (Mock Mode on, Crop Context = Cotton).
DEMO_ENV_VAR = "AGRIAGENT_DEMO"
DEMO_QUERY_PARAM = "demo"
DEMO_CROP = "Sugar Beet"
_TRUTHY = {"1", "true", "yes", "on"}


def demo_preset_active() -> bool:
    """True when AGRIAGENT_DEMO=1 is set or the page was opened with ?demo=1.

    It only changes the starting values of two sidebar controls; both can still be changed.
    """
    if os.environ.get(DEMO_ENV_VAR, "").strip().lower() in _TRUTHY:
        return True
    if st is None:
        return False
    try:
        value = st.query_params.get(DEMO_QUERY_PARAM)
    except Exception:  # no script run context (plain import, tests with a mocked st)
        return False
    return isinstance(value, str) and value.strip().lower() in _TRUTHY


def render_header() -> None:
    """Render main application banner and architecture description."""
    if st is None:
        return
    st.title("AgriAgent: Dual-Brain Multi-Agent Precision Agriculture (VJTI FYP)")
    st.caption(
        "Autonomous Edge Perception (System 1 Grounding DINO + SAM 2 Reflex) & "
        "Statutory Deliberative Agronomy (System 2 ICAR / CIBRC RAG)"
    )


def render_sidebar() -> Tuple[bool, str, str, float, int, bool]:
    """
    Render pipeline configuration controls in the sidebar.

    Returns:
        (mock_mode, crop, prompt, confidence_threshold, nozzle_buffer, force_system2)
    """
    if st is None:
        return True, "Cotton", default_prompt("Cotton"), 0.3, 10, False

    demo = demo_preset_active()

    st.sidebar.header("Execution Controls")
    if demo:
        st.sidebar.caption(
            f"Demo preset on ({DEMO_ENV_VAR}=1 or ?{DEMO_QUERY_PARAM}=1): starts with Mock Mode "
            f"off and Crop Context = {DEMO_CROP}. Both can still be changed below."
        )

    # Explicit toggle: Mock Mode (Fast Laptop Demo) vs Live Model Inference
    mock_mode = st.sidebar.checkbox(
        "Mock Mode (Fast Laptop Demo)",
        value=not demo,
        help="Use deterministic edge reflex models (<40 ms) without requiring GPU weights or API keys.",
    )

    if mock_mode:
        st.sidebar.info(
            "Running in Mock Reflex Mode: Deterministic synthetic inference active.",
            icon=":material/science:",
        )
    else:
        st.sidebar.warning(
            "Live Model Inference Selected: Requires CUDA GPU (SAM 2 / Grounding DINO) "
            "or active API keys for hosted providers.",
            icon=":material/memory:",
        )

    st.sidebar.divider()
    st.sidebar.subheader("Agronomic Parameters")

    crop = st.sidebar.selectbox(
        "Crop Context",
        options=CROP_OPTIONS,
        index=CROP_OPTIONS.index(DEMO_CROP) if demo else 0,
        help="Target crop used for statutory CIBRC dosage validation and species triage.",
    )

    text_prompt = st.sidebar.text_input(
        "Zero-Shot Detection Prompt",
        value=default_prompt(crop),
        key=f"prompt_{crop}",  # a new crop resets the box to that crop's default prompt
        help="Natural language prompt provided to Grounding DINO zero-shot detector.",
    )

    confidence_threshold = st.sidebar.slider(
        "Detection Confidence Threshold",
        min_value=0.1,
        max_value=0.9,
        value=0.3,
        step=0.05,
        help=(
            "Hides weaker boxes on screen and raises the spray gate to the same value. "
            "The gate never sprays below 0.70, so values under 0.70 only change the drawing."
        ),
    )

    nozzle_buffer = st.sidebar.slider(
        "Spray Nozzle Buffer (pixels)",
        min_value=5,
        max_value=30,
        value=10,
        step=1,
        format="%d px",
        help="Expansion margin applied to segmented weed masks to prevent crop drift.",
    )

    force_system2 = st.sidebar.checkbox(
        "Force System 2 Statutory Consultation",
        value=False,
        help="Trigger statutory ICAR/CIBRC herbicide retrieval and dosage verification regardless of confidence.",
    )

    return mock_mode, crop, text_prompt, confidence_threshold, nozzle_buffer, force_system2


def render_agent_toggle(mock_mode: bool) -> bool:
    """Escalation agent on or off; off by default (one model call per reviewed plant, slower)."""
    if st is None or mock_mode:
        return False
    return st.sidebar.checkbox(
        "Review unsure plants with the escalation agent",
        value=False,
        help=(
            "Asks the row rule, Clef Flash and the Qwen model about each withheld plant. Adds "
            "about 10 s per plant. In our tests it never turned an unsure plant into a weed."
        ),
    )


def render_crop_warning(final_state: Dict[str, Any], crop: str) -> None:
    """F18: no plant matched the declared crop, so the plant rules had no crop example."""
    if st is None:
        return
    spray = final_state.get("spray_map") or {}
    if spray.get("crop_examples") == 0:
        st.warning(
            f"No plant in this photo was recognised as {crop}. Check the Crop Context setting: "
            "with the wrong crop, whole crop plants off the main row can be marked as weeds."
        )


def render_mode_badge(mock_mode: bool) -> None:
    """Say on every result screen whether the numbers come from real models (T4.3, #10, #12)."""
    if st is None:
        return
    if mock_mode:
        st.warning(
            "MOCK OUTPUT: these boxes, masks and the diagnosis are synthetic test data at fixed "
            "positions. They do not look at your image and must not be used for spraying.",
            icon=":material/warning:",
        )
    else:
        st.success(
            "REAL OUTPUT: Grounding DINO and SAM 2 ran on this image.",
            icon=":material/check_circle:",
        )


def render_kpi_cards(kpis: Dict[str, Any]) -> None:
    """Render high-contrast dynamic KPI metric cards directly from spray_map."""
    if st is None:
        return

    st.subheader("Field Agronomic Metrics (Direct Pipeline Telemetry)")

    col1, col2, col3, col4 = st.columns(4)

    with col1:
        st.metric(
            label="Weed Infestation Area",
            value=f"{kpis.get('infestation_percentage', 0.0):.1f}%",
            help="Total field surface area covered by verified weed foliage.",
        )

    with col2:
        st.metric(
            label="Chemical Volume Saved",
            value=f"{kpis.get('chemical_savings_percentage', 100.0):.1f}%",
            delta="Saved vs Broadcast",
            delta_color="normal",
            help="Active herbicide volume preserved by spot-spraying compared to uniform broadcast.",
        )

    with col3:
        st.metric(
            label="Target Weed Clusters",
            value=str(kpis.get("weed_count", 0)),
            help="Number of discrete botanical weed instances segmented by SAM 2.",
        )

    with col4:
        st.metric(
            label="Spray Margin Buffer",
            value=f"{kpis.get('buffer_pixels', 10)} px",
            help="Physical nozzle safety expansion radius.",
        )


def render_visualizations(original_image: Image.Image, annotated_image: Image.Image) -> None:
    """Render original sensor stream alongside precision spray overlay in two columns."""
    if st is None:
        return

    col_left, col_right = st.columns(2)
    with col_left:
        st.subheader("Original Field Sensor Stream")
        st.image(original_image, width="stretch")

    with col_right:
        st.subheader("Detections (boxes) and approved spray zones (colour)")
        st.image(annotated_image, width="stretch")


def plant_verdict_image(
    image: Image.Image, final_state: Dict[str, Any]
) -> Tuple[Image.Image, Dict[str, int]]:
    """F28: every green pixel coloured by the decision: sprayed, protected as crop, or left alone."""
    import numpy as np

    shape = (image.size[1], image.size[0])
    payload = getattr((final_state.get("artifacts") or {}).get("spray_map"), "payload", None) or {}
    sprayed = np.asarray(payload.get("composite_mask", np.zeros(shape, dtype=bool)), dtype=bool)
    crop = payload.get("protected_crop_mask")
    if crop is None:
        # Without the plant rules (mock mode) the crop is what the detector labelled as crop.
        crop = crop_pixels(final_state.get("masks", []), final_state.get("text_prompt"), shape)
    vegetation = vegetation_mask(np.asarray(image.convert("RGB")))
    return verdict_view(image, sprayed, np.asarray(crop, dtype=bool), vegetation)


def render_verdict_view(image: Image.Image, final_state: Dict[str, Any]) -> None:
    """Optional view of what happened to every plant, for explaining a result (F28)."""
    if st is None:
        return
    if not st.checkbox(
        "Show every plant and what the system decided",
        value=False,
        key="show_verdicts",
        help="Red: sprayed. Green: protected as crop. Yellow: green but left alone (unsure, too "
        "small, or withheld by the safety gate).",
    ):
        return
    view, counts = plant_verdict_image(image, final_state)
    total = max(1, sum(counts.values()))
    st.image(view, width="stretch")
    st.caption(
        f"Red, sprayed: {100 * counts['sprayed'] / total:.1f}% of plant pixels · "
        f"Green, protected as crop: {100 * counts['crop'] / total:.1f}% · "
        f"Yellow, left alone: {100 * counts['unsure'] / total:.1f}%. "
        "Plant pixels are found by colour (excess green), so soil and shadows are not counted."
    )


def render_prescription_report(
    prescription: Optional[Dict[str, Any]],
    vlm_reasoning: Optional[str] = None,
    mock_mode: bool = False,
) -> None:
    """
    Render System 2 deliberative agronomy prescription report with statutory citations,
    active ingredients, dosage ceilings, and toxicity badges.
    """
    if st is None:
        return

    st.divider()
    st.subheader("System 2: Statutory Agronomic Reasoning & Prescription (ICAR / CIBRC)")

    if not prescription:
        st.info(
            "System 1 Fast Reflex Triage accepted detections without requiring deliberative escalation. "
            "Enable 'Force System 2 Statutory Consultation' in the sidebar to review verified chemical prescriptions."
        )
        return

    status = prescription.get("status", "ok")

    if status == "ok" and mock_mode:
        # A mock diagnosis must never look like an approval (#10).
        st.warning(
            "Status: MOCK DIAGNOSIS. The herbicide row below is a real ICAR table entry, but it was "
            "selected for a synthetic diagnosis. Not a recommendation."
        )
    elif status == "ok":
        st.success("Status: ICAR table entry found for the declared crop (advisory only)")
    elif status == "unapproved_chemical_flagged":
        st.error("Status: BANNED OR UNAPPROVED CHEMICAL INTERCEPTED")
    elif status == "no_knowledge_found":
        st.warning("Status: NO STATUTORY EVIDENCE FOUND — ZERO CHEMICALS PRESCRIBED")
    else:
        st.info(f"Status: {status.upper()}")

    # Display VLM visual reasoning if available
    if vlm_reasoning:
        with st.expander("Visual Diagnostic Reasoning (VLM Critic)", expanded=False):
            st.write(vlm_reasoning)

    # Display statutory safety warning banner if dosage was clamped or banned chemical intercepted
    warning = prescription.get("safety_warning")
    if warning:
        st.warning(f"Statutory Safety Warning: {warning}")

    if status == "ok":
        col1, col2, col3, col4 = st.columns(4)
        with col1:
            st.markdown("**Target Weed:**")
            st.write(prescription.get("target_weed", "Unknown"))
        with col2:
            st.markdown("**Active Ingredient:**")
            st.write(prescription.get("active_ingredient", "N/A"))
        with col3:
            st.markdown("**Approved Formulation:**")
            st.write(prescription.get("formulation", "N/A"))
        with col4:
            band = prescription.get("toxicity_band", "BLUE")
            st.markdown("**CIBRC Toxicity Band:**")
            st.write(f"🏷️ `{band}` Label")

        col5, col6, col7, col8 = st.columns(4)
        with col5:
            dosage = prescription.get("dosage_ai_g_per_ha")
            st.markdown("**Statutory Dosage Rate:**")
            st.write(f"{dosage:.1f} g a.i./ha" if dosage is not None else "N/A")
        with col6:
            water = prescription.get("water_volume_l_per_ha")
            st.markdown("**Water Dilution:**")
            st.write(f"{water:.0f} L/ha" if water is not None else "N/A")
        with col7:
            phi = prescription.get("pre_harvest_interval_days")
            st.markdown("**Pre-Harvest Interval (PHI):**")
            st.write(f"{phi} Days" if phi is not None else "N/A")
        with col8:
            crop_stage = prescription.get("crop_stage", "vegetative")
            st.markdown("**Crop Growth Stage:**")
            st.write(crop_stage.capitalize())

        # Statutory Citations Expander
        citations = prescription.get("citations", [])
        with st.expander(
            f"Regulatory Evidence & Citations ({len(citations)} sources)", expanded=True
        ):
            if citations:
                for idx, cite in enumerate(citations, 1):
                    st.markdown(
                        f"**[{idx}] {cite.get('authority', 'ICAR')} — {cite.get('source', 'Bulletin')}, "
                        f"Page {cite.get('page', 1)}**"
                    )
                    snippet = cite.get("text_snippet", "")
                    if snippet:
                        st.caption(f"> {snippet}")
            else:
                st.write("No direct citations attached.")

    # Statutory Disclaimer
    disclaimer = prescription.get("disclaimer")
    if disclaimer:
        st.caption(f"⚖️ **Statutory Notice:** {disclaimer}")


def render_farmer_summary(final_state: Dict[str, Any], crop: str, mock_mode: bool) -> None:
    """Plain-language summary for a farmer; the model only rewords the pipeline's facts."""
    if st is None:
        return
    st.subheader("Summary for the farmer")
    language = st.selectbox("Language", options=list(LANGUAGES), index=0, key="summary_language")
    provider = None if mock_mode else reasoning_provider()
    summary = farmer_summary(final_state, crop.lower(), mock_mode, str(language), provider)
    st.info(summary["text"])
    if summary["source"] == "model":
        st.caption(
            f"Reworded by {getattr(provider, 'model_name', 'the model')} from the result above."
        )
    else:
        st.caption("Built directly from the result above.")
        if language != "English":
            # F17/F19: say why the text is English instead of looking broken.
            st.warning(
                f"{language} needs real mode; mock mode shows the English template."
                if mock_mode
                else f"The reasoning model did not return a {language} version (no key, no "
                "network or a rate limit), so the English template is shown."
            )

    reviews = (final_state.get("spray_map") or {}).get("escalation") or []
    if reviews:
        with st.expander(
            f"Escalation agent: {len(reviews)} withheld plant(s) reviewed", expanded=False
        ):
            for review in reviews:
                st.markdown(
                    f"**{review['label']}**: {review['verdict']} (P(weed) = {review['p_weed']})"
                )
                for step in review["trace"]:
                    st.caption(
                        f"{step['source']}: {step['verdict']} ({step['confidence']}) · {step['detail']}"
                    )


def render_geojson_download(geojson_data: Dict[str, Any]) -> None:
    """Render download button for precision spray GeoJSON prescription."""
    if st is None:
        return

    st.download_button(
        label="Download Field Prescription (GeoJSON)",
        data=json.dumps(geojson_data, indent=2),
        file_name="agriagent_spray_prescription.geojson",
        mime="application/geo+json",
        on_click="ignore",  # F20: downloading must not rerun the pipeline
        help="Approved weed zones only. Coordinates are placeholders, not GPS (research prototype).",
    )
