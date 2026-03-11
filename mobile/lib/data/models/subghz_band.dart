import 'package:freezed_annotation/freezed_annotation.dart';

part 'subghz_band.freezed.dart';
part 'subghz_band.g.dart';

@freezed
class SubGhzBand with _$SubGhzBand {
  const factory SubGhzBand({
    @JsonKey(name: 'f') required int frequency,
    @JsonKey(name: 'r') required double rssi,
    @JsonKey(name: 'a') required double rssiAvg,
    @JsonKey(name: 'p') required double peakRssi,
    @JsonKey(name: 'j') required int jammed,
  }) = _SubGhzBand;

  factory SubGhzBand.fromJson(Map<String, dynamic> json) =>
      _$SubGhzBandFromJson(json);
}

extension SubGhzBandX on SubGhzBand {
  bool get isJammed => jammed != 0;

  String get label => '$frequency MHz';
}
