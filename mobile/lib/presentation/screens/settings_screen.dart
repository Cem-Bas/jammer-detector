import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../data/services/ble_service.dart';
import '../../domain/providers/ble_provider.dart';
import '../../domain/providers/jam_detection_provider.dart';
import '../../domain/providers/threshold_provider.dart';
import '../widgets/connection/connect_button.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subGhzThr = ref.watch(subGhzThresholdProvider);
    final wifiThr = ref.watch(wifiThresholdProvider);
    final notifEnabled = ref.watch(notificationsEnabledProvider);
    final bleState = ref.watch(bleConnectionStateProvider);
    final isConnected = bleState == BleConnectionState.connected;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Connection section
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('BLE Connection',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const ConnectButton(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Sub-GHz threshold
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.radio, size: 18),
                    const SizedBox(width: 8),
                    const Text('Sub-GHz Threshold',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${subGhzThr.toInt()} dB',
                    style:
                        const TextStyle(fontSize: 24, fontFamily: 'monospace')),
                Slider(
                  value: subGhzThr,
                  min: AppConstants.thresholdMin,
                  max: AppConstants.thresholdMax,
                  divisions: ((AppConstants.thresholdMax -
                              AppConstants.thresholdMin) /
                          AppConstants.thresholdStep)
                      .toInt(),
                  label: '${subGhzThr.toInt()} dB',
                  onChanged: isConnected
                      ? (v) => sendSubGhzThreshold(ref, v)
                      : null,
                ),
                const Text(
                  'Lower = more sensitive. Sent to Flipper when connected.',
                  style: TextStyle(fontSize: 11, color: Colors.white38),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // WiFi threshold
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wifi, size: 18),
                    const SizedBox(width: 8),
                    const Text('WiFi Threshold',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${wifiThr.toInt()} dB',
                    style:
                        const TextStyle(fontSize: 24, fontFamily: 'monospace')),
                Slider(
                  value: wifiThr,
                  min: AppConstants.thresholdMin,
                  max: AppConstants.thresholdMax,
                  divisions: ((AppConstants.thresholdMax -
                              AppConstants.thresholdMin) /
                          AppConstants.thresholdStep)
                      .toInt(),
                  label: '${wifiThr.toInt()} dB',
                  onChanged:
                      isConnected ? (v) => sendWifiThreshold(ref, v) : null,
                ),
                const Text(
                  'Lower = more sensitive. Sent to Flipper when connected.',
                  style: TextStyle(fontSize: 11, color: Colors.white38),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Notifications
        Card(
          child: SwitchListTile(
            title: const Text('Push Notifications'),
            subtitle: const Text('Alert when jamming is detected'),
            value: notifEnabled,
            onChanged: (v) {
              ref.read(notificationsEnabledProvider.notifier).state = v;
              ref
                  .read(jamDetectionProvider.notifier)
                  .setNotificationsEnabled(v);
            },
          ),
        ),
        const SizedBox(height: 8),

        // About
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('About',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Jammer Monitor v1.0.0',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 4),
                const Text(
                  'Companion app for Flipper Zero Jammer Detector.\n'
                  'Streams scan data over BLE serial for real-time monitoring.',
                  style: TextStyle(fontSize: 12, color: Colors.white38),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
