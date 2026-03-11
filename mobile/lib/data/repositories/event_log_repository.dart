import 'package:hive_flutter/hive_flutter.dart';
import '../models/jam_event.dart';
import '../../core/constants/app_constants.dart';

class EventLogRepository {
  static const _boxName = 'jam_events';
  Box<JamEvent>? _box;

  Box<JamEvent> get box {
    _box ??= Hive.box<JamEvent>(_boxName);
    return _box!;
  }

  /// Must be called once at startup (before provider access)
  static Future<void> ensureInitialized() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<JamEvent>(_boxName);
    }
  }

  Future<void> addEvent(JamEvent event) async {
    await box.add(event);

    // Trim old events if over limit
    if (box.length > AppConstants.maxEventLogEntries) {
      final excess = box.length - AppConstants.maxEventLogEntries;
      for (var i = 0; i < excess; i++) {
        await box.deleteAt(0);
      }
    }
  }

  List<JamEvent> getAll() {
    return box.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  List<JamEvent> getByType(String type) {
    return box.values
        .where((e) => e.type == type)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  List<JamEvent> getByDateRange(DateTime start, DateTime end) {
    return box.values
        .where((e) => e.timestamp.isAfter(start) && e.timestamp.isBefore(end))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> clear() async {
    await box.clear();
  }

  int get count => box.length;
}
