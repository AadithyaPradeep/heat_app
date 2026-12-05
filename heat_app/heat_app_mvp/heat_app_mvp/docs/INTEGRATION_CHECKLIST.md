# Integration checklist

- [ ] Copy `flutter/lib/` into the existing Flutter project.
- [ ] Merge dependencies from `flutter/pubspec.yaml` into the existing `pubspec.yaml`.
- [ ] Run `flutter pub get`.
- [ ] Merge the Android permissions into the existing AndroidManifest; do not overwrite your whole manifest if it contains custom configuration.
- [ ] Add the iOS location usage string to `Info.plist`.
- [ ] Start the FastAPI backend.
- [ ] Set `HEAT_API_URL` or edit `ApiService.baseUrl`.
- [ ] Test `/health` and `/api/heat/current`.
- [ ] Run on Android emulator or a physical device.
- [ ] Confirm that the app shows live source data rather than DEMO MODE.
- [ ] Test denied location permission and backend-offline behavior.
