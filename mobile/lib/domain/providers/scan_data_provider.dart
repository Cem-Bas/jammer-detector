import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/scan_snapshot.dart';
import '../../data/services/data_parser.dart';
import 'ble_provider.dart';

final scanDataStreamProvider = StreamProvider<ScanSnapshot>((ref) {
  debugPrint('[ScanProv] scanDataStreamProvider created, subscribing to dataStream');
  final service = ref.watch(bleServiceProvider);
  int count = 0;
  return service.dataStream.map((line) {
    count++;
    if (count <= 3) {
      debugPrint('[ScanProv] Raw line #$count: ${line.length > 80 ? '${line.substring(0, 80)}...' : line}');
    }
    return DataParser.parse(line);
  }).where(
    (snapshot) => snapshot != null,
  ).cast<ScanSnapshot>();
});

final latestScanProvider = StateProvider<ScanSnapshot?>((ref) {
  debugPrint('[ScanProv] latestScanProvider created, listening to stream');
  ref.listen(scanDataStreamProvider, (_, next) {
    next.whenData((snapshot) {
      debugPrint('[ScanProv] Got snapshot tick=${snapshot.tick}');
      ref.controller.state = snapshot;
    });
    next.whenOrNull(
      error: (e, st) => debugPrint('[ScanProv] Stream error: $e'),
    );
  });
  return null;
});
