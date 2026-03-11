import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/jam_event.dart';
import '../../data/models/scan_snapshot.dart';
import '../../data/services/notification_service.dart';
import 'event_log_provider.dart';
import 'scan_data_provider.dart';

/// Edge-triggered jam detection — fires notification only on rising edge.
class JamDetectionNotifier extends StateNotifier<bool> {
  final Ref ref;
  bool _prevSubGhzJam = false;
  bool _prevWifiJam = false;
  bool _notificationsEnabled = true;

  JamDetectionNotifier(this.ref) : super(false) {
    ref.listen(scanDataStreamProvider, (_, next) {
      next.whenData((snapshot) {
        final subGhzJam = snapshot.hasSubGhzJam;
        final wifiJam = snapshot.hasWifiJam;

        // Rising edge for Sub-GHz
        if (subGhzJam && !_prevSubGhzJam) {
          _onJamDetected(
            type: 'subghz',
            snapshot: snapshot,
          );
        }

        // Rising edge for WiFi
        if (wifiJam && !_prevWifiJam) {
          _onJamDetected(
            type: 'wifi',
            snapshot: snapshot,
          );
        }

        _prevSubGhzJam = subGhzJam;
        _prevWifiJam = wifiJam;
        state = subGhzJam || wifiJam;
      });
    });
  }

  void _onJamDetected({
    required String type,
    required dynamic snapshot,
  }) {
    // Log event
    final repo = ref.read(eventLogRepositoryProvider);

    if (type == 'subghz') {
      for (final band in snapshot.subGhzBands) {
        if (band.isJammed) {
          repo.addEvent(JamEvent(
            timestamp: DateTime.now(),
            type: 'subghz',
            band: '${band.frequency} MHz',
            rssi: band.rssiAvg,
            threshold: snapshot.subGhzThreshold.toDouble(),
          ));
        }
      }
    } else {
      for (final ch in snapshot.wifiChannels) {
        if (ch.isJammed) {
          repo.addEvent(JamEvent(
            timestamp: DateTime.now(),
            type: 'wifi',
            band: 'Ch ${ch.channel}',
            rssi: ch.noiseFloor.toDouble(),
            threshold: snapshot.wifiThreshold.toDouble(),
          ));
        }
      }
    }

    // Push notification
    if (_notificationsEnabled) {
      final label = type == 'subghz' ? 'Sub-GHz' : 'WiFi';
      NotificationService.showJamAlert(
        title: 'Jamming Detected!',
        body: '$label jamming detected on ${type == 'subghz' ? snapshot.subGhzJamCount : snapshot.wifiJamCount} band(s)',
      );
    }
  }

  void setNotificationsEnabled(bool enabled) {
    _notificationsEnabled = enabled;
  }
}

final jamDetectionProvider =
    StateNotifierProvider<JamDetectionNotifier, bool>((ref) {
  return JamDetectionNotifier(ref);
});

final notificationsEnabledProvider = StateProvider<bool>((ref) => true);
