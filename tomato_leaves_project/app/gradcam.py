from typing import Any, Dict, Tuple

import cv2
import numpy as np
import tensorflow as tf
from tensorflow.keras.preprocessing import image

CLASS_EXPLANATIONS = {
    "Tomato_Bacterial_spot": "This disease is typically associated with small dark lesions and yellowing on the leaf.",
    "Tomato_Early_blight": "This disease usually appears as brown lesions with concentric ring-like patterns.",
    "Tomato_Late_blight": "This disease is often associated with dark, irregular, water-soaked damaged regions.",
    "Tomato_Leaf_Mold": "This disease is commonly linked to yellowing and mold-related damaged leaf areas.",
    "Tomato_Septoria_leaf_spot": "This disease usually causes many small circular spots across the leaf surface.",
    "Tomato__Target_Spot": "This disease is often associated with circular to irregular spots that may expand under humid conditions.",
    "Tomato_healthy": "A healthy leaf usually shows a uniform green appearance without clear disease lesions.",
}

def find_last_conv_layer(model):
    """
    Recursively search for the last 2D convolution-like layer inside a model,
    including nested submodels.
    """
    candidate_layers = []

    def collect_layers(layer_or_model):
        if hasattr(layer_or_model, "layers"):
            for sublayer in layer_or_model.layers:
                collect_layers(sublayer)

        if isinstance(layer_or_model, (
            tf.keras.layers.Conv2D,
            tf.keras.layers.DepthwiseConv2D,
            tf.keras.layers.SeparableConv2D
        )):
            candidate_layers.append(layer_or_model)

    collect_layers(model)

    if not candidate_layers:
        raise ValueError("No convolutional layer found for Grad-CAM.")

    return candidate_layers[-1]

def make_gradcam_heatmap(img_array, model, last_conv_layer, pred_index=None):
    grad_model = tf.keras.models.Model(
        model.inputs,
        [last_conv_layer.output, model.output]
    )

    with tf.GradientTape() as tape:
        conv_outputs, predictions = grad_model(img_array)
        if pred_index is None:
            pred_index = tf.argmax(predictions[0])
        class_channel = predictions[:, pred_index]

    grads = tape.gradient(class_channel, conv_outputs)
    pooled_grads = tf.reduce_mean(grads, axis=(0, 1, 2))
    conv_outputs = conv_outputs[0]

    heatmap = conv_outputs @ pooled_grads[..., tf.newaxis]
    heatmap = tf.squeeze(heatmap)
    heatmap = tf.maximum(heatmap, 0)

    max_val = tf.reduce_max(heatmap)
    if max_val == 0:
        return np.zeros_like(heatmap.numpy(), dtype=np.float32)

    heatmap = heatmap / max_val
    return heatmap.numpy().astype(np.float32)

def overlay_gradcam(img_path, heatmap, alpha=0.4, target_size=(224, 224)):
    img = cv2.imread(img_path)
    img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
    img = cv2.resize(img, target_size)

    heatmap_resized = cv2.resize(heatmap, target_size)
    heatmap_colored = cv2.applyColorMap(
        np.uint8(255 * heatmap_resized),
        cv2.COLORMAP_JET
    )
    heatmap_colored = cv2.cvtColor(heatmap_colored, cv2.COLOR_BGR2RGB)
    overlay = cv2.addWeighted(img, 1 - alpha, heatmap_colored, alpha, 0)

    return img, overlay

def colorize_heatmap(heatmap, target_size=(224, 224)):
    heatmap_resized = cv2.resize(heatmap, target_size)
    heatmap_colored = cv2.applyColorMap(
        np.uint8(255 * heatmap_resized),
        cv2.COLORMAP_JET
    )
    return cv2.cvtColor(heatmap_colored, cv2.COLOR_BGR2RGB)

def analyze_gradcam_heatmap(
    heatmap,
    target_size=(224, 224),
    region_percentile=85,
    semantic_floor=0.45,
    min_component_area_ratio=0.01
):
    if heatmap.ndim != 2:
        raise ValueError("Heatmap must be a 2D array.")

    heatmap = heatmap.astype(np.float32)
    if heatmap.max() > 0:
        heatmap = heatmap / heatmap.max()

    heatmap = cv2.resize(heatmap, target_size, interpolation=cv2.INTER_CUBIC)
    if heatmap.max() > 0:
        heatmap = heatmap / heatmap.max()

    h, w = heatmap.shape
    image_area = h * w

    region_threshold = np.percentile(heatmap, region_percentile)
    region_mask = (heatmap >= region_threshold).astype(np.uint8)

    semantic_threshold = max(semantic_floor, float(heatmap.mean() + 0.5 * heatmap.std()))
    semantic_mask = (heatmap >= semantic_threshold).astype(np.uint8)

    active_ratio = float(semantic_mask.mean())

    if region_mask.sum() == 0:
        return {
            "active_ratio": 0.0,
            "num_regions": 0,
            "largest_region_ratio": 0.0,
            "location_label": "an unclear region",
            "spread_label": "very weak and diffuse evidence",
            "strength_label": "weak",
            "focus_label": "diffuse",
            "centroid": None,
        }

    num_labels, labels, stats, centroids = cv2.connectedComponentsWithStats(region_mask, connectivity=8)

    components = []
    min_component_area = max(1, int(min_component_area_ratio * image_area))

    for i in range(1, num_labels):
        area = stats[i, cv2.CC_STAT_AREA]
        if area >= min_component_area:
            cx, cy = centroids[i]
            components.append({
                "label": i,
                "area": int(area),
                "area_ratio": float(area / image_area),
                "centroid_x": float(cx),
                "centroid_y": float(cy),
            })

    if len(components) == 0:
        return {
            "active_ratio": active_ratio,
            "num_regions": 0,
            "largest_region_ratio": 0.0,
            "location_label": "an unclear region",
            "spread_label": "very small isolated regions",
            "strength_label": "weak",
            "focus_label": "localized",
            "centroid": None,
        }

    components = sorted(components, key=lambda x: x["area"], reverse=True)
    largest = components[0]

    ys, xs = np.where(region_mask > 0)
    weights = heatmap[ys, xs]
    total_weight = weights.sum()

    if total_weight > 0:
        weighted_y = float((ys * weights).sum() / total_weight)
        weighted_x = float((xs * weights).sum() / total_weight)
    else:
        weighted_y = largest["centroid_y"]
        weighted_x = largest["centroid_x"]

    if weighted_y < h * 0.33:
        vertical = "upper"
    elif weighted_y > h * 0.66:
        vertical = "lower"
    else:
        vertical = "central"

    if weighted_x < w * 0.33:
        horizontal = "left"
    elif weighted_x > w * 0.66:
        horizontal = "right"
    else:
        horizontal = "center"

    if vertical == "central" and horizontal == "center":
        location_label = "the central part of the leaf"
    elif vertical == "central":
        location_label = f"the {horizontal} side of the leaf"
    elif horizontal == "center":
        location_label = f"the {vertical} part of the leaf"
    else:
        location_label = f"the {vertical}-{horizontal} part of the leaf"

    if active_ratio < 0.06:
        if len(components) > 1:
            spread_label = "a limited set of localized regions"
            focus_label = "multi-region"
        else:
            spread_label = "a small localized region"
            focus_label = "localized"
    elif active_ratio < 0.18:
        spread_label = "several moderate regions" if len(components) > 1 else "a moderately focused region"
        focus_label = "multi-region" if len(components) > 1 else "moderately concentrated"
    else:
        spread_label = "multiple broad regions" if len(components) > 1 else "a broad region"
        focus_label = "widely distributed" if len(components) > 1 else "broad"

    if semantic_mask.sum() > 0:
        mean_active_intensity = float(heatmap[semantic_mask > 0].mean())
    else:
        mean_active_intensity = float(heatmap[region_mask > 0].mean())

    if mean_active_intensity >= 0.75:
        strength_label = "strong"
    elif mean_active_intensity >= 0.55:
        strength_label = "moderate"
    else:
        strength_label = "weak"

    return {
        "active_ratio": active_ratio,
        "num_regions": len(components),
        "largest_region_ratio": largest["area_ratio"],
        "location_label": location_label,
        "spread_label": spread_label,
        "strength_label": strength_label,
        "focus_label": focus_label,
        "centroid": (weighted_y, weighted_x),
    }

def generate_dynamic_gradcam_text(analysis, predicted_class_name=None):
    if analysis["num_regions"] == 0:
        return (
            "Grad-CAM produced weak or diffuse evidence, so the model's visual focus "
            "was not sharply localized in this image."
        )

    strength = analysis["strength_label"]
    spread = analysis["spread_label"]
    location = analysis["location_label"]
    num_regions = analysis["num_regions"]

    if predicted_class_name == "Tomato_healthy":
        if num_regions == 1:
            return (
                f"Grad-CAM highlighted {strength} attention in {spread}, mainly around {location}, "
                f"suggesting that the model relied on general leaf appearance rather than a clear lesion pattern."
            )
        else:
            return (
                f"Grad-CAM highlighted {strength} attention across {spread}, mainly around {location}, "
                f"suggesting that the model relied on overall texture, color consistency, and healthy leaf structure."
            )

    if num_regions == 1:
        region_phrase = "one main highlighted region"
    elif num_regions == 2:
        region_phrase = "two highlighted regions"
    else:
        region_phrase = f"{num_regions} highlighted regions"

    return (
        f"Grad-CAM highlighted {strength} attention over {spread}, mainly around {location}. "
        f"The explanation map contained {region_phrase}."
    )

def build_final_explanation(predicted_class_name, heatmap, class_explanations=CLASS_EXPLANATIONS):
    static_text = class_explanations.get(
        predicted_class_name,
        "This class is associated with visual patterns learned by the model."
    )

    analysis = analyze_gradcam_heatmap(heatmap)
    dynamic_text = generate_dynamic_gradcam_text(analysis, predicted_class_name)

    return {
        "static_text": static_text,
        "dynamic_text": dynamic_text,
        "full_explanation": f"{static_text} {dynamic_text}",
        "analysis": analysis,
    }

def explain_image_with_gradcam(
    img_path: str,
    model,
    classes,
    last_conv_layer,
    target_size: Tuple[int, int] = (224, 224),
    alpha: float = 0.4,
    true_class_name: str | None = None,
    show_plot: bool = False,
    img_array: np.ndarray | None = None,
    raw_probabilities: np.ndarray | None = None,
    pred_idx: int | None = None,
    pred_class_name: str | None = None,
    confidence: float | None = None,
) -> Dict[str, Any]:
    if img_array is None:
        img = image.load_img(img_path, target_size=target_size)
        img_array = image.img_to_array(img)
        img_array = np.expand_dims(img_array, axis=0)

    if raw_probabilities is None:
        preds = model.predict(img_array, verbose=0)[0]
    else:
        preds = raw_probabilities

    if pred_idx is None:
        pred_idx = int(np.argmax(preds))
    if pred_class_name is None:
        pred_class_name = classes[pred_idx]
    if confidence is None:
        confidence = float(preds[pred_idx])

    heatmap = make_gradcam_heatmap(
        img_array=img_array,
        model=model,
        last_conv_layer=last_conv_layer,
        pred_index=pred_idx,
    )

    original_img, overlay = overlay_gradcam(
        img_path=img_path,
        heatmap=heatmap,
        alpha=alpha,
        target_size=target_size,
    )
    heatmap_image = colorize_heatmap(heatmap, target_size=target_size)

    explanation = build_final_explanation(predicted_class_name=pred_class_name, heatmap=heatmap)

    if show_plot:
        pass

    return {
        "img_path": img_path,
        "predicted_class_name": pred_class_name,
        "true_class_name": true_class_name,
        "prediction_confidence": confidence,
        "raw_probabilities": preds,
        "heatmap": heatmap,
        "heatmap_image": heatmap_image,
        "overlay_image": overlay,
        "explanation": explanation,
    }
