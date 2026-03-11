import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/services/ble_service.dart';
import '../../../domain/providers/ble_provider.dart';
import 'device_scanner_sheet.dart';

class ConnectButton extends ConsumerWidget {
  const ConnectButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connState = ref.watch(bleConnectionStateProvider);
    return _buildButton(context, ref, connState);
  }

  Widget _buildButton(
      BuildContext context, WidgetRef ref, BleConnectionState state) {
    switch (state) {
      case BleConnectionState.connected:
        return FilledButton.tonalIcon(
          onPressed: () => ref.read(bleServiceProvider).disconnect(),
          icon: const Icon(Icons.bluetooth_disabled),
          label: const Text('Disconnect'),
        );
      case BleConnectionState.connecting:
      case BleConnectionState.scanning:
        return FilledButton.tonalIcon(
          onPressed: null,
          icon: const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: Text(state == BleConnectionState.scanning
              ? 'Scanning...'
              : 'Connecting...'),
        );
      case BleConnectionState.disconnected:
        return FilledButton.icon(
          onPressed: () => _showDeviceScanner(context, ref),
          icon: const Icon(Icons.bluetooth_searching),
          label: const Text('Connect'),
        );
    }
  }

  void _showDeviceScanner(BuildContext context, WidgetRef ref) {
    ref.read(bleServiceProvider).startScan();
    showModalBottomSheet(
      context: context,
      builder: (_) => const DeviceScannerSheet(),
    );
  }
}
