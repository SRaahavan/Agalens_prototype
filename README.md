# 🌿 Herbify — AI Plant Identifier Flutter App

A complete Flutter app that identifies 91 plant species using your trained TFLite model, with real-time camera scanning, gallery upload, similarity comparison, plant descriptions, and scan history.

---

## 📁 Project Structure

```
herbify_app/
├── lib/
│   ├── main.dart                        ← App entry + bottom nav shell
│   ├── theme.dart                       ← Nature/green theme (Playfair + Lato fonts)
│   ├── models/
│   │   └── plant_model.dart             ← PlantPrediction, PlantInfo, 20+ plant descriptions DB
│   ├── services/
│   │   ├── plant_classifier.dart        ← TFLite inference service
│   │   └── history_service.dart         ← SharedPreferences scan history
│   └── screens/
│       ├── home_screen.dart             ← Hero landing, quick actions, plant facts
│       ├── camera_screen.dart           ← Live camera + gallery upload
│       ├── result_screen.dart           ← Predictions + similarity bars
│       ├── plant_detail_screen.dart     ← Full plant encyclopedia
│       └── history_screen.dart         ← Saved scans with swipe-to-delete
├── assets/
│   ├── herbify_model.tflite             ← ⚠️  COPY YOUR MODEL HERE
│   └── class_names.json                 ← ⚠️  COPY YOUR CLASS NAMES HERE
├── pubspec.yaml
├── ios_Info.plist                       ← Copy contents to ios/Runner/Info.plist
└── android_AndroidManifest.xml          ← Copy contents to android/app/src/main/AndroidManifest.xml
```

---

## 🚀 Setup Steps

### Step 1 — Install Flutter
```bash
# Download from flutter.dev, then:
export PATH="$PATH:$HOME/development/flutter/bin"
flutter doctor   # Fix any red issues
```

### Step 2 — Create the project
```bash
flutter create herbify_app
cd herbify_app
```

### Step 3 — Replace generated files
Copy all files from this package into your `herbify_app/` folder:
- Replace `lib/` entirely
- Replace `pubspec.yaml`

### Step 4 — Add your ML model files
```bash
mkdir -p assets
# Copy your trained model files into assets/
cp /path/to/herbify_model.tflite assets/
cp /path/to/class_names.json assets/
```

### Step 5 — Configure iOS permissions
Open `ios/Runner/Info.plist` and add inside the `<dict>` tag:
```xml
<key>NSCameraUsageDescription</key>
<string>Herbify needs camera access to identify plants in real-time.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Herbify needs photo library access to identify plants from your gallery.</string>
```
(See full `ios_Info.plist` file for complete contents)

### Step 6 — Configure Android permissions
Replace `android/app/src/main/AndroidManifest.xml` with contents from `android_AndroidManifest.xml`.

Also update `android/app/build.gradle`:
```gradle
defaultConfig {
    minSdkVersion 21      // Required for TFLite
    targetSdkVersion 34
}
```

### Step 7 — Install dependencies
```bash
flutter pub get
```

### Step 8 — Run the app
```bash
flutter devices          # Check connected devices
flutter run              # Run on connected device/emulator
```

---

## 🏗 Build for Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS (requires Mac + Xcode)
flutter build ios --release
# Then archive in Xcode for App Store
```

---

## 🌿 Features

| Feature | Description |
|---------|-------------|
| **Live Camera** | Real-time capture with focus frame overlay, flash toggle, front/back camera switch |
| **Gallery Upload** | Pick from device gallery with processing animation |
| **AI Identification** | TFLite MobileNetV2 inference for 91 plant species |
| **Similarity Comparison** | Top 5 predictions with similarity percentage bars |
| **Plant Encyclopedia** | Full description, medicinal uses, habitat, care level |
| **Scan History** | Auto-saved scans with swipe-to-delete and timestamps |
| **Offline** | Fully works without internet — all inference is on-device |

---

## 🎨 Design System

- **Fonts**: Playfair Display (headings) + Lato (body)
- **Primary**: Forest Green `#1B4332` / Leaf Green `#2D6A4F`
- **Accent**: Gold `#D4A017` for low-confidence warnings
- **Cards**: Rounded 20px with soft green shadows
- **Animations**: flutter_animate for staggered reveals

---

## ⚠️ Troubleshooting

| Problem | Solution |
|---------|----------|
| `Camera not working` | Check permissions in Settings > Apps > Herbify |
| `TFLite crash on Android` | Ensure `minSdkVersion 21` in build.gradle |
| `Image not found in history` | Images are stored at original path; they may be deleted from temp |
| `Low confidence results` | Use well-lit photos, fill frame with a single plant |
| `flutter pub get fails` | Run `flutter clean` then `flutter pub get` again |
| `iOS build fails` | Run `cd ios && pod install` then rebuild |

---

## 📦 Key Dependencies

```yaml
tflite_flutter: ^0.10.4      # On-device ML inference
camera: ^0.10.5+9             # Real-time camera
image_picker: ^1.0.7          # Gallery selection
image: ^4.1.7                 # Image preprocessing
flutter_animate: ^4.5.0       # Smooth animations
google_fonts: ^6.1.0          # Playfair Display + Lato
percent_indicator: ^4.2.3     # Confidence progress bars
shared_preferences: ^2.2.2    # Scan history persistence
```

---

*Built for the Herbify project — AI-powered medicinal plant identification for 91 species.*
