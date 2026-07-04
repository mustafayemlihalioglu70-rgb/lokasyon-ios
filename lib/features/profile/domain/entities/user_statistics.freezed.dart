// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_statistics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$UserStatistics {
  int get followerCount => throw _privateConstructorUsedError;
  int get followingCount => throw _privateConstructorUsedError;
  int get memoryCount => throw _privateConstructorUsedError;
  int get eventCount => throw _privateConstructorUsedError;
  int get postCount => throw _privateConstructorUsedError;
  int get totalLikesReceived => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $UserStatisticsCopyWith<UserStatistics> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserStatisticsCopyWith<$Res> {
  factory $UserStatisticsCopyWith(
          UserStatistics value, $Res Function(UserStatistics) then) =
      _$UserStatisticsCopyWithImpl<$Res, UserStatistics>;
  @useResult
  $Res call(
      {int followerCount,
      int followingCount,
      int memoryCount,
      int eventCount,
      int postCount,
      int totalLikesReceived});
}

/// @nodoc
class _$UserStatisticsCopyWithImpl<$Res, $Val extends UserStatistics>
    implements $UserStatisticsCopyWith<$Res> {
  _$UserStatisticsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? followerCount = null,
    Object? followingCount = null,
    Object? memoryCount = null,
    Object? eventCount = null,
    Object? postCount = null,
    Object? totalLikesReceived = null,
  }) {
    return _then(_value.copyWith(
      followerCount: null == followerCount
          ? _value.followerCount
          : followerCount // ignore: cast_nullable_to_non_nullable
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
abstract class _$$UserStatisticsImplCopyWith<$Res>
    implements $UserStatisticsCopyWith<$Res> {
  factory _$$UserStatisticsImplCopyWith(_$UserStatisticsImpl value,
          $Res Function(_$UserStatisticsImpl) then) =
      __$$UserStatisticsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int followerCount,
      int followingCount,
      int memoryCount,
      int eventCount,
      int postCount,
      int totalLikesReceived});
}

/// @nodoc
class __$$UserStatisticsImplCopyWithImpl<$Res>
    extends _$UserStatisticsCopyWithImpl<$Res, _$UserStatisticsImpl>
    implements _$$UserStatisticsImplCopyWith<$Res> {
  __$$UserStatisticsImplCopyWithImpl(
      _$UserStatisticsImpl _value, $Res Function(_$UserStatisticsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? followerCount = null,
    Object? followingCount = null,
    Object? memoryCount = null,
    Object? eventCount = null,
    Object? postCount = null,
    Object? totalLikesReceived = null,
  }) {
    return _then(_$UserStatisticsImpl(
      followerCount: null == followerCount
          ? _value.followerCount
          : followerCount // ignore: cast_nullable_to_non_nullable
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

class _$UserStatisticsImpl implements _UserStatistics {
  const _$UserStatisticsImpl(
      {required this.followerCount,
      required this.followingCount,
      required this.memoryCount,
      required this.eventCount,
      required this.postCount,
      required this.totalLikesReceived});

  @override
  final int followerCount;
  @override
  final int followingCount;
  @override
  final int memoryCount;
  @override
  final int eventCount;
  @override
  final int postCount;
  @override
  final int totalLikesReceived;

  @override
  String toString() {
    return 'UserStatistics(followerCount: $followerCount, followingCount: $followingCount, memoryCount: $memoryCount, eventCount: $eventCount, postCount: $postCount, totalLikesReceived: $totalLikesReceived)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserStatisticsImpl &&
            (identical(other.followerCount, followerCount) ||
                other.followerCount == followerCount) &&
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

  @override
  int get hashCode => Object.hash(runtimeType, followerCount, followingCount,
      memoryCount, eventCount, postCount, totalLikesReceived);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UserStatisticsImplCopyWith<_$UserStatisticsImpl> get copyWith =>
      __$$UserStatisticsImplCopyWithImpl<_$UserStatisticsImpl>(
          this, _$identity);
}

abstract class _UserStatistics implements UserStatistics {
  const factory _UserStatistics(
      {required final int followerCount,
      required final int followingCount,
      required final int memoryCount,
      required final int eventCount,
      required final int postCount,
      required final int totalLikesReceived}) = _$UserStatisticsImpl;

  @override
  int get followerCount;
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
  _$$UserStatisticsImplCopyWith<_$UserStatisticsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
