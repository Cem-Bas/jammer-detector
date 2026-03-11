import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/rssi_data_point.dart';
import 'scan_data_provider.dart';

/// Rolling window of RSSI data per band/channel, keyed by label string.
class RssiHistoryNotifier extends StateNotifier<Map<String, List<RssiDataPoint>>> {
  RssiHistoryNotifier() : super({});

  void addSnapshot(DateTime timestamp, Map<String, double> values) {
    final updated = Map<String, List<RssiDataPoint>>.from(state);

    for (final entry in values.entries) {
      final list = updated[entry.key] ?? [];
      list.add(RssiDataPoint(timestamp: timestamp, value: entry.value));

      // Trim to max data points
      if (list.length > AppConstants.chartMaxDataPoints) {
        list.removeRange(0, list.length - AppConstants.chartMaxDataPoints);
      }
      updated[entry.key] = list;
    }

    state = updated;
  }

  List<RssiDataPoint> getForKey(String key, {int? lastSeconds}) {
    final data = state[key] ?? [];
    if (lastSeconds == null) return data;

    final cutoff = DateTime.now().subtract(Duration(seconds: lastSeconds));
    return data.where((p) => p.timestamp.isAfter(cutoff)).toList();
  }

  void clear() => state = {};
}

final rssiHistoryProvider =
    StateNotifierProvider<RssiHistoryNotifier, Map<String, List<RssiDataPoint>>>(
  (ref) {
    final notifier = RssiHistoryNotifier();

    ref.listen(scanDataStreamProvider, (_, next) {
      next.whenData((snapshot) {
        final now = DateTime.now();
        final values = <String, double>{};

        for (final band in snapshot.subGhzBands) {
          values['${band.frequency} MHz'] = band.rssiAvg;
        }
        for (final ch in snapshot.wifiChannels) {
          values['Ch ${ch.channel}'] = ch.noiseFloor.toDouble();
        }

        notifier.addSnapshot(now, values);
      });
    });

    return notifier;
  },
);

/// Selected time range for chart display (in seconds)
final chartTimeRangeProvider = StateProvider<int>((ref) => 60);
