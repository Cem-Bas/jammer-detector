import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../data/models/jam_event.dart';

class EventListTile extends StatelessWidget {
  final JamEvent event;

  const EventListTile({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final isSubGhz = event.type == 'subghz';
    final timeStr = DateFormat('HH:mm:ss').format(event.timestamp);
    final dateStr = DateFormat('MMM d').format(event.timestamp);

    return ListTile(
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: Colors.red.withValues(alpha: 0.15),
        child: Icon(
          isSubGhz ? Icons.radio : Icons.wifi,
          size: 18,
          color: Colors.red,
        ),
      ),
      title: Text(
        '${isSubGhz ? 'Sub-GHz' : 'WiFi'} Jam - ${event.band}',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        'RSSI: ${event.rssi.toInt()} dB (threshold: ${event.threshold.toInt()} dB)',
        style: const TextStyle(fontSize: 12, color: Colors.white54),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(timeStr,
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
          Text(dateStr,
              style: const TextStyle(fontSize: 10, color: Colors.white38)),
        ],
      ),
    );
  }
}
