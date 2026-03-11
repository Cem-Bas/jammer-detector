import 'package:freezed_annotation/freezed_annotation.dart';

part 'wifi_channel.freezed.dart';
part 'wifi_channel.g.dart';

@freezed
class WifiChannel with _$WifiChannel {
  const factory WifiChannel({
    @JsonKey(name: 'c') required int channel,
    @JsonKey(name: 'n') required int noiseFloor,
    @JsonKey(name: 'a') required int apCount,
    @JsonKey(name: 'j') required int jammed,
  }) = _WifiChannel;

  factory WifiChannel.fromJson(Map<String, dynamic> json) =>
      _$WifiChannelFromJson(json);
}

extension WifiChannelX on WifiChannel {
  bool get isJammed => jammed != 0;

  String get label => 'Ch $channel';
}
