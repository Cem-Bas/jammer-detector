import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/providers/rssi_history_provider.dart';

class RssiLineChart extends ConsumerWidget {
  const RssiLineChart({super.key});

  static const _lineColors = [
    Color(0xFF2196F3), // 315
    Color(0xFF4CAF50), // 390
    Color(0xFFFF9800), // 433
    Color(0xFF9C27B0), // 868
    Color(0xFFE91E63), // 915
    Color(0xFF00BCD4), // Ch1
    Color(0xFFFFEB3B), // Ch6
    Color(0xFF8BC34A), // Ch11
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(rssiHistoryProvider);
    final timeRange = ref.watch(chartTimeRangeProvider);
    final notifier = ref.read(rssiHistoryProvider.notifier);

    if (history.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(
          child: Text('Waiting for data...', style: TextStyle(color: Colors.white38)),
        ),
      );
    }

    final cutoff = DateTime.now().subtract(Duration(seconds: timeRange));
    final lines = <LineChartBarData>[];
    var colorIdx = 0;

    for (final entry in history.entries) {
      final points = notifier
          .getForKey(entry.key, lastSeconds: timeRange)
          .map((p) {
        final x = p.timestamp.difference(cutoff).inMilliseconds / 1000.0;
        return FlSpot(x, p.value);
      }).toList();

      if (points.isEmpty) {
        colorIdx++;
        continue;
      }

      lines.add(
        LineChartBarData(
          spots: points,
          isCurved: true,
          curveSmoothness: 0.2,
          color: _lineColors[colorIdx % _lineColors.length],
          barWidth: 1.5,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: false),
        ),
      );
      colorIdx++;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Text(
                'RSSI History',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  lineBarsData: lines,
                  minY: AppConstants.rssiFloor,
                  maxY: AppConstants.rssiCeil,
                  minX: 0,
                  maxX: timeRange.toDouble(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 20,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.white10,
                      strokeWidth: 0.5,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: timeRange / 4,
                        getTitlesWidget: (value, meta) {
                          final sec = value.toInt();
                          return Text(
                            '${sec}s',
                            style: const TextStyle(
                                fontSize: 9, color: Colors.white38),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: 20,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}',
                            style: const TextStyle(
                                fontSize: 9, color: Colors.white38),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: const LineTouchData(enabled: false),
                ),
                duration: const Duration(milliseconds: 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
