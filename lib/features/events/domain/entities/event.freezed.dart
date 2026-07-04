// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Event {
  String get id => throw _privateConstructorUsedError;
  String get hostId => throw _privateConstructorUsedError;
  String get hostName => throw _privateConstructorUsedError;
  String? get hostAvatarUrl => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String get country => throw _privateConstructorUsedError;
  DateTime get startAt => throw _privateConstructorUsedError;
  DateTime get endAt => throw _privateConstructorUsedError;
  String get visibility =>
      throw _privateConstructorUsedError; // 'public' | 'private'
  int get capacity => throw _privateConstructorUsedError;
  int get participantCount => throw _privateConstructorUsedError;
  String get status =>
      throw _privateConstructorUsedError; // 'active' | 'ended' | 'cancelled'
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  bool get isMockLocation => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $EventCopyWith<Event> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EventCopyWith<$Res> {
  factory $EventCopyWith(Event value, $Res Function(Event) then) =
      _$EventCopyWithImpl<$Res, Event>;
  @useResult
  $Res call(
      {String id,
      String hostId,
      String hostName,
      String? hostAvatarUrl,
      String title,
      String description,
      double latitude,
      double longitude,
      String city,
      String country,
      DateTime startAt,
      DateTime endAt,
      String visibility,
      int capacity,
      int participantCount,
      String status,
      DateTime createdAt,
      DateTime updatedAt,
      bool isMockLocation});
}

/// @nodoc
class _$EventCopyWithImpl<$Res, $Val extends Event>
    implements $EventCopyWith<$Res> {
  _$EventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? hostId = null,
    Object? hostName = null,
    Object? hostAvatarUrl = freezed,
    Object? title = null,
    Object? description = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? city = null,
    Object? country = null,
    Object? startAt = null,
    Object? endAt = null,
    Object? visibility = null,
    Object? capacity = null,
    Object? participantCount = null,
    Object? status = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? isMockLocation = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      hostId: null == hostId
          ? _value.hostId
          : hostId // ignore: cast_nullable_to_non_nullable
              as String,
      hostName: null == hostName
          ? _value.hostName
          : hostName // ignore: cast_nullable_to_non_nullable
              as String,
      hostAvatarUrl: freezed == hostAvatarUrl
          ? _value.hostAvatarUrl
          : hostAvatarUrl // ignore: cast_nullable_to_non_nullable
              as String?,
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
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      country: null == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String,
      startAt: null == startAt
          ? _value.startAt
          : startAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endAt: null == endAt
          ? _value.endAt
          : endAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      visibility: null == visibility
          ? _value.visibility
          : visibility // ignore: cast_nullable_to_non_nullable
              as String,
      capacity: null == capacity
          ? _value.capacity
          : capacity // ignore: cast_nullable_to_non_nullable
              as int,
      participantCount: null == participantCount
          ? _value.participantCount
          : participantCount // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isMockLocation: null == isMockLocation
          ? _value.isMockLocation
          : isMockLocation // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EventImplCopyWith<$Res> implements $EventCopyWith<$Res> {
  factory _$$EventImplCopyWith(
          _$EventImpl value, $Res Function(_$EventImpl) then) =
      __$$EventImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String hostId,
      String hostName,
      String? hostAvatarUrl,
      String title,
      String description,
      double latitude,
      double longitude,
      String city,
      String country,
      DateTime startAt,
      DateTime endAt,
      String visibility,
      int capacity,
      int participantCount,
      String status,
      DateTime createdAt,
      DateTime updatedAt,
      bool isMockLocation});
}

/// @nodoc
class __$$EventImplCopyWithImpl<$Res>
    extends _$EventCopyWithImpl<$Res, _$EventImpl>
    implements _$$EventImplCopyWith<$Res> {
  __$$EventImplCopyWithImpl(
      _$EventImpl _value, $Res Function(_$EventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? hostId = null,
    Object? hostName = null,
    Object? hostAvatarUrl = freezed,
    Object? title = null,
    Object? description = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? city = null,
    Object? country = null,
    Object? startAt = null,
    Object? endAt = null,
    Object? visibility = null,
    Object? capacity = null,
    Object? participantCount = null,
    Object? status = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? isMockLocation = null,
  }) {
    return _then(_$EventImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      hostId: null == hostId
          ? _value.hostId
          : hostId // ignore: cast_nullable_to_non_nullable
              as String,
      hostName: null == hostName
          ? _value.hostName
          : hostName // ignore: cast_nullable_to_non_nullable
              as String,
      hostAvatarUrl: freezed == hostAvatarUrl
          ? _value.hostAvatarUrl
          : hostAvatarUrl // ignore: cast_nullable_to_non_nullable
              as String?,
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
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      country: null == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String,
      startAt: null == startAt
          ? _value.startAt
          : startAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endAt: null == endAt
          ? _value.endAt
          : endAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      visibility: null == visibility
          ? _value.visibility
          : visibility // ignore: cast_nullable_to_non_nullable
              as String,
      capacity: null == capacity
          ? _value.capacity
          : capacity // ignore: cast_nullable_to_non_nullable
              as int,
      participantCount: null == participantCount
          ? _value.participantCount
          : participantCount // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isMockLocation: null == isMockLocation
          ? _value.isMockLocation
          : isMockLocation // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$EventImpl implements _Event {
  const _$EventImpl(
      {required this.id,
      required this.hostId,
      required this.hostName,
      this.hostAvatarUrl,
      required this.title,
      required this.description,
      required this.latitude,
      required this.longitude,
      required this.city,
      required this.country,
      required this.startAt,
      required this.endAt,
      required this.visibility,
      required this.capacity,
      required this.participantCount,
      required this.status,
      required this.createdAt,
      required this.updatedAt,
      this.isMockLocation = false});

  @override
  final String id;
  @override
  final String hostId;
  @override
  final String hostName;
  @override
  final String? hostAvatarUrl;
  @override
  final String title;
  @override
  final String description;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final String city;
  @override
  final String country;
  @override
  final DateTime startAt;
  @override
  final DateTime endAt;
  @override
  final String visibility;
// 'public' | 'private'
  @override
  final int capacity;
  @override
  final int participantCount;
  @override
  final String status;
// 'active' | 'ended' | 'cancelled'
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final bool isMockLocation;

  @override
  String toString() {
    return 'Event(id: $id, hostId: $hostId, hostName: $hostName, hostAvatarUrl: $hostAvatarUrl, title: $title, description: $description, latitude: $latitude, longitude: $longitude, city: $city, country: $country, startAt: $startAt, endAt: $endAt, visibility: $visibility, capacity: $capacity, participantCount: $participantCount, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, isMockLocation: $isMockLocation)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EventImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.hostId, hostId) || other.hostId == hostId) &&
            (identical(other.hostName, hostName) ||
                other.hostName == hostName) &&
            (identical(other.hostAvatarUrl, hostAvatarUrl) ||
                other.hostAvatarUrl == hostAvatarUrl) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.country, country) || other.country == country) &&
            (identical(other.startAt, startAt) || other.startAt == startAt) &&
            (identical(other.endAt, endAt) || other.endAt == endAt) &&
            (identical(other.visibility, visibility) ||
                other.visibility == visibility) &&
            (identical(other.capacity, capacity) ||
                other.capacity == capacity) &&
            (identical(other.participantCount, participantCount) ||
                other.participantCount == participantCount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.isMockLocation, isMockLocation) ||
                other.isMockLocation == isMockLocation));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        hostId,
        hostName,
        hostAvatarUrl,
        title,
        description,
        latitude,
        longitude,
        city,
        country,
        startAt,
        endAt,
        visibility,
        capacity,
        participantCount,
        status,
        createdAt,
        updatedAt,
        isMockLocation
      ]);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EventImplCopyWith<_$EventImpl> get copyWith =>
      __$$EventImplCopyWithImpl<_$EventImpl>(this, _$identity);
}

abstract class _Event implements Event {
  const factory _Event(
      {required final String id,
      required final String hostId,
      required final String hostName,
      final String? hostAvatarUrl,
      required final String title,
      required final String description,
      required final double latitude,
      required final double longitude,
      required final String city,
      required final String country,
      required final DateTime startAt,
      required final DateTime endAt,
      required final String visibility,
      required final int capacity,
      required final int participantCount,
      required final String status,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final bool isMockLocation}) = _$EventImpl;

  @override
  String get id;
  @override
  String get hostId;
  @override
  String get hostName;
  @override
  String? get hostAvatarUrl;
  @override
  String get title;
  @override
  String get description;
  @override
  double get latitude;
  @override
  double get longitude;
  @override
  String get city;
  @override
  String get country;
  @override
  DateTime get startAt;
  @override
  DateTime get endAt;
  @override
  String get visibility;
  @override // 'public' | 'private'
  int get capacity;
  @override
  int get participantCount;
  @override
  String get status;
  @override // 'active' | 'ended' | 'cancelled'
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  bool get isMockLocation;
  @override
  @JsonKey(ignore: true)
  _$$EventImplCopyWith<_$EventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
