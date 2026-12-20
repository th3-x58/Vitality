# APK Installation Instructions

## Generated Artifacts
After running `flutter build apk --debug` and `flutter build apk --release` in `vitality/`:
- **Debug APK**: `vitality/build/app/outputs/flutter-apk/app-debug.apk`
- **Release APK**: `vitality/build/app/outputs/flutter-apk/app-release.apk`

*(Copies are also placed in the `vitality/` root as `vyayam-debug.apk` and `vyayam-release.apk` for convenience.)*

## Install via USB (`adb`)
1. Enable **Developer Options** and **USB Debugging** on your Android phone (Android 8.0+ / API 26+).
2. Connect via USB and run:
   ```bash
   adb install -r vitality/vyayam-release.apk
   ```
   *(or `vyayam-debug.apk` for debug testing).*

## Direct On-Device Installation
1. Transfer `vyayam-release.apk` to your Android device (USB, AirDrop/LocalSend, or Drive).
2. Tap the APK file in your Android **Files** app.
3. Allow **Install unknown apps** if prompted, then tap **Install**.
4. Launch **Vyayam** from the app drawer—no internet connection or account login required.
