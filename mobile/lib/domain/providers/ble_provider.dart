import 'dart:async';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/ble_service.dart';

final bleServiceProvider = Provider<BleService>((ref) {
  final service = BleService();
  ref.onDispose(() => service.dispose());
  return service;
});

final bleConnectionStateProvider =
    StateNotifierProvider<_BleStateNotifier, BleConnectionState>((ref) {
  final service = ref.read(bleServiceProvider);
  return _BleStateNotifier(service);
});

class _BleStateNotifier extends StateNotifier<BleConnectionState> {
  late final StreamSubscription<BleConnectionState> _sub;

  _BleStateNotifier(BleService service)
      : super(service.currentState) {
    _sub = service.connectionState.listen((s) => state = s);
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final discoveredDevicesProvider =
    StreamProvider<List<DiscoveredDevice>>((ref) {
  final service = ref.read(bleServiceProvider);
  return service.discoveredDevices;
});
