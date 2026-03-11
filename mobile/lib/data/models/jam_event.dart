import 'package:hive_flutter/hive_flutter.dart';

part 'jam_event.g.dart';

@HiveType(typeId: 0)
class JamEvent extends HiveObject {
  @HiveField(0)
  final DateTime timestamp;

  @HiveField(1)
  final String type; // 'subghz' or 'wifi'

  @HiveField(2)
  final String band; // e.g. '433 MHz' or 'Ch 6'

  @HiveField(3)
  final double rssi;

  @HiveField(4)
  final double threshold;

  JamEvent({
    required this.timestamp,
    required this.type,
    required this.band,
    required this.rssi,
    required this.threshold,
  });
}
