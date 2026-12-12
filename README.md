# NEXUS CONTROL

**Your identity. Your badge. Your control room.**

NEXUS CONTROL is a Flutter companion app for shaping and previewing a personal profile for the NEXUS Smart Engineer Badge. This is an interactive prototype: profile and display preferences work locally, while physical badge control is not connected yet.

[Run it locally](#run-locally) · [Explore the app](#what-you-can-do) · [Current boundaries](#prototype-status)

## What You Can Do

- **Make the badge yours:** edit your name, engineering specialisation, designation, and profile photo.
- **Preview before you apply:** see your identity rendered in a live badge-style preview.
- **Set the look:** choose from five accent themes and adjust the display-brightness preference.
- **Tune audio preferences:** adjust the saved volume level and toggle sound and notification preferences.
- **Keep your setup:** profile details and preferences are saved on the current device or browser using `SharedPreferences`.
- **Move around quickly:** use the Overview, Identity, Display Studio, Audio, and Settings sections on desktop or mobile layouts.

## Prototype Status

The app is useful today for profile setup and preference preview. The hardware connection is still a planned step, not a working feature.

| Area | Status |
| --- | --- |
| Profile editing and badge preview | Available |
| Theme and brightness preferences | Available; stored locally |
| Audio level and preference toggles | Available; stored locally |
| Demo connection switch | Simulated in Settings |
| Bluetooth pairing and ESP32-S3 control | Not implemented |
| Cloud sync and account sign-in | Not configured |

Profile photos are resized before saving, and images larger than approximately 700 KB are rejected. Use Settings to reset the locally saved profile and preferences.

## Run Locally

### Requirements

- Flutter stable with Dart SDK `3.14.3` or later
- A connected Android device/emulator, or Chrome for the web build
- Xcode on macOS to build or run the iOS target

### Start the app

```bash
git clone https://github.com/prathamraoo/NEXUS_CONTROL.git
cd NEXUS_CONTROL
flutter pub get
flutter run -d chrome
```

For Android, run `flutter devices` and then start the app with `flutter run -d <device-id>` using the ID shown for your device or emulator.

## Verify

Run the widget tests with:

```bash
flutter test
```

The dashboard test checks the default badge profile, demo status, saved preference values, and navigation to Display Studio.

## Deploy the Web Build

The repository includes Firebase Hosting configuration for `build/web`.

```bash
flutter build web
firebase deploy --only hosting
```

Deployment requires the Firebase CLI, an authenticated Firebase account, and access to the project selected in `.firebaserc`.

## Project Map

```text
lib/main.dart          App shell, navigation, screens, and local preferences
test/widget_test.dart  Dashboard and navigation widget test
android/               Android runner and app configuration
ios/                   iOS runner and app configuration
web/                   Web entry point, app manifest, and icons
linux/ macos/ windows/ Flutter desktop runner scaffolding
firebase.json          Firebase Hosting configuration
```

## Built With

- [Flutter](https://flutter.dev/) and Dart
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) for on-device settings
- [`image_picker`](https://pub.dev/packages/image_picker) for profile photos

## Next Hardware Step

Bluetooth Low Energy pairing and tested ESP32-S3 badge commands are the next integration milestone. Until that work is complete, the app labels connection state as a demo and keeps badge settings local.
