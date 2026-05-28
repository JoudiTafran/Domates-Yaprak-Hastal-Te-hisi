import json
import os
from typing import Any, Dict, List, Tuple

import numpy as np
import tensorflow as tf
from tensorflow.keras.preprocessing import image

DEFAULT_CLASSES = [
    'Tomato_Leaf_Mold',
    'Tomato_Septoria_leaf_spot',
    'Tomato_Late_blight',
    'Tomato_Early_blight',
    'Tomato__Target_Spot',
    'Tomato_Bacterial_spot',
    'Tomato_healthy',
]

def load_model_and_classes(model_path: str, class_names_path: str | None = None):
    if not os.path.exists(model_path):
        raise FileNotFoundError(f"Model file not found: {model_path}")

    model = tf.keras.models.load_model(model_path)

    classes = DEFAULT_CLASSES

    if class_names_path and os.path.exists(class_names_path):
        try:
            with open(class_names_path, "r", encoding="utf-8") as f:
                loaded_classes = json.load(f)

            if isinstance(loaded_classes, list) and len(loaded_classes) > 0:
                classes = loaded_classes
            else:
                print("Warning: class_names.json is empty or invalid. Using DEFAULT_CLASSES.")
        except Exception as e:
            print(f"Warning: failed to read class_names.json بسبب: {e}")
            print("Using DEFAULT_CLASSES instead.")

    return model, classes

def preprocess_image(img_path: str, target_size: Tuple[int, int] = (224, 224)) -> np.ndarray:
    if not os.path.exists(img_path):
        raise FileNotFoundError(f"Image file not found: {img_path}")

    img = image.load_img(img_path, target_size=target_size)
    img_array = image.img_to_array(img)
    img_array = np.expand_dims(img_array, axis=0)
    return img_array

def predict_single_image(
    img_path: str,
    model,
    classes: List[str],
    target_size: Tuple[int, int] = (224, 224),
    top_k: int = 3,
) -> Dict[str, Any]:
    img_array = preprocess_image(img_path, target_size=target_size)

    probs = model.predict(img_array, verbose=0)[0]
    pred_idx = int(np.argmax(probs))
    pred_class_name = classes[pred_idx]
    confidence = float(probs[pred_idx])

    top_indices = np.argsort(probs)[::-1][:top_k]
    top_predictions = [
        {
            "class_name": classes[int(i)],
            "probability": float(probs[int(i)]),
        }
        for i in top_indices
    ]

    return {
        "img_path": img_path,
        "img_array": img_array,
        "predicted_index": pred_idx,
        "predicted_class_name": pred_class_name,
        "prediction_confidence": confidence,
        "raw_probabilities": probs,
        "top_predictions": top_predictions,
    }
