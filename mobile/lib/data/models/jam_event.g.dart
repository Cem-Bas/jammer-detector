// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jam_event.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class JamEventAdapter extends TypeAdapter<JamEvent> {
  @override
  final int typeId = 0;

  @override
  JamEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JamEvent(
      timestamp: fields[0] as DateTime,
      type: fields[1] as String,
      band: fields[2] as String,
      rssi: fields[3] as double,
      threshold: fields[4] as double,
    );
  }

  @override
  void write(BinaryWriter writer, JamEvent obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.timestamp)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.band)
      ..writeByte(3)
      ..write(obj.rssi)
      ..writeByte(4)
      ..write(obj.threshold);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JamEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
