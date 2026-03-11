// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subghz_band.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SubGhzBandImpl _$$SubGhzBandImplFromJson(Map<String, dynamic> json) =>
    _$SubGhzBandImpl(
      frequency: (json['f'] as num).toInt(),
      rssi: (json['r'] as num).toDouble(),
      rssiAvg: (json['a'] as num).toDouble(),
      peakRssi: (json['p'] as num).toDouble(),
      jammed: (json['j'] as num).toInt(),
    );

Map<String, dynamic> _$$SubGhzBandImplToJson(_$SubGhzBandImpl instance) =>
    <String, dynamic>{
      'f': instance.frequency,
      'r': instance.rssi,
      'a': instance.rssiAvg,
      'p': instance.peakRssi,
      'j': instance.jammed,
    };
