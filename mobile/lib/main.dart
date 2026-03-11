import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/models/jam_event.dart';
import 'data/repositories/event_log_repository.dart';
import 'data/services/notification_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for event persistence
  await Hive.initFlutter();
  Hive.registerAdapter(JamEventAdapter());
  await EventLogRepository.ensureInitialized();

  // Initialize local notifications
  await NotificationService.init();

  runApp(
    const ProviderScope(
      child: JammerMonitorApp(),
    ),
  );
}
