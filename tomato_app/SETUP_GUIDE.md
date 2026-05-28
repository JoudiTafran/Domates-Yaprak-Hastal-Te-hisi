# TomatoAI App - Android Setup Guide

## 📁 Project Structure

```
tomato_app/
├── lib/
│   ├── main.dart                    ← Entry point + navigation
│   ├── app_theme.dart               ← Colors and fonts
│   ├── l10n/
│   │   └── app_localizations.dart  ← EN/TR translations
│   ├── models/
│   │   └── prediction_result.dart  ← Data models
│   ├── services/
│   │   └── api_service.dart        ← Backend API communication
│   ├── widgets/
│   │   └── common_widgets.dart     ← Shared UI components
│   └── screens/
│       ├── home_screen.dart        ← Home screen
│       ├── analysis_screen.dart    ← Analysis screen
│       ├── results_screen.dart     ← Results screen (3 tabs)
│       └── settings_screen.dart   ← Settings + model info
├── backend/
│   └── main.py                     ← FastAPI server
└── android/
    └── app/src/main/
        └── AndroidManifest.xml
```

---

## 🚀 Setup Steps

### Step 1 — Install Flutter

1. Go to: https://flutter.dev/docs/get-started/install/windows
2. Download Flutter SDK and extract it to a suitable location such as `C:\flutter`
3. Add `C:\flutter\bin` to the PATH environment variable in Windows
4. Run in Terminal:
   ```
   flutter doctor
   ```
5. Make sure Android SDK is available (comes with Android Studio)

### Step 2 — Install Android Studio

1. Download from: https://developer.android.com/studio
2. Install Android Studio
3. Inside Android Studio, open SDK Manager and install:
   - Android SDK Platform 33 or 34
   - Android SDK Build-Tools

### Step 3 — Prepare the Project

Copy the `tomato_app/` folder to your machine, then:

```bash
cd tomato_app
flutter pub get
```

### Step 4 — Start the Backend

**From the project root directory** (where `tomato_leaves_project/` is located):

```bash
cd backend
pip install fastapi uvicorn python-multipart pillow tensorflow opencv-python
python main.py
```

Or:
```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

**Note:** `backend/main.py` must be at the same level as the `tomato_leaves_project/` folder.

---

## 📱 Running the App

### On Emulator
```bash
flutter run
```
- The default URL `http://10.0.2.2:8000` works directly with the emulator.

### On a Physical Device (e.g. Huawei Y9s)
1. Enable **Developer Options** on the phone:
   - Go to Settings → About Phone
   - Tap Build Number 7 times
2. Enable **USB Debugging** from Developer Options
3. Connect the phone via USB cable
4. Run:
   ```bash
   flutter run
   ```
5. In the app settings, change the backend URL to your PC's local IP:
   ```
   http://192.168.1.XXX:8000
   ```
   (Find your PC's IP by running `ipconfig` in Windows)

---

## 🌐 Dependencies

### Flutter — pubspec.yaml packages:
```yaml
dependencies:
  image_picker: ^1.1.2        # Camera + gallery
  http: ^1.2.1                # HTTP requests
  animate_do: ^3.3.4          # Animations
  flutter_svg: ^2.0.10+1      # SVG support
  percent_indicator: ^4.2.3   # Progress bars
  gap: ^3.0.1                 # Spacing
  google_fonts: ^6.2.1        # Fonts
  shared_preferences: ^2.2.3  # Settings storage
```

**To add `shared_preferences`:**
```bash
flutter pub add shared_preferences
```

### Python Backend:
```bash
pip install fastapi uvicorn python-multipart pillow tensorflow opencv-python
```

---

## 🖥️ App Screens

| Screen | Description |
|--------|-------------|
| **Home** | Main screen with camera and gallery buttons, recent diagnoses |
| **Analysis** | Displays the selected image + analyze button + loading indicator |
| **Results - Diagnosis** | Confidence score + top 3 predictions + progress bar |
| **Results - Grad-CAM** | Overlay image + heatmap + result analysis |
| **Results - Treatment** | Cause + summary + recommended actions + sources |
| **Settings** | EN/TR language toggle + backend URL + model info |

---

## 🌍 Bilingual Support

- Language toggle button is available at the top of every screen
- Disease names are translated into Turkish and English
- All static text is localized
- Language can also be changed from the Settings screen

---

## ❓ Troubleshooting

| Problem | Solution |
|---------|----------|
| `flutter doctor` shows Android SDK error | Make sure Android Studio is installed and licenses are accepted |
| App cannot connect to backend | Ensure `usesCleartextTraffic="true"` is set in AndroidManifest |
| Camera not working | Accept camera permission on first launch |
| `pub get` fails | Run `flutter clean` then `flutter pub get` again |
