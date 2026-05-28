"""
FastAPI backend for Tomato Leaf Disease Diagnosis
Wraps the existing Keras model + Grad-CAM + knowledge base.

Run with:
    pip install fastapi uvicorn python-multipart pillow tensorflow opencv-python
    uvicorn main:app --host 0.0.0.0 --port 8000 --reload

For Android real device access, the phone and PC must be on the same WiFi network.
Use your PC's local IP address in the Flutter app settings.
"""

import base64
import io
import json
import os
import tempfile
from pathlib import Path
from typing import Any, Dict, List, Optional

import cv2
import numpy as np
import uvicorn
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image
from pydantic import BaseModel

# ── Import your existing modules ──────────────────────────────────────────────
# Adjust these paths to match your project structure.
# By default this script lives next to the tomato_leaves_project/ folder.
import sys

SCRIPT_DIR = Path(__file__).resolve().parent
# tomato_leaves_project is next to the backend folder
PROJECT_ROOT = SCRIPT_DIR.parent
APP_DIR = PROJECT_ROOT / "tomato_leaves_project" / "app"
sys.path.insert(0, str(APP_DIR))

from gradcam import explain_image_with_gradcam, find_last_conv_layer
from predict import load_model_and_classes, predict_single_image
from utils import get_disease_info, load_json

# ── Paths ─────────────────────────────────────────────────────────────────────
MODEL_PATH = PROJECT_ROOT / "tomato_leaves_project" / "model" / "tomato7_final_model.keras"
CLASS_NAMES_PATH = PROJECT_ROOT / "tomato_leaves_project" / "model" / "class_names.json"
TREATMENTS_PATH = PROJECT_ROOT / "tomato_leaves_project" / "knowledge_base" / "tomato_treatments.json"

# ── Display name maps ─────────────────────────────────────────────────────────
EN_NAMES = {
    "Tomato_Bacterial_spot": "Bacterial Spot",
    "Tomato_Early_blight": "Early Blight",
    "Tomato_Late_blight": "Late Blight",
    "Tomato_Leaf_Mold": "Leaf Mold",
    "Tomato_Septoria_leaf_spot": "Septoria Leaf Spot",
    "Tomato__Target_Spot": "Target Spot",
    "Tomato_healthy": "Healthy",
}

TR_NAMES = {
    "Tomato_Bacterial_spot": "Bakteriyel Leke",
    "Tomato_Early_blight": "Erken Yanıklık",
    "Tomato_Late_blight": "Geç Yanıklık",
    "Tomato_Leaf_Mold": "Yaprak Küfü",
    "Tomato_Septoria_leaf_spot": "Septoria Yaprak Lekesi",
    "Tomato__Target_Spot": "Hedef Lekesi",
    "Tomato_healthy": "Sağlıklı",
}

# ── App setup ─────────────────────────────────────────────────────────────────
app = FastAPI(
    title="Tomato Leaf Disease API",
    description="Diagnose tomato leaf diseases with Grad-CAM explanations",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Lazy model loading ────────────────────────────────────────────────────────
_model = None
_classes = None
_last_conv_layer = None
_treatment_db = None


def get_resources():
    global _model, _classes, _last_conv_layer, _treatment_db
    if _model is None:
        print("Loading model...")
        _model, _classes = load_model_and_classes(
            str(MODEL_PATH), str(CLASS_NAMES_PATH)
        )
        _last_conv_layer = find_last_conv_layer(_model)
        _treatment_db = load_json(str(TREATMENTS_PATH))
        print("Model loaded successfully.")
    return _model, _classes, _last_conv_layer, _treatment_db


# ── Response models ───────────────────────────────────────────────────────────
class TopPrediction(BaseModel):
    class_name: str
    display_name: str
    probability: float


class GradCamAnalysis(BaseModel):
    active_ratio: float
    num_regions: int
    location_label: str
    strength_label: str
    spread_label: str
    focus_label: str


class GradCamExplanation(BaseModel):
    static_text: str
    dynamic_text: str
    analysis: GradCamAnalysis


class DiseaseInfo(BaseModel):
    display_name: str
    type: str
    cause: str
    summary: str
    recommended_action: List[str]
    notes: List[str]
    source_summary: List[str]


class PredictResponse(BaseModel):
    predicted_class: str
    display_name: str
    confidence: float
    top_predictions: List[TopPrediction]
    explanation: GradCamExplanation
    disease_info: DiseaseInfo
    overlay_image_base64: Optional[str] = None
    heatmap_image_base64: Optional[str] = None
    low_confidence_warning: Optional[str] = None


# ── Helpers ───────────────────────────────────────────────────────────────────
def numpy_to_base64(img_array: np.ndarray) -> str:
    """Convert an RGB numpy array (H×W×3) to a base64-encoded JPEG string."""
    img_bgr = cv2.cvtColor(img_array, cv2.COLOR_RGB2BGR)
    _, buffer = cv2.imencode(".jpg", img_bgr, [cv2.IMWRITE_JPEG_QUALITY, 88])
    return base64.b64encode(buffer).decode("utf-8")



# ── OOD Detection & Preprocessing ────────────────────────────────────────────

def check_is_leaf_image(img_bgr):
    """
    Check if image likely contains a tomato leaf.
    Returns (is_valid, reason).
    Uses green color ratio in HSV space.
    """
    img_hsv = cv2.cvtColor(img_bgr, cv2.COLOR_BGR2HSV)
    lower_green  = np.array([20, 20, 20])
    upper_green  = np.array([100, 255, 255])
    mask = cv2.inRange(img_hsv, lower_green, upper_green)
    total_pixels = img_bgr.shape[0] * img_bgr.shape[1]
    green_ratio  = cv2.countNonZero(mask) / total_pixels
    if green_ratio < 0.08:
        return False, f"Image does not appear to contain a plant leaf (green ratio: {green_ratio:.1%}). Please upload a clear photo of a tomato leaf."
    return True, "ok"


def check_model_confidence(probabilities):
    """
    Use Shannon entropy to detect OOD images.
    High entropy + low top confidence = likely not a tomato leaf.
    """
    probs = np.clip(probabilities, 1e-10, 1.0)
    entropy = -float(np.sum(probs * np.log(probs)))
    max_entropy = float(np.log(len(probs)))
    normalized_entropy = entropy / max_entropy if max_entropy > 0 else 0.0
    top_conf = float(np.max(probabilities))
    if normalized_entropy > 0.85 and top_conf < 0.40:
        return False, "Model cannot confidently identify a tomato leaf disease in this image. Please use a clearer photo of a tomato leaf."
    return True, "ok"


def remove_background(img_bgr):
    """
    Isolate the leaf by masking non-green pixels → white background.
    Matches PlantVillage training conditions.
    """
    img_hsv = cv2.cvtColor(img_bgr, cv2.COLOR_BGR2HSV)
    lower_green = np.array([20, 20, 20])
    upper_green = np.array([100, 255, 255])
    mask = cv2.inRange(img_hsv, lower_green, upper_green)
    kernel = np.ones((5, 5), np.uint8)
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel, iterations=3)
    mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN,  kernel, iterations=2)
    mask_ratio = cv2.countNonZero(mask) / (img_bgr.shape[0] * img_bgr.shape[1])
    if mask_ratio < 0.05:
        return img_bgr  # mask failed — return original
    result = img_bgr.copy()
    result[mask == 0] = [255, 255, 255]
    return result

# ── Routes ────────────────────────────────────────────────────────────────────
@app.get("/health")
async def health():
    return {"status": "ok", "message": "Tomato Leaf Disease API is running"}


@app.post("/predict", response_model=PredictResponse)
async def predict(file: UploadFile = File(...)):
    """
    Accepts a JPEG/PNG leaf image, runs inference, Grad-CAM, and
    returns the full diagnosis JSON including base64-encoded images.
    """
    # Accept all image types - convert using Pillow
    suffix = ".jpg"
    with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as tmp:
        content = await file.read()
        tmp.write(content)
        tmp_path = tmp.name

    try:
        from PIL import Image as PILImage
        img = PILImage.open(tmp_path).convert("RGB")
        img.save(tmp_path, "JPEG", quality=90)
    except Exception as e:
        os.remove(tmp_path)
        raise HTTPException(status_code=400, detail=f"Cannot read image: {str(e)}")

    try:
        # ── Check 1: Is this a leaf image? (OOD detection via green ratio) ──
        img_bgr = cv2.imread(tmp_path)
        if img_bgr is None:
            raise HTTPException(status_code=400, detail="Cannot read image file.")
        
        is_leaf, leaf_reason = check_is_leaf_image(img_bgr)
        if not is_leaf:
            os.remove(tmp_path)
            raise HTTPException(status_code=422, detail=leaf_reason)

        model, classes, last_conv_layer, treatment_db = get_resources()

        # Predict
        pred = predict_single_image(
            img_path=tmp_path,
            model=model,
            classes=classes,
            top_k=3,
        )

        # ── Check 2: Is model confident? (OOD detection via entropy) ────────
        raw_probs = pred["raw_probabilities"]
        is_confident, conf_reason = check_model_confidence(raw_probs)
        if not is_confident:
            os.remove(tmp_path)
            raise HTTPException(status_code=422, detail=conf_reason)

        # Grad-CAM
        gcam = explain_image_with_gradcam(
            img_path=tmp_path,
            model=model,
            classes=classes,
            last_conv_layer=last_conv_layer,
            img_array=pred["img_array"],
            raw_probabilities=pred["raw_probabilities"],
            pred_idx=pred["predicted_index"],
            pred_class_name=pred["predicted_class_name"],
            confidence=pred["prediction_confidence"],
            show_plot=False,
        )

        # Disease info
        disease_info = get_disease_info(pred["predicted_class_name"], treatment_db)

        # Build top predictions with display names
        top_preds = [
            TopPrediction(
                class_name=p["class_name"],
                display_name=EN_NAMES.get(
                    p["class_name"],
                    p["class_name"].replace("Tomato_", "").replace("_", " "),
                ),
                probability=p["probability"],
            )
            for p in pred["top_predictions"]
        ]

        # Analysis
        analysis_raw = gcam["explanation"]["analysis"]
        analysis = GradCamAnalysis(
            active_ratio=analysis_raw.get("active_ratio", 0.0),
            num_regions=analysis_raw.get("num_regions", 0),
            location_label=analysis_raw.get("location_label", ""),
            strength_label=analysis_raw.get("strength_label", ""),
            spread_label=analysis_raw.get("spread_label", ""),
            focus_label=analysis_raw.get("focus_label", ""),
        )

        explanation = GradCamExplanation(
            static_text=gcam["explanation"]["static_text"],
            dynamic_text=gcam["explanation"]["dynamic_text"],
            analysis=analysis,
        )

        d_info = DiseaseInfo(
            display_name=disease_info.get("display_name", ""),
            type=disease_info.get("type", ""),
            cause=disease_info.get("cause", ""),
            summary=disease_info.get("summary", ""),
            recommended_action=disease_info.get("recommended_action", []),
            notes=disease_info.get("notes", []),
            source_summary=disease_info.get("source_summary", []),
        )

        # Encode images
        overlay_b64 = numpy_to_base64(gcam["overlay_image"])
        heatmap_b64 = numpy_to_base64(gcam["heatmap_image"])

        predicted_class = pred["predicted_class_name"]
        display_name = EN_NAMES.get(
            predicted_class,
            predicted_class.replace("Tomato_", "").replace("_", " "),
        )

        conf = pred["prediction_confidence"]
        warning = None
        if conf < 0.60:
            warning = (
                "Low confidence result. The model is not certain about this prediction. "
                "Please ensure the image is a clear, well-lit photo of a single tomato leaf."
            )

        return PredictResponse(
            predicted_class=predicted_class,
            display_name=display_name,
            confidence=conf,
            top_predictions=top_preds,
            explanation=explanation,
            disease_info=d_info,
            overlay_image_base64=overlay_b64,
            heatmap_image_base64=heatmap_b64,
            low_confidence_warning=warning,
        )

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

    finally:
        if os.path.exists(tmp_path):
            os.remove(tmp_path)


if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
