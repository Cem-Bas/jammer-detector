// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ScanSnapshotImpl _$$ScanSnapshotImplFromJson(Map<String, dynamic> json) =>
    _$ScanSnapshotImpl(
      tick: (json['t'] as num).toInt(),
      subGhzBands: (json['sg'] as List<dynamic>)
          .map((e) => SubGhzBand.fromJson(e as Map<String, dynamic>))
          .toList(),
      wifiChannels: (json['wf'] as List<dynamic>)
          .map((e) => WifiChannel.fromJson(e as Map<String, dynamic>))
          .toList(),
      deauthCount: (json['d'] as num).toInt(),
      totalAps: (json['ta'] as num).toInt(),
      subGhzThreshold: (json['st'] as num).toInt(),
      wifiThreshold: (json['wt'] as num).toInt(),
    );

Map<String, dynamic> _$$ScanSnapshotImplToJson(_$ScanSnapshotImpl instance) =>
    <String, dynamic>{
      't': instance.tick,
      'sg': instance.subGhzBands,
      'wf': instance.wifiChannels,
      'd': instance.deauthCount,
      'ta': instance.totalAps,
      'st': instance.subGhzThreshold,
      'wt': instance.wifiThreshold,
    };
