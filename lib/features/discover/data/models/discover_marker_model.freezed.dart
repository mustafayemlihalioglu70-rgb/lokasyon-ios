// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discover_marker_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DiscoverMarkerModel _$DiscoverMarkerModelFromJson(Map<String, dynamic> json) {
  return _DiscoverMarkerModel.fromJson(json);
}

/// @nodoc
mixin _$DiscoverMarkerModel {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;
  String get type =>
      throw _privateConstructorUsedError; // 'memory', 'event', 'business', 'sponsoredBusiness'
  String? get imageUrl => throw _privateConstructorUsedError;
  String get geohash => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime? get startAt => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime? get endAt => throw _privateConstructorUsedError;
  bool get isSponsored => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DiscoverMarkerModelCopyWith<DiscoverMarkerModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DiscoverMarkerModelCopyWith<$Res> {
  factory $DiscoverMarkerModelCopyWith(
          DiscoverMarkerModel value, $Res Function(DiscoverMarkerModel) then) =
      _$DiscoverMarkerModelCopyWithImpl<$Res, DiscoverMarkerModel>;
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      double latitude,
      double longitude,
      String type,
      String? imageUrl,
      String geohash,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime? createdAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime? startAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime? endAt,
      bool isSponsored});
}

/// @nodoc
class _$DiscoverMarkerModelCopyWithImpl<$Res, $Val extends DiscoverMarkerModel>
    implements $DiscoverMarkerModelCopyWith<$Res> {
  _$DiscoverMarkerModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? type = null,
    Object? imageUrl = freezed,
    Object? geohash = null,
    Object? createdAt = freezed,
    Object? startAt = freezed,
    Object? endAt = freezed,
    Object? isSponsored = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      geohash: null == geohash
          ? _value.geohash
          : geohash // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      startAt: freezed == startAt
          ? _value.startAt
          : startAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endAt: freezed == endAt
          ? _value.endAt
          : endAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isSponsored: null == isSponsored
          ? _value.isSponsored
          : isSponsored // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DiscoverMarkerModelImplCopyWith<$Res>
    implements $DiscoverMarkerModelCopyWith<$Res> {
  factory _$$DiscoverMarkerModelImplCopyWith(_$DiscoverMarkerModelImpl value,
          $Res Function(_$DiscoverMarkerModelImpl) then) =
      __$$DiscoverMarkerModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      double latitude,
      double longitude,
      String type,
      String? imageUrl,
      String geohash,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime? createdAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime? startAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime? endAt,
      bool isSponsored});
}

/// @nodoc
class __$$DiscoverMarkerModelImplCopyWithImpl<$Res>
    extends _$DiscoverMarkerModelCopyWithImpl<$Res, _$DiscoverMarkerModelImpl>
    implements _$$DiscoverMarkerModelImplCopyWith<$Res> {
  __$$DiscoverMarkerModelImplCopyWithImpl(_$DiscoverMarkerModelImpl _value,
      $Res Function(_$DiscoverMarkerModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? type = null,
    Object? imageUrl = freezed,
    Object? geohash = null,
    Object? createdAt = freezed,
    Object? startAt = freezed,
    Object? endAt = freezed,
    Object? isSponsored = null,
  }) {
    return _then(_$DiscoverMarkerModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      geohash: null == geohash
          ? _value.geohash
          : geohash // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      startAt: freezed == startAt
          ? _value.startAt
          : startAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endAt: freezed == endAt
          ? _value.endAt
          : endAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isSponsored: null == isSponsored
          ? _value.isSponsored
          : isSponsored // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DiscoverMarkerModelImpl implements _DiscoverMarkerModel {
  const _$DiscoverMarkerModelImpl(
      {required this.id,
      required this.title,
      required this.description,
      required this.latitude,
      required this.longitude,
      required this.type,
      this.imageUrl,
      required this.geohash,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      this.createdAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      this.startAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      this.endAt,
      this.isSponsored = false});

  factory _$DiscoverMarkerModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DiscoverMarkerModelImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final String type;
// 'memory', 'event', 'business', 'sponsoredBusiness'
  @override
  final String? imageUrl;
  @override
  final String geohash;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  final DateTime? createdAt;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  final DateTime? startAt;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  final DateTime? endAt;
  @override
  @JsonKey()
  final bool isSponsored;

  @override
  String toString() {
    return 'DiscoverMarkerModel(id: $id, title: $title, description: $description, latitude: $latitude, longitude: $longitude, type: $type, imageUrl: $imageUrl, geohash: $geohash, createdAt: $createdAt, startAt: $startAt, endAt: $endAt, isSponsored: $isSponsored)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DiscoverMarkerModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.geohash, geohash) || other.geohash == geohash) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.startAt, startAt) || other.startAt == startAt) &&
            (identical(other.endAt, endAt) || other.endAt == endAt) &&
            (identical(other.isSponsored, isSponsored) ||
                other.isSponsored == isSponsored));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      title,
      description,
      latitude,
      longitude,
      type,
      imageUrl,
      geohash,
      createdAt,
      startAt,
      endAt,
      isSponsored);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DiscoverMarkerModelImplCopyWith<_$DiscoverMarkerModelImpl> get copyWith =>
      __$$DiscoverMarkerModelImplCopyWithImpl<_$DiscoverMarkerModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DiscoverMarkerModelImplToJson(
      this,
    );
  }
}

abstract class _DiscoverMarkerModel implements DiscoverMarkerModel {
  const factory _DiscoverMarkerModel(
      {required final String id,
      required final String title,
      required final String description,
      required final double latitude,
      required final double longitude,
      required final String type,
      final String? imageUrl,
      required final String geohash,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      final DateTime? createdAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      final DateTime? startAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      final DateTime? endAt,
      final bool isSponsored}) = _$DiscoverMarkerModelImpl;

  factory _DiscoverMarkerModel.fromJson(Map<String, dynamic> json) =
      _$DiscoverMarkerModelImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  double get latitude;
  @override
  double get longitude;
  @override
  String get type;
  @override // 'memory', 'event', 'business', 'sponsoredBusiness'
  String? get imageUrl;
  @override
  String get geohash;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime? get createdAt;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime? get startAt;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime? get endAt;
  @override
  bool get isSponsored;
  @override
  @JsonKey(ignore: true)
  _$$DiscoverMarkerModelImplCopyWith<_$DiscoverMarkerModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
