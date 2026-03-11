# Jammer Monitor — Mobile Companion App

Flutter app that connects to the [Flipper Zero Jammer Detector](../flipper/) over BLE Serial, displaying real-time RF scan data, jam alerts, and event history.

## Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Requires Flutter 3.8.1+ and Bluetooth enabled on your device.

## Architecture

Clean architecture with Riverpod state management:

- **`core/`** — Constants (RSSI thresholds, chart config), theme definitions
- **`data/`** — BLE service (flutter_reactive_ble), data models (freezed), local storage (Hive)
- **`domain/`** — Riverpod providers for app state
- **`presentation/`** — UI screens and widgets (fl_chart for live graphs)

## Key Dependencies

- `flutter_reactive_ble` — BLE communication with Flipper Zero
- `flutter_riverpod` + `riverpod_annotation` — State management
- `fl_chart` — Real-time RSSI line charts
- `hive_flutter` — Local event log persistence
- `freezed` — Immutable data models with JSON serialization
- `permission_handler` — Bluetooth and location permissions

## Platforms

iOS, Android, macOS, Windows, Linux, Web
