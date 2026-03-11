import 'package:flutter/material.dart';
import '../../../data/models/scan_snapshot.dart';

class JamAlertBanner extends StatefulWidget {
  final ScanSnapshot snapshot;

  const JamAlertBanner({super.key, required this.snapshot});

  @override
  State<JamAlertBanner> createState() => _JamAlertBannerState();
}

class _JamAlertBannerState extends State<JamAlertBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _opacity = Tween(begin: 0.6, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.snapshot.hasAnyJam) return const SizedBox.shrink();

    final count = widget.snapshot.subGhzJamCount + widget.snapshot.wifiJamCount;
    final types = <String>[];
    if (widget.snapshot.hasSubGhzJam) types.add('Sub-GHz');
    if (widget.snapshot.hasWifiJam) types.add('WiFi');

    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.red.withValues(alpha: _opacity.value * 0.3),
          child: Row(
            children: [
              const Icon(Icons.warning_rounded, color: Colors.red, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'JAMMING DETECTED - $count band(s): ${types.join(' + ')}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
