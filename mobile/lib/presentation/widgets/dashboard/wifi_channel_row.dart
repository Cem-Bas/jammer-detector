import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/wifi_channel.dart';
import 'rssi_bar.dart';

class WifiChannelRow extends StatelessWidget {
  final WifiChannel channel;
  final double threshold;

  const WifiChannelRow({
    super.key,
    required this.channel,
    required this.threshold,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              channel.label,
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
          ),
          Expanded(
            child: RssiBar(
              rssi: channel.noiseFloor.toDouble(),
              threshold: threshold,
              jammed: channel.isJammed,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 36,
            child: Text(
              '${channel.noiseFloor}',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                color: channel.isJammed
                    ? SignalColors.jammed
                    : SignalColors.forRssi(channel.noiseFloor.toDouble()),
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 32,
            child: Text(
              '${channel.apCount}AP',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 10, color: Colors.white54),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 16,
            child: channel.isJammed
                ? const Icon(Icons.warning_amber,
                    size: 14, color: SignalColors.jammed)
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}
