# Jammer Detector — Flipper Zero App

Dual-band RF jammer detection app that scans Sub-GHz ISM bands and 2.4 GHz WiFi, with live BLE streaming to the [companion mobile app](../mobile/).

## Building

```bash
# Requires ufbt (pip3 install ufbt)
ufbt          # build .fap
ufbt launch   # flash to connected Flipper
```

## Controls

| Button | Action |
|--------|--------|
| Left / Right | Switch between Sub-GHz and WiFi tabs |
| Up | Raise threshold (less sensitive) |
| Down | Lower threshold (more sensitive) |
| OK | Start / Stop scanning |
| Back | Exit |

## Sub-GHz Detection

Scans 5 ISM bands via CC1101 (internal or external):
- 315 MHz — US car remotes, garage doors
- 390 MHz — Car key fobs
- 433.92 MHz — EU/US remotes, sensors, IoT
- 868.35 MHz — EU alarm systems, smart home
- 915 MHz — US ISM band, LoRa

Uses 16-sample rolling RSSI averages. Flags jamming after 3 consecutive above-threshold readings.

## WiFi Detection

Communicates with an ESP32 WiFi dev board over UART (Marauder firmware). Monitors channels 1, 6, 11 for high noise floors, sudden AP loss, and deauth frames.

## BLE Streaming

Streams JSON scan data over BLE Serial at 500ms intervals. See the [main README](../README.md#ble-protocol) for protocol details.
