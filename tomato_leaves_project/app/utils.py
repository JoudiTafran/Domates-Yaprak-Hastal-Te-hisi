import json
import os
from typing import Any, Dict

def load_json(json_path: str) -> Dict[str, Any]:
    if not os.path.exists(json_path):
        raise FileNotFoundError(f"JSON file not found: {json_path}")

    with open(json_path, "r", encoding="utf-8") as f:
        return json.load(f)

def get_disease_info(predicted_class_name: str, treatment_db: Dict[str, Any]) -> Dict[str, Any]:
    return treatment_db.get(
        predicted_class_name,
        {
            "display_name": predicted_class_name,
            "type": "unknown",
            "cause": "No information available.",
            "summary": "No summary available.",
            "recommended_action": [],
            "notes": ["No notes available."],
            "source_summary": [],
        },
    )
