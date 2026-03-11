import 'package:freezed_annotation/freezed_annotation.dart';
import 'subghz_band.dart';
import 'wifi_channel.dart';

part 'scan_snapshot.freezed.dart';
part 'scan_snapshot.g.dart';

@freezed
class ScanSnapshot with _$ScanSnapshot {
  const factory ScanSnapshot({
    @JsonKey(name: 't') required int tick,
    @JsonKey(name: 'sg') required List<SubGhzBand> subGhzBands,
    @JsonKey(name: 'wf') required List<WifiChannel> wifiChannels,
    @JsonKey(name: 'd') required int deauthCount,
    @JsonKey(name: 'ta') required int totalAps,
    @JsonKey(name: 'st') required int subGhzThreshold,
    @JsonKey(name: 'wt') required int wifiThreshold,
  }) = _ScanSnapshot;

  factory ScanSnapshot.fromJson(Map<String, dynamic> json) =>
      _$ScanSnapshotFromJson(json);
}

extension ScanSnapshotX on ScanSnapshot {
  bool get hasSubGhzJam => subGhzBands.any((b) => b.isJammed);
  bool get hasWifiJam => wifiChannels.any((c) => c.isJammed);
  bool get hasAnyJam => hasSubGhzJam || hasWifiJam;

  int get subGhzJamCount => subGhzBands.where((b) => b.isJammed).length;
  int get wifiJamCount => wifiChannels.where((c) => c.isJammed).length;
}
