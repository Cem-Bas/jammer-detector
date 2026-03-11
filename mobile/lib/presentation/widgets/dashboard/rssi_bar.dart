import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';

class RssiBar extends StatelessWidget {
  final double rssi;
  final double? threshold;
  final bool jammed;

  const RssiBar({
    super.key,
    required this.rssi,
    this.threshold,
    this.jammed = false,
  });

  double _normalize(double value) {
    return ((value - AppConstants.rssiFloor) /
            (AppConstants.rssiCeil - AppConstants.rssiFloor))
        .clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final fill = _normalize(rssi);
    final color = jammed ? SignalColors.jammed : SignalColors.forRssi(rssi);

    return SizedBox(
      height: 12,
      child: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          // Fill
          FractionallySizedBox(
            widthFactor: fill,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          // Threshold marker
          if (threshold != null)
            Positioned(
              left: _normalize(threshold!) *
                  (MediaQuery.of(context).size.width - 120),
              top: 0,
              bottom: 0,
              child: Container(
                width: 2,
                color: Colors.white54,
              ),
            ),
        ],
      ),
    );
  }
}
