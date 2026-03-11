// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wifi_channel.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

WifiChannel _$WifiChannelFromJson(Map<String, dynamic> json) {
  return _WifiChannel.fromJson(json);
}

/// @nodoc
mixin _$WifiChannel {
  @JsonKey(name: 'c')
  int get channel => throw _privateConstructorUsedError;
  @JsonKey(name: 'n')
  int get noiseFloor => throw _privateConstructorUsedError;
  @JsonKey(name: 'a')
  int get apCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'j')
  int get jammed => throw _privateConstructorUsedError;

  /// Serializes this WifiChannel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of WifiChannel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WifiChannelCopyWith<WifiChannel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WifiChannelCopyWith<$Res> {
  factory $WifiChannelCopyWith(
          WifiChannel value, $Res Function(WifiChannel) then) =
      _$WifiChannelCopyWithImpl<$Res, WifiChannel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'c') int channel,
      @JsonKey(name: 'n') int noiseFloor,
      @JsonKey(name: 'a') int apCount,
      @JsonKey(name: 'j') int jammed});
}

/// @nodoc
class _$WifiChannelCopyWithImpl<$Res, $Val extends WifiChannel>
    implements $WifiChannelCopyWith<$Res> {
  _$WifiChannelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WifiChannel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channel = null,
    Object? noiseFloor = null,
    Object? apCount = null,
    Object? jammed = null,
  }) {
    return _then(_value.copyWith(
      channel: null == channel
          ? _value.channel
          : channel // ignore: cast_nullable_to_non_nullable
              as int,
      noiseFloor: null == noiseFloor
          ? _value.noiseFloor
          : noiseFloor // ignore: cast_nullable_to_non_nullable
              as int,
      apCount: null == apCount
          ? _value.apCount
          : apCount // ignore: cast_nullable_to_non_nullable
              as int,
      jammed: null == jammed
          ? _value.jammed
          : jammed // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$WifiChannelImplCopyWith<$Res>
    implements $WifiChannelCopyWith<$Res> {
  factory _$$WifiChannelImplCopyWith(
          _$WifiChannelImpl value, $Res Function(_$WifiChannelImpl) then) =
      __$$WifiChannelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'c') int channel,
      @JsonKey(name: 'n') int noiseFloor,
      @JsonKey(name: 'a') int apCount,
      @JsonKey(name: 'j') int jammed});
}

/// @nodoc
class __$$WifiChannelImplCopyWithImpl<$Res>
    extends _$WifiChannelCopyWithImpl<$Res, _$WifiChannelImpl>
    implements _$$WifiChannelImplCopyWith<$Res> {
  __$$WifiChannelImplCopyWithImpl(
      _$WifiChannelImpl _value, $Res Function(_$WifiChannelImpl) _then)
      : super(_value, _then);

  /// Create a copy of WifiChannel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channel = null,
    Object? noiseFloor = null,
    Object? apCount = null,
    Object? jammed = null,
  }) {
    return _then(_$WifiChannelImpl(
      channel: null == channel
          ? _value.channel
          : channel // ignore: cast_nullable_to_non_nullable
              as int,
      noiseFloor: null == noiseFloor
          ? _value.noiseFloor
          : noiseFloor // ignore: cast_nullable_to_non_nullable
              as int,
      apCount: null == apCount
          ? _value.apCount
          : apCount // ignore: cast_nullable_to_non_nullable
              as int,
      jammed: null == jammed
          ? _value.jammed
          : jammed // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$WifiChannelImpl implements _WifiChannel {
  const _$WifiChannelImpl(
      {@JsonKey(name: 'c') required this.channel,
      @JsonKey(name: 'n') required this.noiseFloor,
      @JsonKey(name: 'a') required this.apCount,
      @JsonKey(name: 'j') required this.jammed});

  factory _$WifiChannelImpl.fromJson(Map<String, dynamic> json) =>
      _$$WifiChannelImplFromJson(json);

  @override
  @JsonKey(name: 'c')
  final int channel;
  @override
  @JsonKey(name: 'n')
  final int noiseFloor;
  @override
  @JsonKey(name: 'a')
  final int apCount;
  @override
  @JsonKey(name: 'j')
  final int jammed;

  @override
  String toString() {
    return 'WifiChannel(channel: $channel, noiseFloor: $noiseFloor, apCount: $apCount, jammed: $jammed)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WifiChannelImpl &&
            (identical(other.channel, channel) || other.channel == channel) &&
            (identical(other.noiseFloor, noiseFloor) ||
                other.noiseFloor == noiseFloor) &&
            (identical(other.apCount, apCount) || other.apCount == apCount) &&
            (identical(other.jammed, jammed) || other.jammed == jammed));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, channel, noiseFloor, apCount, jammed);

  /// Create a copy of WifiChannel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WifiChannelImplCopyWith<_$WifiChannelImpl> get copyWith =>
      __$$WifiChannelImplCopyWithImpl<_$WifiChannelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$WifiChannelImplToJson(
      this,
    );
  }
}

abstract class _WifiChannel implements WifiChannel {
  const factory _WifiChannel(
      {@JsonKey(name: 'c') required final int channel,
      @JsonKey(name: 'n') required final int noiseFloor,
      @JsonKey(name: 'a') required final int apCount,
      @JsonKey(name: 'j') required final int jammed}) = _$WifiChannelImpl;

  factory _WifiChannel.fromJson(Map<String, dynamic> json) =
      _$WifiChannelImpl.fromJson;

  @override
  @JsonKey(name: 'c')
  int get channel;
  @override
  @JsonKey(name: 'n')
  int get noiseFloor;
  @override
  @JsonKey(name: 'a')
  int get apCount;
  @override
  @JsonKey(name: 'j')
  int get jammed;

  /// Create a copy of WifiChannel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WifiChannelImplCopyWith<_$WifiChannelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
