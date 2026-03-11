import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/subghz_band.dart';
import 'rssi_bar.dart';

class BandRow extends StatelessWidget {
  final SubGhzBand band;
  final double threshold;

  const BandRow({
    super.key,
    required this.band,
    required this.threshold,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              band.label,
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
          ),
          Expanded(
            child: RssiBar(
              rssi: band.rssiAvg,
              threshold: threshold,
              jammed: band.isJammed,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 42,
            child: Text(
              '${band.rssiAvg.toInt()}',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                color: band.isJammed
                    ? SignalColors.jammed
                    : SignalColors.forRssi(band.rssiAvg),
              ),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 16,
            child: band.isJammed
                ? const Icon(Icons.warning_amber, size: 14, color: SignalColors.jammed)
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}
