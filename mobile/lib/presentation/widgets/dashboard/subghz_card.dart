import 'package:flutter/material.dart';
import '../../../data/models/scan_snapshot.dart';
import 'band_row.dart';

class SubGhzCard extends StatelessWidget {
  final ScanSnapshot snapshot;

  const SubGhzCard({super.key, required this.snapshot});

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
                const Icon(Icons.radio, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Sub-GHz',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'Thr: ${snapshot.subGhzThreshold} dB',
                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                ),
              ],
            ),
            const Divider(height: 12),
            ...snapshot.subGhzBands.map(
              (band) => BandRow(
                band: band,
                threshold: snapshot.subGhzThreshold.toDouble(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
