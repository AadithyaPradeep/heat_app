# Dubai Heat Safety Companion — MVP

A deliberately small, editable Flutter + FastAPI starter for a heat-safety companion.

## What works in this MVP

- Flutter requests foreground location permission and obtains the current GPS position.
- Flutter calls the Python API for current weather conditions.
- FastAPI fetches Open-Meteo current conditions and returns normalized JSON.
- The app displays temperature, relative humidity, apparent temperature, wind, and source timestamp.
- A user can start/pause/end an outdoor exposure session.
- The session timer accumulates elapsed time and samples the current environmental snapshot when refreshed.
- A conservative, transparent **environmental advisory** is shown from apparent temperature bands.
- The app works without a backend through a clearly labelled demo fallback.

## Important safety boundary

This is an educational MVP, not a medical device or occupational heat-stress assessment.
It does **not** predict heatstroke, calculate a safe time-to-heatstroke, diagnose illness, or replace workplace heat controls.
The simple advisory bands are UI demonstration logic, not clinically validated thresholds. Before any real-world worker deployment, replace them with a method reviewed by an occupational-health professional and validate it against calibrated local measurements. Follow employer safety procedures and applicable UAE rules regardless of what the app displays.

## Project layout

```text
heat_app_mvp/
  backend/
    app/main.py
    requirements.txt
    .env.example
  flutter/
    lib/main.dart
    lib/models/heat_reading.dart
    lib/services/api_service.dart
    lib/services/location_service.dart
    lib/screens/home_screen.dart
    pubspec.yaml
    android/app/src/main/AndroidManifest.xml
  docs/
    API.md
    PRODUCT_SPEC.md
```

## 1. Run the Python backend

Python 3.10+ recommended.

```bash
cd backend
python -m venv .venv
# Windows:
.venv\Scripts\activate
# macOS/Linux:
source .venv/bin/activate

pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Test in a browser:
- `http://127.0.0.1:8000/health`
- `http://127.0.0.1:8000/api/heat/current?lat=25.2048&lon=55.2708`

Open-Meteo does not require an API key for its free non-commercial offering. Check its current terms and commercial-use requirements before publishing or commercial use. Attribution is required under its data licence.

### Android emulator networking

Use `http://10.0.2.2:8000` from the Android emulator, not `localhost`.
For a physical phone, use your computer's LAN IP, e.g. `http://192.168.1.20:8000`, and ensure both devices share the same network. Do not expose the development server publicly.

## 2. Run the Flutter app

Use Flutter stable and Dart compatible with your installed Flutter SDK.

```bash
cd flutter
flutter create . --platforms=android,ios
# If flutter create asks to overwrite files, keep the supplied lib/ and pubspec.yaml.
flutter pub get
flutter run
```

If you already have a Flutter project, copy the supplied `lib/` folder and merge the dependencies from `pubspec.yaml` into your existing `pubspec.yaml` rather than replacing your platform folders.

### Configure the API URL

Open `lib/services/api_service.dart` and set `baseUrl`:
- Android emulator: `http://10.0.2.2:8000`
- iOS simulator: `http://127.0.0.1:8000`
- Physical phone: `http://YOUR_COMPUTER_LAN_IP:8000`
- Deployed backend: your HTTPS API URL

For a quick local Android demo, this starter includes cleartext HTTP enabled in the Android manifest. Use HTTPS in production and remove cleartext permission.

### Location permission

The Android manifest in this starter declares foreground coarse/fine location. The app only requests location while in use; it does not request background tracking.

For iOS, add this key to `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Your location is used to retrieve local environmental conditions while the app is open.</string>
```

## 3. Demo mode

If the API is unreachable, the app offers demo weather values so you can inspect the interface. Demo values are explicitly labelled. Do not use demo mode for safety decisions.

## 4. Before deployment

- Replace demo advisory bands with an expert-reviewed method.
- Validate against calibrated WBGT instruments or another accepted local occupational heat assessment method.
- Use a commercial weather data plan if required by provider terms.
- Add authentication, rate limiting, request validation, logging and monitoring.
- Add a privacy notice and data deletion controls before storing location histories.
- Do not collect continuous location when an active session is not running.
- Test Android/iOS permissions, low connectivity, stale data and time-zone handling.
- Never claim to predict heatstroke or display a countdown to injury.

## Useful documentation

- Open-Meteo API: https://open-meteo.com/en/docs
- FastAPI: https://fastapi.tiangolo.com/tutorial/
- Geolocator: https://pub.dev/packages/geolocator
