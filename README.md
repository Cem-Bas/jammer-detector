# Jammer Detector

> Dual-band RF jammer detection system for [Flipper Zero](https://flipperzero.one/) with a real-time companion mobile app.

Monitors Sub-GHz ISM bands (315–915 MHz) and 2.4 GHz WiFi simultaneously, streaming live scan data over Bluetooth to your phone for real-time visualization, alerts, and event logging.

<p align="center">
  <img src="screenshots/dashboard.jpg" width="300" alt="Dashboard — live Sub-GHz and WiFi monitoring with RSSI history chart" />
  &nbsp;&nbsp;&nbsp;
  <img src="screenshots/settings.jpg" width="300" alt="Settings — BLE connection, threshold sliders, push notifications" />
</p>

---

## Overview

```
┌─────────────┐    UART    ┌──────────────┐   BLE Serial   ┌──────────────┐
│  ESP32 WiFi │◄──────────►│  Flipper     │◄──────────────►│  Mobile App  │
│  Dev Board  │  scanap/   │  Zero        │  JSON @ 500ms  │  (Flutter)   │
│  (Marauder) │  results   │              │                │              │
└─────────────┘            └──────────────┘                └──────────────┘
     WiFi                    Sub-GHz                        Live charts,
  Ch 1, 6, 11          315/390/433/868/915 MHz              alerts & logs
```

| Component | What | Tech |
|-----------|------|------|
| [`flipper/`](flipper/) | Flipper Zero firmware app | C, Furi SDK, CC1101 |
| [`mobile/`](mobile/) | Companion mobile app | Flutter, Dart, Riverpod |

---

## Features

### Flipper Zero App

- **5 ISM bands** — 315 MHz (garage doors), 390 MHz (key fobs), 433 MHz (IoT/sensors), 868 MHz (EU alarms), 915 MHz (LoRa)
- **WiFi monitoring** — Channels 1, 6, 11 via ESP32 + Marauder firmware over UART
- **Smart detection** — 16-sample rolling RSSI average, jam flagged after 3 consecutive threshold breaches
- **Deauth tracking** — Counts WiFi deauthentication frames (common attack vector)
- **BLE streaming** — JSON scan data at 500ms intervals to the companion app
- **Tab UI** — Sub-GHz and WiFi views with RSSI bar graphs and threshold markers

### Mobile Companion App

- **Real-time dashboard** — Live RSSI levels for all 5 Sub-GHz bands and 3 WiFi channels
- **RSSI history chart** — Scrollable time-series with 30s / 1m / 5m windows
- **Remote control** — Start/stop scanning, adjust thresholds from your phone via BLE
- **Push notifications** — Alert when jamming is detected
- **Event history** — Timestamped jam events stored locally (Hive, up to 1000 entries)
- **Cross-platform** — iOS, Android, macOS, Windows, Linux, Web

---

## Hardware

| Component | Purpose | Required |
|-----------|---------|----------|
| Flipper Zero | Runs the app, Sub-GHz via CC1101, BLE streaming | Yes |
| ESP32 WiFi Dev Board | WiFi channel scanning over UART (Marauder firmware) | Optional |
| Phone / Tablet | Companion app for monitoring | Optional |

### Wiring (ESP32 → Flipper Zero GPIO)

| ESP32 Pin | Flipper Pin | Function |
|-----------|-------------|----------|
| TX | RX (pin 14) | Data to Flipper |
| RX | TX (pin 13) | Data from Flipper |
| GND | GND | Common ground |
| 3.3V | 3.3V | Power (or USB) |

> Sub-GHz works without the ESP32. The WiFi tab shows "WiFi board not detected" until connected.

---

## Quick Start

### Flipper Zero

```bash
cd flipper/

# Install ufbt if needed: pip3 install ufbt
ufbt          # build the .fap
ufbt launch   # flash to connected Flipper
```

Or copy the `.fap` to your Flipper's SD card under `apps/Sub-GHz/`.

### Mobile App

```bash
cd mobile/

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Requires Flutter 3.8.1+. Enable Bluetooth, then tap **Connect** in the app to find your Flipper.

---

## How Detection Works

### Sub-GHz

The CC1101 radio (internal or external) cycles through all 5 bands, sampling RSSI on each. A **rolling average** of the last 16 readings smooths transient noise. When a band's average exceeds the threshold for **3 consecutive cycles**, it's flagged as jammed.

### WiFi

The ESP32 runs [Marauder](https://github.com/justcallmekoko/ESP32Marauder) firmware and responds to `scanap` commands. Detection works through:

1. **Noise floor analysis** — High RSSI across multiple channels = broadband jamming
2. **AP disappearance** — Previously visible access points suddenly vanish
3. **Deauth counting** — Tracks deauthentication frames indicating active attacks

---

## BLE Protocol

JSON streamed at 500ms intervals over BLE Serial:

```json
{
  "t": 123456,
  "sg": [
    {"f": 315, "r": -80, "a": -82, "p": -75, "j": 0},
    {"f": 433, "r": -45, "a": -48, "p": -40, "j": 1}
  ],
  "wf": [
    {"c": 1, "n": -65, "a": 3, "j": 0},
    {"c": 6, "n": -40, "a": 0, "j": 1}
  ],
  "d": 12, "ta": 8, "st": -45, "wt": -40
}
```

| Field | Description |
|-------|-------------|
| `sg[]` | Sub-GHz: **f**req (MHz), **r**ssi, **a**vg, **p**eak, **j**ammed |
| `wf[]` | WiFi: **c**hannel, **n**oise floor, **a**p count, **j**ammed |
| `d` | Deauth frames detected |
| `ta` | Total visible APs |
| `st` / `wt` | Current thresholds (dBm) |

**Commands** (phone → Flipper): `S` start, `P` pause, `T:-45` Sub-GHz threshold, `W:-40` WiFi threshold.

---

## Project Structure

```
jammer-detector/
├── flipper/
│   ├── jammer_detector.c       # Full Flipper app (Sub-GHz + WiFi + BLE)
│   ├── application.fam         # App manifest
│   └── images/
│       └── jammer_10px.png     # App icon
├── mobile/
│   ├── lib/
│   │   ├── core/               # Constants, themes
│   │   ├── data/               # BLE service, models, repositories
│   │   ├── domain/             # Riverpod state providers
│   │   └── presentation/       # UI screens and widgets
│   ├── pubspec.yaml
│   └── android/ ios/ macos/ windows/ linux/ web/
├── screenshots/
│   ├── dashboard.jpg
│   └── settings.jpg
├── LICENSE (MIT)
└── README.md
```

---

## License

MIT — see [LICENSE](LICENSE)
