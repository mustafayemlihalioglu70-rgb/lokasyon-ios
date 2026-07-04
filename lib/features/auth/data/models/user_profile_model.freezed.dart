// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserProfileModel _$UserProfileModelFromJson(Map<String, dynamic> json) {
  return _UserProfileModel.fromJson(json);
}

/// @nodoc
mixin _$UserProfileModel {
  String get uid => throw _privateConstructorUsedError;
  String get username => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  String? get avatarUrl => throw _privateConstructorUsedError;
  String? get avatarUrlThumbnail => throw _privateConstructorUsedError;
  String? get avatarUrlMedium => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  bool get emailVerified => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime get updatedAt => throw _privateConstructorUsedError;
  String? get bio => throw _privateConstructorUsedError;
  String? get country => throw _privateConstructorUsedError;
  int get followersCount => throw _privateConstructorUsedError;
  int get followingCount => throw _privateConstructorUsedError;
  int get memoryCount => throw _privateConstructorUsedError;
  int get eventCount => throw _privateConstructorUsedError;
  int get postCount => throw _privateConstructorUsedError;
  int get totalLikesReceived => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserProfileModelCopyWith<UserProfileModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserProfileModelCopyWith<$Res> {
  factory $UserProfileModelCopyWith(
          UserProfileModel value, $Res Function(UserProfileModel) then) =
      _$UserProfileModelCopyWithImpl<$Res, UserProfileModel>;
  @useResult
  $Res call(
      {String uid,
      String username,
      String displayName,
      String? avatarUrl,
      String? avatarUrlThumbnail,
      String? avatarUrlMedium,
      String city,
      String role,
      bool emailVerified,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime createdAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime updatedAt,
      String? bio,
      String? country,
      int followersCount,
      int followingCount,
      int memoryCount,
      int eventCount,
      int postCount,
      int totalLikesReceived});
}

/// @nodoc
class _$UserProfileModelCopyWithImpl<$Res, $Val extends UserProfileModel>
    implements $UserProfileModelCopyWith<$Res> {
  _$UserProfileModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? username = null,
    Object? displayName = null,
    Object? avatarUrl = freezed,
    Object? avatarUrlThumbnail = freezed,
    Object? avatarUrlMedium = freezed,
    Object? city = null,
    Object? role = null,
    Object? emailVerified = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? bio = freezed,
    Object? country = freezed,
    Object? followersCount = null,
    Object? followingCount = null,
    Object? memoryCount = null,
    Object? eventCount = null,
    Object? postCount = null,
    Object? totalLikesReceived = null,
  }) {
    return _then(_value.copyWith(
      uid: null == uid
          ? _value.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      username: null == username
          ? _value.username
          : username // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: null == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String,
      avatarUrl: freezed == avatarUrl
          ? _value.avatarUrl
          : avatarUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      avatarUrlThumbnail: freezed == avatarUrlThumbnail
          ? _value.avatarUrlThumbnail
          : avatarUrlThumbnail // ignore: cast_nullable_to_non_nullable
              as String?,
      avatarUrlMedium: freezed == avatarUrlMedium
          ? _value.avatarUrlMedium
          : avatarUrlMedium // ignore: cast_nullable_to_non_nullable
              as String?,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      emailVerified: null == emailVerified
          ? _value.emailVerified
          : emailVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      bio: freezed == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String?,
      country: freezed == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String?,
      followersCount: null == followersCount
          ? _value.followersCount
          : followersCount // ignore: cast_nullable_to_non_nullable
              as int,
      followingCount: null == followingCount
          ? _value.followingCount
          : followingCount // ignore: cast_nullable_to_non_nullable
              as int,
      memoryCount: null == memoryCount
          ? _value.memoryCount
          : memoryCount // ignore: cast_nullable_to_non_nullable
              as int,
      eventCount: null == eventCount
          ? _value.eventCount
          : eventCount // ignore: cast_nullable_to_non_nullable
              as int,
      postCount: null == postCount
          ? _value.postCount
          : postCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalLikesReceived: null == totalLikesReceived
          ? _value.totalLikesReceived
          : totalLikesReceived // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserProfileModelImplCopyWith<$Res>
    implements $UserProfileModelCopyWith<$Res> {
  factory _$$UserProfileModelImplCopyWith(_$UserProfileModelImpl value,
          $Res Function(_$UserProfileModelImpl) then) =
      __$$UserProfileModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String uid,
      String username,
      String displayName,
      String? avatarUrl,
      String? avatarUrlThumbnail,
      String? avatarUrlMedium,
      String city,
      String role,
      bool emailVerified,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime createdAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      DateTime updatedAt,
      String? bio,
      String? country,
      int followersCount,
      int followingCount,
      int memoryCount,
      int eventCount,
      int postCount,
      int totalLikesReceived});
}

/// @nodoc
class __$$UserProfileModelImplCopyWithImpl<$Res>
    extends _$UserProfileModelCopyWithImpl<$Res, _$UserProfileModelImpl>
    implements _$$UserProfileModelImplCopyWith<$Res> {
  __$$UserProfileModelImplCopyWithImpl(_$UserProfileModelImpl _value,
      $Res Function(_$UserProfileModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? username = null,
    Object? displayName = null,
    Object? avatarUrl = freezed,
    Object? avatarUrlThumbnail = freezed,
    Object? avatarUrlMedium = freezed,
    Object? city = null,
    Object? role = null,
    Object? emailVerified = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? bio = freezed,
    Object? country = freezed,
    Object? followersCount = null,
    Object? followingCount = null,
    Object? memoryCount = null,
    Object? eventCount = null,
    Object? postCount = null,
    Object? totalLikesReceived = null,
  }) {
    return _then(_$UserProfileModelImpl(
      uid: null == uid
          ? _value.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      username: null == username
          ? _value.username
          : username // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: null == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String,
      avatarUrl: freezed == avatarUrl
          ? _value.avatarUrl
          : avatarUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      avatarUrlThumbnail: freezed == avatarUrlThumbnail
          ? _value.avatarUrlThumbnail
          : avatarUrlThumbnail // ignore: cast_nullable_to_non_nullable
              as String?,
      avatarUrlMedium: freezed == avatarUrlMedium
          ? _value.avatarUrlMedium
          : avatarUrlMedium // ignore: cast_nullable_to_non_nullable
              as String?,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      emailVerified: null == emailVerified
          ? _value.emailVerified
          : emailVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      bio: freezed == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String?,
      country: freezed == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String?,
      followersCount: null == followersCount
          ? _value.followersCount
          : followersCount // ignore: cast_nullable_to_non_nullable
              as int,
      followingCount: null == followingCount
          ? _value.followingCount
          : followingCount // ignore: cast_nullable_to_non_nullable
              as int,
      memoryCount: null == memoryCount
          ? _value.memoryCount
          : memoryCount // ignore: cast_nullable_to_non_nullable
              as int,
      eventCount: null == eventCount
          ? _value.eventCount
          : eventCount // ignore: cast_nullable_to_non_nullable
              as int,
      postCount: null == postCount
          ? _value.postCount
          : postCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalLikesReceived: null == totalLikesReceived
          ? _value.totalLikesReceived
          : totalLikesReceived // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserProfileModelImpl implements _UserProfileModel {
  const _$UserProfileModelImpl(
      {required this.uid,
      required this.username,
      required this.displayName,
      this.avatarUrl,
      this.avatarUrlThumbnail,
      this.avatarUrlMedium,
      required this.city,
      required this.role,
      required this.emailVerified,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      required this.createdAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      required this.updatedAt,
      this.bio,
      this.country,
      this.followersCount = 0,
      this.followingCount = 0,
      this.memoryCount = 0,
      this.eventCount = 0,
      this.postCount = 0,
      this.totalLikesReceived = 0});

  factory _$UserProfileModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserProfileModelImplFromJson(json);

  @override
  final String uid;
  @override
  final String username;
  @override
  final String displayName;
  @override
  final String? avatarUrl;
  @override
  final String? avatarUrlThumbnail;
  @override
  final String? avatarUrlMedium;
  @override
  final String city;
  @override
  final String role;
  @override
  final bool emailVerified;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  final DateTime createdAt;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  final DateTime updatedAt;
  @override
  final String? bio;
  @override
  final String? country;
  @override
  @JsonKey()
  final int followersCount;
  @override
  @JsonKey()
  final int followingCount;
  @override
  @JsonKey()
  final int memoryCount;
  @override
  @JsonKey()
  final int eventCount;
  @override
  @JsonKey()
  final int postCount;
  @override
  @JsonKey()
  final int totalLikesReceived;

  @override
  String toString() {
    return 'UserProfileModel(uid: $uid, username: $username, displayName: $displayName, avatarUrl: $avatarUrl, avatarUrlThumbnail: $avatarUrlThumbnail, avatarUrlMedium: $avatarUrlMedium, city: $city, role: $role, emailVerified: $emailVerified, createdAt: $createdAt, updatedAt: $updatedAt, bio: $bio, country: $country, followersCount: $followersCount, followingCount: $followingCount, memoryCount: $memoryCount, eventCount: $eventCount, postCount: $postCount, totalLikesReceived: $totalLikesReceived)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserProfileModelImpl &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.username, username) ||
                other.username == username) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.avatarUrlThumbnail, avatarUrlThumbnail) ||
                other.avatarUrlThumbnail == avatarUrlThumbnail) &&
            (identical(other.avatarUrlMedium, avatarUrlMedium) ||
                other.avatarUrlMedium == avatarUrlMedium) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.emailVerified, emailVerified) ||
                other.emailVerified == emailVerified) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.country, country) || other.country == country) &&
            (identical(other.followersCount, followersCount) ||
                other.followersCount == followersCount) &&
            (identical(other.followingCount, followingCount) ||
                other.followingCount == followingCount) &&
            (identical(other.memoryCount, memoryCount) ||
                other.memoryCount == memoryCount) &&
            (identical(other.eventCount, eventCount) ||
                other.eventCount == eventCount) &&
            (identical(other.postCount, postCount) ||
                other.postCount == postCount) &&
            (identical(other.totalLikesReceived, totalLikesReceived) ||
                other.totalLikesReceived == totalLikesReceived));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        uid,
        username,
        displayName,
        avatarUrl,
        avatarUrlThumbnail,
        avatarUrlMedium,
        city,
        role,
        emailVerified,
        createdAt,
        updatedAt,
        bio,
        country,
        followersCount,
        followingCount,
        memoryCount,
        eventCount,
        postCount,
        totalLikesReceived
      ]);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserProfileModelImplCopyWith<_$UserProfileModelImpl> get copyWith =>
      __$$UserProfileModelImplCopyWithImpl<_$UserProfileModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserProfileModelImplToJson(
      this,
    );
  }
}

abstract class _UserProfileModel implements UserProfileModel {
  const factory _UserProfileModel(
      {required final String uid,
      required final String username,
      required final String displayName,
      final String? avatarUrl,
      final String? avatarUrlThumbnail,
      final String? avatarUrlMedium,
      required final String city,
      required final String role,
      required final bool emailVerified,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      required final DateTime createdAt,
      @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
      required final DateTime updatedAt,
      final String? bio,
      final String? country,
      final int followersCount,
      final int followingCount,
      final int memoryCount,
      final int eventCount,
      final int postCount,
      final int totalLikesReceived}) = _$UserProfileModelImpl;

  factory _UserProfileModel.fromJson(Map<String, dynamic> json) =
      _$UserProfileModelImpl.fromJson;

  @override
  String get uid;
  @override
  String get username;
  @override
  String get displayName;
  @override
  String? get avatarUrl;
  @override
  String? get avatarUrlThumbnail;
  @override
  String? get avatarUrlMedium;
  @override
  String get city;
  @override
  String get role;
  @override
  bool get emailVerified;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime get createdAt;
  @override
  @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
  DateTime get updatedAt;
  @override
  String? get bio;
  @override
  String? get country;
  @override
  int get followersCount;
  @override
  int get followingCount;
  @override
  int get memoryCount;
  @override
  int get eventCount;
  @override
  int get postCount;
  @override
  int get totalLikesReceived;
  @override
  @JsonKey(ignore: true)
  _$$UserProfileModelImplCopyWith<_$UserProfileModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
