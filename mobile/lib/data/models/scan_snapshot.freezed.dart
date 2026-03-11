// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scan_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ScanSnapshot _$ScanSnapshotFromJson(Map<String, dynamic> json) {
  return _ScanSnapshot.fromJson(json);
}

/// @nodoc
mixin _$ScanSnapshot {
  @JsonKey(name: 't')
  int get tick => throw _privateConstructorUsedError;
  @JsonKey(name: 'sg')
  List<SubGhzBand> get subGhzBands => throw _privateConstructorUsedError;
  @JsonKey(name: 'wf')
  List<WifiChannel> get wifiChannels => throw _privateConstructorUsedError;
  @JsonKey(name: 'd')
  int get deauthCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'ta')
  int get totalAps => throw _privateConstructorUsedError;
  @JsonKey(name: 'st')
  int get subGhzThreshold => throw _privateConstructorUsedError;
  @JsonKey(name: 'wt')
  int get wifiThreshold => throw _privateConstructorUsedError;

  /// Serializes this ScanSnapshot to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ScanSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ScanSnapshotCopyWith<ScanSnapshot> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ScanSnapshotCopyWith<$Res> {
  factory $ScanSnapshotCopyWith(
          ScanSnapshot value, $Res Function(ScanSnapshot) then) =
      _$ScanSnapshotCopyWithImpl<$Res, ScanSnapshot>;
  @useResult
  $Res call(
      {@JsonKey(name: 't') int tick,
      @JsonKey(name: 'sg') List<SubGhzBand> subGhzBands,
      @JsonKey(name: 'wf') List<WifiChannel> wifiChannels,
      @JsonKey(name: 'd') int deauthCount,
      @JsonKey(name: 'ta') int totalAps,
      @JsonKey(name: 'st') int subGhzThreshold,
      @JsonKey(name: 'wt') int wifiThreshold});
}

/// @nodoc
class _$ScanSnapshotCopyWithImpl<$Res, $Val extends ScanSnapshot>
    implements $ScanSnapshotCopyWith<$Res> {
  _$ScanSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ScanSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tick = null,
    Object? subGhzBands = null,
    Object? wifiChannels = null,
    Object? deauthCount = null,
    Object? totalAps = null,
    Object? subGhzThreshold = null,
    Object? wifiThreshold = null,
  }) {
    return _then(_value.copyWith(
      tick: null == tick
          ? _value.tick
          : tick // ignore: cast_nullable_to_non_nullable
              as int,
      subGhzBands: null == subGhzBands
          ? _value.subGhzBands
          : subGhzBands // ignore: cast_nullable_to_non_nullable
              as List<SubGhzBand>,
      wifiChannels: null == wifiChannels
          ? _value.wifiChannels
          : wifiChannels // ignore: cast_nullable_to_non_nullable
              as List<WifiChannel>,
      deauthCount: null == deauthCount
          ? _value.deauthCount
          : deauthCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalAps: null == totalAps
          ? _value.totalAps
          : totalAps // ignore: cast_nullable_to_non_nullable
              as int,
      subGhzThreshold: null == subGhzThreshold
          ? _value.subGhzThreshold
          : subGhzThreshold // ignore: cast_nullable_to_non_nullable
              as int,
      wifiThreshold: null == wifiThreshold
          ? _value.wifiThreshold
          : wifiThreshold // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ScanSnapshotImplCopyWith<$Res>
    implements $ScanSnapshotCopyWith<$Res> {
  factory _$$ScanSnapshotImplCopyWith(
          _$ScanSnapshotImpl value, $Res Function(_$ScanSnapshotImpl) then) =
      __$$ScanSnapshotImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 't') int tick,
      @JsonKey(name: 'sg') List<SubGhzBand> subGhzBands,
      @JsonKey(name: 'wf') List<WifiChannel> wifiChannels,
      @JsonKey(name: 'd') int deauthCount,
      @JsonKey(name: 'ta') int totalAps,
      @JsonKey(name: 'st') int subGhzThreshold,
      @JsonKey(name: 'wt') int wifiThreshold});
}

/// @nodoc
class __$$ScanSnapshotImplCopyWithImpl<$Res>
    extends _$ScanSnapshotCopyWithImpl<$Res, _$ScanSnapshotImpl>
    implements _$$ScanSnapshotImplCopyWith<$Res> {
  __$$ScanSnapshotImplCopyWithImpl(
      _$ScanSnapshotImpl _value, $Res Function(_$ScanSnapshotImpl) _then)
      : super(_value, _then);

  /// Create a copy of ScanSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tick = null,
    Object? subGhzBands = null,
    Object? wifiChannels = null,
    Object? deauthCount = null,
    Object? totalAps = null,
    Object? subGhzThreshold = null,
    Object? wifiThreshold = null,
  }) {
    return _then(_$ScanSnapshotImpl(
      tick: null == tick
          ? _value.tick
          : tick // ignore: cast_nullable_to_non_nullable
              as int,
      subGhzBands: null == subGhzBands
          ? _value._subGhzBands
          : subGhzBands // ignore: cast_nullable_to_non_nullable
              as List<SubGhzBand>,
      wifiChannels: null == wifiChannels
          ? _value._wifiChannels
          : wifiChannels // ignore: cast_nullable_to_non_nullable
              as List<WifiChannel>,
      deauthCount: null == deauthCount
          ? _value.deauthCount
          : deauthCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalAps: null == totalAps
          ? _value.totalAps
          : totalAps // ignore: cast_nullable_to_non_nullable
              as int,
      subGhzThreshold: null == subGhzThreshold
          ? _value.subGhzThreshold
          : subGhzThreshold // ignore: cast_nullable_to_non_nullable
              as int,
      wifiThreshold: null == wifiThreshold
          ? _value.wifiThreshold
          : wifiThreshold // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ScanSnapshotImpl implements _ScanSnapshot {
  const _$ScanSnapshotImpl(
      {@JsonKey(name: 't') required this.tick,
      @JsonKey(name: 'sg') required final List<SubGhzBand> subGhzBands,
      @JsonKey(name: 'wf') required final List<WifiChannel> wifiChannels,
      @JsonKey(name: 'd') required this.deauthCount,
      @JsonKey(name: 'ta') required this.totalAps,
      @JsonKey(name: 'st') required this.subGhzThreshold,
      @JsonKey(name: 'wt') required this.wifiThreshold})
      : _subGhzBands = subGhzBands,
        _wifiChannels = wifiChannels;

  factory _$ScanSnapshotImpl.fromJson(Map<String, dynamic> json) =>
      _$$ScanSnapshotImplFromJson(json);

  @override
  @JsonKey(name: 't')
  final int tick;
  final List<SubGhzBand> _subGhzBands;
  @override
  @JsonKey(name: 'sg')
  List<SubGhzBand> get subGhzBands {
    if (_subGhzBands is EqualUnmodifiableListView) return _subGhzBands;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_subGhzBands);
  }

  final List<WifiChannel> _wifiChannels;
  @override
  @JsonKey(name: 'wf')
  List<WifiChannel> get wifiChannels {
    if (_wifiChannels is EqualUnmodifiableListView) return _wifiChannels;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_wifiChannels);
  }

  @override
  @JsonKey(name: 'd')
  final int deauthCount;
  @override
  @JsonKey(name: 'ta')
  final int totalAps;
  @override
  @JsonKey(name: 'st')
  final int subGhzThreshold;
  @override
  @JsonKey(name: 'wt')
  final int wifiThreshold;

  @override
  String toString() {
    return 'ScanSnapshot(tick: $tick, subGhzBands: $subGhzBands, wifiChannels: $wifiChannels, deauthCount: $deauthCount, totalAps: $totalAps, subGhzThreshold: $subGhzThreshold, wifiThreshold: $wifiThreshold)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ScanSnapshotImpl &&
            (identical(other.tick, tick) || other.tick == tick) &&
            const DeepCollectionEquality()
                .equals(other._subGhzBands, _subGhzBands) &&
            const DeepCollectionEquality()
                .equals(other._wifiChannels, _wifiChannels) &&
            (identical(other.deauthCount, deauthCount) ||
                other.deauthCount == deauthCount) &&
            (identical(other.totalAps, totalAps) ||
                other.totalAps == totalAps) &&
            (identical(other.subGhzThreshold, subGhzThreshold) ||
                other.subGhzThreshold == subGhzThreshold) &&
            (identical(other.wifiThreshold, wifiThreshold) ||
                other.wifiThreshold == wifiThreshold));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      tick,
      const DeepCollectionEquality().hash(_subGhzBands),
      const DeepCollectionEquality().hash(_wifiChannels),
      deauthCount,
      totalAps,
      subGhzThreshold,
      wifiThreshold);

  /// Create a copy of ScanSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ScanSnapshotImplCopyWith<_$ScanSnapshotImpl> get copyWith =>
      __$$ScanSnapshotImplCopyWithImpl<_$ScanSnapshotImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ScanSnapshotImplToJson(
      this,
    );
  }
}

abstract class _ScanSnapshot implements ScanSnapshot {
  const factory _ScanSnapshot(
          {@JsonKey(name: 't') required final int tick,
          @JsonKey(name: 'sg') required final List<SubGhzBand> subGhzBands,
          @JsonKey(name: 'wf') required final List<WifiChannel> wifiChannels,
          @JsonKey(name: 'd') required final int deauthCount,
          @JsonKey(name: 'ta') required final int totalAps,
          @JsonKey(name: 'st') required final int subGhzThreshold,
          @JsonKey(name: 'wt') required final int wifiThreshold}) =
      _$ScanSnapshotImpl;

  factory _ScanSnapshot.fromJson(Map<String, dynamic> json) =
      _$ScanSnapshotImpl.fromJson;

  @override
  @JsonKey(name: 't')
  int get tick;
  @override
  @JsonKey(name: 'sg')
  List<SubGhzBand> get subGhzBands;
  @override
  @JsonKey(name: 'wf')
  List<WifiChannel> get wifiChannels;
  @override
  @JsonKey(name: 'd')
  int get deauthCount;
  @override
  @JsonKey(name: 'ta')
  int get totalAps;
  @override
  @JsonKey(name: 'st')
  int get subGhzThreshold;
  @override
  @JsonKey(name: 'wt')
  int get wifiThreshold;

  /// Create a copy of ScanSnapshot
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ScanSnapshotImplCopyWith<_$ScanSnapshotImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
