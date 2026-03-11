// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subghz_band.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SubGhzBand _$SubGhzBandFromJson(Map<String, dynamic> json) {
  return _SubGhzBand.fromJson(json);
}

/// @nodoc
mixin _$SubGhzBand {
  @JsonKey(name: 'f')
  int get frequency => throw _privateConstructorUsedError;
  @JsonKey(name: 'r')
  double get rssi => throw _privateConstructorUsedError;
  @JsonKey(name: 'a')
  double get rssiAvg => throw _privateConstructorUsedError;
  @JsonKey(name: 'p')
  double get peakRssi => throw _privateConstructorUsedError;
  @JsonKey(name: 'j')
  int get jammed => throw _privateConstructorUsedError;

  /// Serializes this SubGhzBand to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SubGhzBand
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SubGhzBandCopyWith<SubGhzBand> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SubGhzBandCopyWith<$Res> {
  factory $SubGhzBandCopyWith(
          SubGhzBand value, $Res Function(SubGhzBand) then) =
      _$SubGhzBandCopyWithImpl<$Res, SubGhzBand>;
  @useResult
  $Res call(
      {@JsonKey(name: 'f') int frequency,
      @JsonKey(name: 'r') double rssi,
      @JsonKey(name: 'a') double rssiAvg,
      @JsonKey(name: 'p') double peakRssi,
      @JsonKey(name: 'j') int jammed});
}

/// @nodoc
class _$SubGhzBandCopyWithImpl<$Res, $Val extends SubGhzBand>
    implements $SubGhzBandCopyWith<$Res> {
  _$SubGhzBandCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SubGhzBand
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? frequency = null,
    Object? rssi = null,
    Object? rssiAvg = null,
    Object? peakRssi = null,
    Object? jammed = null,
  }) {
    return _then(_value.copyWith(
      frequency: null == frequency
          ? _value.frequency
          : frequency // ignore: cast_nullable_to_non_nullable
              as int,
      rssi: null == rssi
          ? _value.rssi
          : rssi // ignore: cast_nullable_to_non_nullable
              as double,
      rssiAvg: null == rssiAvg
          ? _value.rssiAvg
          : rssiAvg // ignore: cast_nullable_to_non_nullable
              as double,
      peakRssi: null == peakRssi
          ? _value.peakRssi
          : peakRssi // ignore: cast_nullable_to_non_nullable
              as double,
      jammed: null == jammed
          ? _value.jammed
          : jammed // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SubGhzBandImplCopyWith<$Res>
    implements $SubGhzBandCopyWith<$Res> {
  factory _$$SubGhzBandImplCopyWith(
          _$SubGhzBandImpl value, $Res Function(_$SubGhzBandImpl) then) =
      __$$SubGhzBandImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'f') int frequency,
      @JsonKey(name: 'r') double rssi,
      @JsonKey(name: 'a') double rssiAvg,
      @JsonKey(name: 'p') double peakRssi,
      @JsonKey(name: 'j') int jammed});
}

/// @nodoc
class __$$SubGhzBandImplCopyWithImpl<$Res>
    extends _$SubGhzBandCopyWithImpl<$Res, _$SubGhzBandImpl>
    implements _$$SubGhzBandImplCopyWith<$Res> {
  __$$SubGhzBandImplCopyWithImpl(
      _$SubGhzBandImpl _value, $Res Function(_$SubGhzBandImpl) _then)
      : super(_value, _then);

  /// Create a copy of SubGhzBand
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? frequency = null,
    Object? rssi = null,
    Object? rssiAvg = null,
    Object? peakRssi = null,
    Object? jammed = null,
  }) {
    return _then(_$SubGhzBandImpl(
      frequency: null == frequency
          ? _value.frequency
          : frequency // ignore: cast_nullable_to_non_nullable
              as int,
      rssi: null == rssi
          ? _value.rssi
          : rssi // ignore: cast_nullable_to_non_nullable
              as double,
      rssiAvg: null == rssiAvg
          ? _value.rssiAvg
          : rssiAvg // ignore: cast_nullable_to_non_nullable
              as double,
      peakRssi: null == peakRssi
          ? _value.peakRssi
          : peakRssi // ignore: cast_nullable_to_non_nullable
              as double,
      jammed: null == jammed
          ? _value.jammed
          : jammed // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SubGhzBandImpl implements _SubGhzBand {
  const _$SubGhzBandImpl(
      {@JsonKey(name: 'f') required this.frequency,
      @JsonKey(name: 'r') required this.rssi,
      @JsonKey(name: 'a') required this.rssiAvg,
      @JsonKey(name: 'p') required this.peakRssi,
      @JsonKey(name: 'j') required this.jammed});

  factory _$SubGhzBandImpl.fromJson(Map<String, dynamic> json) =>
      _$$SubGhzBandImplFromJson(json);

  @override
  @JsonKey(name: 'f')
  final int frequency;
  @override
  @JsonKey(name: 'r')
  final double rssi;
  @override
  @JsonKey(name: 'a')
  final double rssiAvg;
  @override
  @JsonKey(name: 'p')
  final double peakRssi;
  @override
  @JsonKey(name: 'j')
  final int jammed;

  @override
  String toString() {
    return 'SubGhzBand(frequency: $frequency, rssi: $rssi, rssiAvg: $rssiAvg, peakRssi: $peakRssi, jammed: $jammed)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SubGhzBandImpl &&
            (identical(other.frequency, frequency) ||
                other.frequency == frequency) &&
            (identical(other.rssi, rssi) || other.rssi == rssi) &&
            (identical(other.rssiAvg, rssiAvg) || other.rssiAvg == rssiAvg) &&
            (identical(other.peakRssi, peakRssi) ||
                other.peakRssi == peakRssi) &&
            (identical(other.jammed, jammed) || other.jammed == jammed));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, frequency, rssi, rssiAvg, peakRssi, jammed);

  /// Create a copy of SubGhzBand
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SubGhzBandImplCopyWith<_$SubGhzBandImpl> get copyWith =>
      __$$SubGhzBandImplCopyWithImpl<_$SubGhzBandImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SubGhzBandImplToJson(
      this,
    );
  }
}

abstract class _SubGhzBand implements SubGhzBand {
  const factory _SubGhzBand(
      {@JsonKey(name: 'f') required final int frequency,
      @JsonKey(name: 'r') required final double rssi,
      @JsonKey(name: 'a') required final double rssiAvg,
      @JsonKey(name: 'p') required final double peakRssi,
      @JsonKey(name: 'j') required final int jammed}) = _$SubGhzBandImpl;

  factory _SubGhzBand.fromJson(Map<String, dynamic> json) =
      _$SubGhzBandImpl.fromJson;

  @override
  @JsonKey(name: 'f')
  int get frequency;
  @override
  @JsonKey(name: 'r')
  double get rssi;
  @override
  @JsonKey(name: 'a')
  double get rssiAvg;
  @override
  @JsonKey(name: 'p')
  double get peakRssi;
  @override
  @JsonKey(name: 'j')
  int get jammed;

  /// Create a copy of SubGhzBand
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SubGhzBandImplCopyWith<_$SubGhzBandImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
