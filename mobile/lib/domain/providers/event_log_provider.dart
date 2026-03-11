import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/jam_event.dart';
import '../../data/repositories/event_log_repository.dart';

final eventLogRepositoryProvider = Provider<EventLogRepository>((ref) {
  return EventLogRepository();
});

final eventLogProvider = StateProvider<List<JamEvent>>((ref) {
  final repo = ref.watch(eventLogRepositoryProvider);
  return repo.getAll();
});

final eventFilterTypeProvider = StateProvider<String?>((ref) => null);
