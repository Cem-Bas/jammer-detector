import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import 'ble_provider.dart';

final subGhzThresholdProvider = StateProvider<double>((ref) {
  return AppConstants.defaultSubGhzThreshold;
});

final wifiThresholdProvider = StateProvider<double>((ref) {
  return AppConstants.defaultWifiThreshold;
});

/// Send threshold command to Flipper via BLE
Future<void> sendSubGhzThreshold(WidgetRef ref, double value) async {
  ref.read(subGhzThresholdProvider.notifier).state = value;
  final service = ref.read(bleServiceProvider);
  await service.sendCommand('T:${value.toInt()}');
}

Future<void> sendWifiThreshold(WidgetRef ref, double value) async {
  ref.read(wifiThresholdProvider.notifier).state = value;
  final service = ref.read(bleServiceProvider);
  await service.sendCommand('W:${value.toInt()}');
}
