import 'package:flutter/material.dart';
import '../../../data/models/scan_snapshot.dart';
import 'wifi_channel_row.dart';

class WifiCard extends StatelessWidget {
  final ScanSnapshot snapshot;

  const WifiCard({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.wifi, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'WiFi 2.4 GHz',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'Thr: ${snapshot.wifiThreshold} dB',
                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                ),
              ],
            ),
            const Divider(height: 12),
            ...snapshot.wifiChannels.map(
              (ch) => WifiChannelRow(
                channel: ch,
                threshold: snapshot.wifiThreshold.toDouble(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _InfoChip(
                  icon: Icons.shield_outlined,
                  label: 'Deauth',
                  value: '${snapshot.deauthCount}',
                  alert: snapshot.deauthCount > 0,
                ),
                const SizedBox(width: 12),
                _InfoChip(
                  icon: Icons.cell_tower,
                  label: 'APs',
                  value: '${snapshot.totalAps}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool alert;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
    this.alert = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: alert ? Colors.red.withValues(alpha: 0.15) : Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: alert ? Colors.red : Colors.white54),
          const SizedBox(width: 4),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 11,
              color: alert ? Colors.red : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
