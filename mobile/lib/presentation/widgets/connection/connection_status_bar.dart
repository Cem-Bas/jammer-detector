import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/services/ble_service.dart';
import '../../../domain/providers/ble_provider.dart';

class ConnectionStatusBar extends ConsumerWidget {
  const ConnectionStatusBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connState = ref.watch(bleConnectionStateProvider);
    if (connState == BleConnectionState.connected) {
      return const SizedBox.shrink();
    }
    return _buildBar(context, connState);
  }

  Widget _buildBar(BuildContext context, BleConnectionState state) {
    final (color, icon, text) = switch (state) {
      BleConnectionState.connected => (
          Colors.green,
          Icons.bluetooth_connected,
          'Connected'
        ),
      BleConnectionState.connecting => (
          Colors.orange,
          Icons.bluetooth_searching,
          'Connecting...'
        ),
      BleConnectionState.scanning => (
          Colors.blue,
          Icons.bluetooth_searching,
          'Scanning...'
        ),
      BleConnectionState.disconnected => (
          Colors.red,
          Icons.bluetooth_disabled,
          'Disconnected'
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: color.withValues(alpha: 0.15),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
