import os
import tempfile
from pathlib import Path

import streamlit as st
from PIL import Image

from gradcam import explain_image_with_gradcam, find_last_conv_layer
from predict import load_model_and_classes, predict_single_image
from utils import get_disease_info, load_json

st.set_page_config(
    page_title="Tomato Leaf Disease Diagnosis",
    page_icon=":tomato:",
    layout="wide",
)

APP_DIR = Path(__file__).resolve().parent
PROJECT_DIR = APP_DIR.parent

MODEL_PATH = PROJECT_DIR / "model" / "tomato7_final_model.keras"
CLASS_NAMES_PATH = PROJECT_DIR / "model" / "class_names.json"
TREATMENTS_PATH = PROJECT_DIR / "knowledge_base" / "tomato_treatments.json"


@st.cache_resource
def load_resources():
    model, classes = load_model_and_classes(str(MODEL_PATH), str(CLASS_NAMES_PATH))
    last_conv_layer = find_last_conv_layer(model)
    treatment_db = load_json(str(TREATMENTS_PATH))
    return model, classes, last_conv_layer, treatment_db


def inject_styles() -> None:
    st.markdown(
        """
        <style>
            .stApp {
                background:
                    radial-gradient(circle at top left, rgba(255, 214, 165, 0.22), transparent 30%),
                    radial-gradient(circle at top right, rgba(150, 203, 180, 0.18), transparent 24%),
                    linear-gradient(180deg, #fffaf3 0%, #f8f8f2 100%);
                color: #183028;
            }

            .main .block-container {
                max-width: 1180px;
                padding-top: 1.6rem;
                padding-bottom: 2.5rem;
            }

            h1, h2, h3 {
                color: #163128;
                letter-spacing: -0.02em;
            }

            .hero-card {
                border-radius: 24px;
                padding: 1.5rem 1.5rem 1.35rem;
                border: 1px solid rgba(22, 49, 40, 0.08);
                background: linear-gradient(135deg, rgba(255, 248, 239, 0.96), rgba(241, 248, 243, 0.96));
                box-shadow: 0 12px 32px rgba(30, 54, 44, 0.06);
                margin-bottom: 1rem;
            }

            .eyebrow {
                color: #b8612d;
                font-size: 0.8rem;
                font-weight: 700;
                text-transform: uppercase;
                letter-spacing: 0.08em;
                margin-bottom: 0.35rem;
            }

            .hero-title {
                font-size: 2.15rem;
                font-weight: 800;
                margin: 0;
                line-height: 1.06;
            }

            .hero-text {
                color: #52675e;
                margin-top: 0.7rem;
                font-size: 0.98rem;
                line-height: 1.65;
            }

            .metric-card {
                background: rgba(255, 255, 255, 0.88);
                border: 1px solid rgba(22, 49, 40, 0.08);
                border-radius: 20px;
                padding: 1rem 1.05rem;
                min-height: 108px;
                box-shadow: 0 10px 24px rgba(29, 55, 44, 0.05);
            }

            .metric-label {
                color: #687b73;
                font-size: 0.8rem;
                text-transform: uppercase;
                letter-spacing: 0.08em;
                font-weight: 700;
                margin-bottom: 0.4rem;
            }

            .metric-value {
                color: #163128;
                font-size: 1.45rem;
                font-weight: 800;
                line-height: 1.1;
                margin-bottom: 0.28rem;
            }

            .metric-note {
                color: #597066;
                font-size: 0.92rem;
                line-height: 1.55;
            }

            .panel-title {
                font-size: 1.28rem;
                font-weight: 800;
                color: #183229;
                margin-bottom: 0.8rem;
            }

            .section-block {
                background: rgba(255, 255, 255, 0.84);
                border: 1px solid rgba(22, 49, 40, 0.08);
                border-radius: 24px;
                padding: 1.2rem 1.2rem 1rem;
                box-shadow: 0 12px 28px rgba(29, 55, 44, 0.05);
            }

            [data-testid="stVerticalBlockBorderWrapper"] {
                background: rgba(255, 255, 255, 0.84);
                border: 1px solid rgba(22, 49, 40, 0.08);
                border-radius: 24px;
                box-shadow: 0 12px 28px rgba(29, 55, 44, 0.05);
                padding: 0.35rem;
            }

            .confidence-label {
                display: inline-block;
                padding: 0.4rem 0.78rem;
                border-radius: 999px;
                font-size: 0.88rem;
                font-weight: 700;
                margin-bottom: 0.7rem;
                border: 1px solid rgba(0, 0, 0, 0.05);
            }

            .confidence-strong {
                background: rgba(72, 177, 128, 0.16);
                color: #1f6a45;
            }

            .confidence-medium {
                background: rgba(245, 190, 74, 0.18);
                color: #865811;
            }

            .confidence-low {
                background: rgba(232, 120, 87, 0.16);
                color: #9b3f2d;
            }

            .prediction-row {
                margin-bottom: 0.85rem;
            }

            .prediction-head {
                display: flex;
                justify-content: space-between;
                gap: 0.75rem;
                margin-bottom: 0.28rem;
                font-size: 0.95rem;
                color: #28453b;
            }

            .prediction-name {
                font-weight: 700;
            }

            .prediction-track {
                width: 100%;
                height: 10px;
                border-radius: 999px;
                background: rgba(34, 72, 57, 0.10);
                overflow: hidden;
            }

            .prediction-fill {
                height: 100%;
                border-radius: 999px;
                background: linear-gradient(90deg, #d66b3d 0%, #ebb05a 45%, #52a57a 100%);
            }

            .bullet-list {
                margin: 0.4rem 0 0;
                padding-left: 1.1rem;
                color: #325247;
                line-height: 1.68;
            }

            .bullet-list li {
                margin-bottom: 0.34rem;
            }

            .source-pill {
                display: inline-block;
                margin: 0.2rem 0.35rem 0 0;
                padding: 0.38rem 0.72rem;
                border-radius: 999px;
                background: rgba(28, 78, 60, 0.09);
                color: #274b3d;
                font-size: 0.86rem;
                font-weight: 600;
            }

            [data-testid="stFileUploader"] {
                background: rgba(255, 255, 255, 0.78);
                border: 1px dashed rgba(39, 89, 71, 0.26);
                border-radius: 22px;
                padding: 0.35rem;
            }

            .stProgress > div > div > div > div {
                background: linear-gradient(90deg, #d66b3d 0%, #efb256 45%, #4ba174 100%);
            }

            [data-testid="stImage"] img {
                border-radius: 18px;
            }
        </style>
        """,
        unsafe_allow_html=True,
    )


def format_label(raw_label: str) -> str:
    return raw_label.replace("Tomato_", "").replace("_", " ").strip()


def format_percent(value: float) -> str:
    return f"{value * 100:.1f}%"


def get_confidence_state(confidence: float) -> tuple[str, str]:
    if confidence >= 0.85:
        return "High confidence", "confidence-strong"
    if confidence >= 0.6:
        return "Moderate confidence", "confidence-medium"
    return "Low confidence", "confidence-low"


def render_metric_card(label: str, value: str, note: str) -> None:
    st.markdown(
        f"""
        <div class="metric-card">
            <div class="metric-label">{label}</div>
            <div class="metric-value">{value}</div>
            <div class="metric-note">{note}</div>
        </div>
        """,
        unsafe_allow_html=True,
    )


def render_prediction_bar(label: str, probability: float) -> None:
    width = max(probability * 100, 4)
    st.markdown(
        f"""
        <div class="prediction-row">
            <div class="prediction-head">
                <span class="prediction-name">{label}</span>
                <span>{format_percent(probability)}</span>
            </div>
            <div class="prediction-track">
                <div class="prediction-fill" style="width: {width:.1f}%;"></div>
            </div>
        </div>
        """,
        unsafe_allow_html=True,
    )


def render_bullet_block(title: str, items: list[str]) -> None:
    if not items:
        return

    bullets = "".join(f"<li>{item}</li>" for item in items)
    st.markdown(
        f"""
        <div class="metric-label" style="margin-top: 1rem; margin-bottom: 0.25rem;">{title}</div>
        <ul class="bullet-list">{bullets}</ul>
        """,
        unsafe_allow_html=True,
    )


def render_sources(sources: list[str]) -> None:
    if not sources:
        return

    pills = "".join(f'<span class="source-pill">{src}</span>' for src in sources)
    st.markdown(
        f"""
        <div class="metric-label" style="margin-top: 1rem; margin-bottom: 0.3rem;">Sources</div>
        <div>{pills}</div>
        """,
        unsafe_allow_html=True,
    )


inject_styles()

st.markdown(
    """
    <div class="hero-card">
        <div class="eyebrow">AI Visual Diagnosis</div>
        <h1 class="hero-title">Tomato Leaf Disease Diagnosis</h1>
        <p class="hero-text">
            Upload a tomato leaf image to get prediction confidence, Grad-CAM attention,
            and treatment guidance in a cleaner layout.
        </p>
    </div>
    """,
    unsafe_allow_html=True,
)

uploaded_file = st.file_uploader(
    "Upload a tomato leaf image",
    type=["jpg", "jpeg", "png"],
    help="Supported formats: JPG, JPEG, PNG",
)

if uploaded_file is None:
    st.info("Upload an image to display the prediction dashboard.")
else:
    with tempfile.NamedTemporaryFile(delete=False, suffix=".jpg") as tmp_file:
        tmp_file.write(uploaded_file.read())
        temp_img_path = tmp_file.name

    try:
        with st.spinner("Analyzing image and generating Grad-CAM..."):
            model, classes, last_conv_layer, treatment_db = load_resources()
            original_preview = Image.open(temp_img_path).convert("RGB").copy()

            prediction_result = predict_single_image(
                img_path=temp_img_path,
                model=model,
                classes=classes,
                top_k=3,
            )

            gradcam_result = explain_image_with_gradcam(
                img_path=temp_img_path,
                model=model,
                classes=classes,
                last_conv_layer=last_conv_layer,
                img_array=prediction_result["img_array"],
                raw_probabilities=prediction_result["raw_probabilities"],
                pred_idx=prediction_result["predicted_index"],
                pred_class_name=prediction_result["predicted_class_name"],
                confidence=prediction_result["prediction_confidence"],
                show_plot=False,
            )

            disease_info = get_disease_info(
                prediction_result["predicted_class_name"],
                treatment_db,
            )

        display_name = disease_info.get(
            "display_name",
            format_label(prediction_result["predicted_class_name"]),
        )
        confidence = prediction_result["prediction_confidence"]
        confidence_label, confidence_class = get_confidence_state(confidence)
        analysis = gradcam_result["explanation"]["analysis"]

        metric_col1, metric_col2, metric_col3 = st.columns(3)
        with metric_col1:
            render_metric_card(
                "Primary Diagnosis",
                display_name,
                "Top predicted class from the uploaded tomato leaf image.",
            )
        with metric_col2:
            render_metric_card(
                "Model Confidence",
                format_percent(confidence),
                f"{confidence_label} based on the model output score.",
            )
        with metric_col3:
            render_metric_card(
                "Visual Focus",
                analysis["location_label"].replace("the ", "").capitalize(),
                "Region where Grad-CAM found the strongest evidence.",
            )

        left_col, right_col = st.columns([1.02, 0.98], gap="large")

        with left_col:
            left_prediction = st.container(border=True)
            left_treatment = st.container(border=True)

            with left_prediction:
                st.markdown('<div class="panel-title">Prediction Overview</div>', unsafe_allow_html=True)
                st.markdown(
                    f'<div class="confidence-label {confidence_class}">{confidence_label} | {format_percent(confidence)}</div>',
                    unsafe_allow_html=True,
                )
                st.progress(min(max(confidence, 0.0), 1.0))
                st.markdown(
                    f"""
                    <div style="margin-top: 1rem;">
                        <div class="metric-label">Detected class</div>
                        <div class="metric-value" style="font-size: 1.8rem;">{display_name}</div>
                        <div class="metric-note">{gradcam_result["explanation"]["static_text"]}</div>
                    </div>
                    <div class="metric-label" style="margin-top: 1.2rem; margin-bottom: 0.65rem;">Top predictions</div>
                    """,
                    unsafe_allow_html=True,
                )
                for item in prediction_result["top_predictions"]:
                    if item["class_name"] == prediction_result["predicted_class_name"]:
                        item_label = display_name
                    else:
                        item_label = format_label(item["class_name"])
                    render_prediction_bar(item_label, item["probability"])

            st.markdown('<div style="height: 1rem;"></div>', unsafe_allow_html=True)

            with left_treatment:
                st.markdown('<div class="panel-title">Treatment Recommendation</div>', unsafe_allow_html=True)
                st.markdown(
                    f"""
                    <div class="metric-label">Cause</div>
                    <div class="metric-note">{disease_info.get("cause", "N/A")}</div>
                    <div class="metric-label" style="margin-top: 1rem;">Summary</div>
                    <div class="metric-note">{disease_info.get("summary", "N/A")}</div>
                    """,
                    unsafe_allow_html=True,
                )
                render_bullet_block("Recommended actions", disease_info.get("recommended_action", []))
                render_bullet_block("Notes", disease_info.get("notes", []))
                render_sources(disease_info.get("source_summary", []))

        with right_col:
            right_visual = st.container(border=True)

            with right_visual:
                st.markdown('<div class="panel-title">Image and Grad-CAM View</div>', unsafe_allow_html=True)

                image_col1, image_col2 = st.columns(2, gap="medium")
                with image_col1:
                    st.image(
                        original_preview,
                        caption="Original leaf image",
                        use_container_width=True,
                    )
                with image_col2:
                    st.image(
                        gradcam_result["overlay_image"],
                        caption="Grad-CAM overlay",
                        use_container_width=True,
                    )

                st.markdown(
                    '<div class="metric-label" style="margin-top: 1rem; margin-bottom: 0.55rem;">Attention heatmap</div>',
                    unsafe_allow_html=True,
                )
                st.image(
                    gradcam_result["heatmap_image"],
                    caption="Grad-CAM heatmap",
                    use_container_width=True,
                )
                st.markdown(
                    f"""
                    <div style="margin-top: 0.45rem;">
                        <div class="metric-label">Explanation</div>
                        <div class="metric-note">{gradcam_result["explanation"]["dynamic_text"]}</div>
                    </div>
                    """,
                    unsafe_allow_html=True,
                )

                focus_col1, focus_col2 = st.columns(2)
                with focus_col1:
                    render_metric_card(
                        "Evidence strength",
                        analysis["strength_label"].capitalize(),
                        f"Detected {analysis['spread_label']} across the leaf.",
                    )
                with focus_col2:
                    render_metric_card(
                        "Highlighted regions",
                        str(analysis["num_regions"]),
                        f"Grad-CAM focus pattern: {analysis['focus_label']}.",
                    )

    finally:
        if os.path.exists(temp_img_path):
            os.remove(temp_img_path)
