// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wifi_channel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$WifiChannelImpl _$$WifiChannelImplFromJson(Map<String, dynamic> json) =>
    _$WifiChannelImpl(
      channel: (json['c'] as num).toInt(),
      noiseFloor: (json['n'] as num).toInt(),
      apCount: (json['a'] as num).toInt(),
      jammed: (json['j'] as num).toInt(),
    );

Map<String, dynamic> _$$WifiChannelImplToJson(_$WifiChannelImpl instance) =>
    <String, dynamic>{
      'c': instance.channel,
      'n': instance.noiseFloor,
      'a': instance.apCount,
      'j': instance.jammed,
    };
