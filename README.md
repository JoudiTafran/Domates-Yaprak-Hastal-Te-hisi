# Tomato Leaf Disease Diagnosis

An AI-powered system that detects tomato leaf diseases from photos using a MobileNetV3 deep learning model with Grad-CAM explainability. The project consists of three components: a FastAPI backend, a Flutter mobile app, and a Streamlit web app.

---

## Project Structure

```
tomato_app_Project/
├── backend/                        # FastAPI REST API
│   └── main.py
├── tomato_app/                     # Flutter mobile app (Android/iOS)
│   ├── lib/
│   └── pubspec.yaml
├── tomato_leaves_project/
│   ├── app/                        # Streamlit web app + model modules
│   │   ├── app.py
│   │   ├── predict.py
│   │   ├── gradcam.py
│   │   └── utils.py
│   ├── model/
│   │   ├── tomato7_final_model.keras
│   │   └── class_names.json
│   └── knowledge_base/
│       └── tomato_treatments.json
└── notebooks/                      # Training & experimentation notebooks
    ├── FineTuning_Model.ipynb
    └── MobileNetV3-Model_&_Grad-CAM.ipynb
```

---

## Detectable Classes

| Class | Label |
|---|---|
| Tomato_Bacterial_spot | Bacterial Spot |
| Tomato_Early_blight | Early Blight |
| Tomato_Late_blight | Late Blight |
| Tomato_Leaf_Mold | Leaf Mold |
| Tomato_Septoria_leaf_spot | Septoria Leaf Spot |
| Tomato__Target_Spot | Target Spot |
| Tomato_healthy | Healthy |

---

## Prerequisites

- Python 3.9+
- Flutter SDK 3.0+
- Android Studio or Xcode (for mobile build)

---

## 1. FastAPI Backend

The backend serves the model via a REST API and is required by the Flutter app.

### Install dependencies

```bash
cd backend
pip install fastapi uvicorn python-multipart pillow tensorflow opencv-python
```

### Run the server

```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

The API will be available at `http://localhost:8000`.

### API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Server health check |
| POST | `/predict` | Upload a leaf image and get diagnosis |

### Connect from a physical Android device

The phone and PC must be on the **same Wi-Fi network**. Use your PC's local IP address (e.g., `192.168.1.x`) in the Flutter app settings instead of `localhost`.

---

## 2. Flutter Mobile App

### Install dependencies

```bash
cd tomato_app
flutter pub get
```

### Run on a connected device or emulator

```bash
flutter run
```

### Build a release APK

```bash
flutter build apk --release
```

The APK will be at `tomato_app/build/app/outputs/flutter-apk/app-release.apk`.

> **Note:** Make sure the backend server is running and reachable before launching the app. You can configure the server URL in the app settings screen.

---

## 3. Streamlit Web App

The Streamlit app provides a browser-based interface using the same model.

### Install dependencies

```bash
pip install streamlit tensorflow pillow opencv-python
```

### Run the app

```bash
cd tomato_leaves_project/app
streamlit run app.py
```

The app will open at `http://localhost:8501`.

---

## Model

- **Architecture:** MobileNetV3 (fine-tuned)
- **Input size:** 224 × 224 RGB
- **Output:** 7 disease classes
- **Explainability:** Grad-CAM heatmap highlighting the regions that influenced the prediction
- **Model file:** `tomato_leaves_project/model/tomato7_final_model.keras`

---

## Notebooks

The `notebooks/` folder contains the full model training and experimentation pipeline:

- `FineTuning_Model.ipynb` — Fine-tuning MobileNetV3 on the dataset
- `MobileNetV3-Model_&_Grad-CAM.ipynb` — Model evaluation and Grad-CAM visualization
