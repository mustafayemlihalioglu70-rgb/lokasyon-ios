// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$UserIdentity {
  String get uid => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  bool get emailVerified => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $UserIdentityCopyWith<UserIdentity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserIdentityCopyWith<$Res> {
  factory $UserIdentityCopyWith(
          UserIdentity value, $Res Function(UserIdentity) then) =
      _$UserIdentityCopyWithImpl<$Res, UserIdentity>;
  @useResult
  $Res call({String uid, String role, bool emailVerified, DateTime createdAt});
}

/// @nodoc
class _$UserIdentityCopyWithImpl<$Res, $Val extends UserIdentity>
    implements $UserIdentityCopyWith<$Res> {
  _$UserIdentityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? role = null,
    Object? emailVerified = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      uid: null == uid
          ? _value.uid
          : uid // ignore: cast_nullable_to_non_nullable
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
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserIdentityImplCopyWith<$Res>
    implements $UserIdentityCopyWith<$Res> {
  factory _$$UserIdentityImplCopyWith(
          _$UserIdentityImpl value, $Res Function(_$UserIdentityImpl) then) =
      __$$UserIdentityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String uid, String role, bool emailVerified, DateTime createdAt});
}

/// @nodoc
class __$$UserIdentityImplCopyWithImpl<$Res>
    extends _$UserIdentityCopyWithImpl<$Res, _$UserIdentityImpl>
    implements _$$UserIdentityImplCopyWith<$Res> {
  __$$UserIdentityImplCopyWithImpl(
      _$UserIdentityImpl _value, $Res Function(_$UserIdentityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? role = null,
    Object? emailVerified = null,
    Object? createdAt = null,
  }) {
    return _then(_$UserIdentityImpl(
      uid: null == uid
          ? _value.uid
          : uid // ignore: cast_nullable_to_non_nullable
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
    ));
  }
}

/// @nodoc

class _$UserIdentityImpl implements _UserIdentity {
  const _$UserIdentityImpl(
      {required this.uid,
      required this.role,
      required this.emailVerified,
      required this.createdAt});

  @override
  final String uid;
  @override
  final String role;
  @override
  final bool emailVerified;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'UserIdentity(uid: $uid, role: $role, emailVerified: $emailVerified, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserIdentityImpl &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.emailVerified, emailVerified) ||
                other.emailVerified == emailVerified) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, uid, role, emailVerified, createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserIdentityImplCopyWith<_$UserIdentityImpl> get copyWith =>
      __$$UserIdentityImplCopyWithImpl<_$UserIdentityImpl>(this, _$identity);
}

abstract class _UserIdentity implements UserIdentity {
  const factory _UserIdentity(
      {required final String uid,
      required final String role,
      required final bool emailVerified,
      required final DateTime createdAt}) = _$UserIdentityImpl;

  @override
  String get uid;
  @override
  String get role;
  @override
  bool get emailVerified;
  @override
  DateTime get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$UserIdentityImplCopyWith<_$UserIdentityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$PublicProfile {
  String get username => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  String? get avatarUrl => throw _privateConstructorUsedError;
  String? get avatarUrlThumbnail => throw _privateConstructorUsedError;
  String? get avatarUrlMedium => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String? get country => throw _privateConstructorUsedError;
  String? get bio => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $PublicProfileCopyWith<PublicProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PublicProfileCopyWith<$Res> {
  factory $PublicProfileCopyWith(
          PublicProfile value, $Res Function(PublicProfile) then) =
      _$PublicProfileCopyWithImpl<$Res, PublicProfile>;
  @useResult
  $Res call(
      {String username,
      String displayName,
      String? avatarUrl,
      String? avatarUrlThumbnail,
      String? avatarUrlMedium,
      String city,
      String? country,
      String? bio,
      DateTime updatedAt});
}

/// @nodoc
class _$PublicProfileCopyWithImpl<$Res, $Val extends PublicProfile>
    implements $PublicProfileCopyWith<$Res> {
  _$PublicProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? username = null,
    Object? displayName = null,
    Object? avatarUrl = freezed,
    Object? avatarUrlThumbnail = freezed,
    Object? avatarUrlMedium = freezed,
    Object? city = null,
    Object? country = freezed,
    Object? bio = freezed,
    Object? updatedAt = null,
  }) {
    return _then(_value.copyWith(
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
      country: freezed == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String?,
      bio: freezed == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PublicProfileImplCopyWith<$Res>
    implements $PublicProfileCopyWith<$Res> {
  factory _$$PublicProfileImplCopyWith(
          _$PublicProfileImpl value, $Res Function(_$PublicProfileImpl) then) =
      __$$PublicProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String username,
      String displayName,
      String? avatarUrl,
      String? avatarUrlThumbnail,
      String? avatarUrlMedium,
      String city,
      String? country,
      String? bio,
      DateTime updatedAt});
}

/// @nodoc
class __$$PublicProfileImplCopyWithImpl<$Res>
    extends _$PublicProfileCopyWithImpl<$Res, _$PublicProfileImpl>
    implements _$$PublicProfileImplCopyWith<$Res> {
  __$$PublicProfileImplCopyWithImpl(
      _$PublicProfileImpl _value, $Res Function(_$PublicProfileImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? username = null,
    Object? displayName = null,
    Object? avatarUrl = freezed,
    Object? avatarUrlThumbnail = freezed,
    Object? avatarUrlMedium = freezed,
    Object? city = null,
    Object? country = freezed,
    Object? bio = freezed,
    Object? updatedAt = null,
  }) {
    return _then(_$PublicProfileImpl(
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
      country: freezed == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String?,
      bio: freezed == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$PublicProfileImpl implements _PublicProfile {
  const _$PublicProfileImpl(
      {required this.username,
      required this.displayName,
      this.avatarUrl,
      this.avatarUrlThumbnail,
      this.avatarUrlMedium,
      required this.city,
      this.country,
      this.bio,
      required this.updatedAt});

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
  final String? country;
  @override
  final String? bio;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'PublicProfile(username: $username, displayName: $displayName, avatarUrl: $avatarUrl, avatarUrlThumbnail: $avatarUrlThumbnail, avatarUrlMedium: $avatarUrlMedium, city: $city, country: $country, bio: $bio, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PublicProfileImpl &&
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
            (identical(other.country, country) || other.country == country) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, username, displayName, avatarUrl,
      avatarUrlThumbnail, avatarUrlMedium, city, country, bio, updatedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$PublicProfileImplCopyWith<_$PublicProfileImpl> get copyWith =>
      __$$PublicProfileImplCopyWithImpl<_$PublicProfileImpl>(this, _$identity);
}

abstract class _PublicProfile implements PublicProfile {
  const factory _PublicProfile(
      {required final String username,
      required final String displayName,
      final String? avatarUrl,
      final String? avatarUrlThumbnail,
      final String? avatarUrlMedium,
      required final String city,
      final String? country,
      final String? bio,
      required final DateTime updatedAt}) = _$PublicProfileImpl;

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
  String? get country;
  @override
  String? get bio;
  @override
  DateTime get updatedAt;
  @override
  @JsonKey(ignore: true)
  _$$PublicProfileImplCopyWith<_$PublicProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$UserProfile {
  String get uid => throw _privateConstructorUsedError;
  String get username => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  String? get avatarUrl => throw _privateConstructorUsedError;
  String? get avatarUrlThumbnail => throw _privateConstructorUsedError;
  String? get avatarUrlMedium => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String get role =>
      throw _privateConstructorUsedError; // 'user', 'verified_business', 'admin'
  bool get emailVerified => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  String? get bio => throw _privateConstructorUsedError;
  String? get country => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $UserProfileCopyWith<UserProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserProfileCopyWith<$Res> {
  factory $UserProfileCopyWith(
          UserProfile value, $Res Function(UserProfile) then) =
      _$UserProfileCopyWithImpl<$Res, UserProfile>;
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
      DateTime createdAt,
      DateTime updatedAt,
      String? bio,
      String? country});
}

/// @nodoc
class _$UserProfileCopyWithImpl<$Res, $Val extends UserProfile>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._value, this._then);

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
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserProfileImplCopyWith<$Res>
    implements $UserProfileCopyWith<$Res> {
  factory _$$UserProfileImplCopyWith(
          _$UserProfileImpl value, $Res Function(_$UserProfileImpl) then) =
      __$$UserProfileImplCopyWithImpl<$Res>;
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
      DateTime createdAt,
      DateTime updatedAt,
      String? bio,
      String? country});
}

/// @nodoc
class __$$UserProfileImplCopyWithImpl<$Res>
    extends _$UserProfileCopyWithImpl<$Res, _$UserProfileImpl>
    implements _$$UserProfileImplCopyWith<$Res> {
  __$$UserProfileImplCopyWithImpl(
      _$UserProfileImpl _value, $Res Function(_$UserProfileImpl) _then)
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
  }) {
    return _then(_$UserProfileImpl(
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
    ));
  }
}

/// @nodoc

class _$UserProfileImpl extends _UserProfile {
  const _$UserProfileImpl(
      {required this.uid,
      required this.username,
      required this.displayName,
      this.avatarUrl,
      this.avatarUrlThumbnail,
      this.avatarUrlMedium,
      required this.city,
      required this.role,
      required this.emailVerified,
      required this.createdAt,
      required this.updatedAt,
      this.bio,
      this.country})
      : super._();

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
// 'user', 'verified_business', 'admin'
  @override
  final bool emailVerified;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final String? bio;
  @override
  final String? country;

  @override
  String toString() {
    return 'UserProfile(uid: $uid, username: $username, displayName: $displayName, avatarUrl: $avatarUrl, avatarUrlThumbnail: $avatarUrlThumbnail, avatarUrlMedium: $avatarUrlMedium, city: $city, role: $role, emailVerified: $emailVerified, createdAt: $createdAt, updatedAt: $updatedAt, bio: $bio, country: $country)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserProfileImpl &&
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
            (identical(other.country, country) || other.country == country));
  }

  @override
  int get hashCode => Object.hash(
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
      country);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserProfileImplCopyWith<_$UserProfileImpl> get copyWith =>
      __$$UserProfileImplCopyWithImpl<_$UserProfileImpl>(this, _$identity);
}

abstract class _UserProfile extends UserProfile {
  const factory _UserProfile(
      {required final String uid,
      required final String username,
      required final String displayName,
      final String? avatarUrl,
      final String? avatarUrlThumbnail,
      final String? avatarUrlMedium,
      required final String city,
      required final String role,
      required final bool emailVerified,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final String? bio,
      final String? country}) = _$UserProfileImpl;
  const _UserProfile._() : super._();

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
  @override // 'user', 'verified_business', 'admin'
  bool get emailVerified;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  String? get bio;
  @override
  String? get country;
  @override
  @JsonKey(ignore: true)
  _$$UserProfileImplCopyWith<_$UserProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
