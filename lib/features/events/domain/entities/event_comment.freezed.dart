// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_comment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$EventComment {
  String get id => throw _privateConstructorUsedError;
  String get eventId => throw _privateConstructorUsedError;
  String get authorId => throw _privateConstructorUsedError;
  String get authorName => throw _privateConstructorUsedError;
  String? get authorAvatarUrl => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  String? get parentId => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  List<EventComment> get replies => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $EventCommentCopyWith<EventComment> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EventCommentCopyWith<$Res> {
  factory $EventCommentCopyWith(
          EventComment value, $Res Function(EventComment) then) =
      _$EventCommentCopyWithImpl<$Res, EventComment>;
  @useResult
  $Res call(
      {String id,
      String eventId,
      String authorId,
      String authorName,
      String? authorAvatarUrl,
      String content,
      String? parentId,
      DateTime createdAt,
      List<EventComment> replies});
}

/// @nodoc
class _$EventCommentCopyWithImpl<$Res, $Val extends EventComment>
    implements $EventCommentCopyWith<$Res> {
  _$EventCommentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? eventId = null,
    Object? authorId = null,
    Object? authorName = null,
    Object? authorAvatarUrl = freezed,
    Object? content = null,
    Object? parentId = freezed,
    Object? createdAt = null,
    Object? replies = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      eventId: null == eventId
          ? _value.eventId
          : eventId // ignore: cast_nullable_to_non_nullable
              as String,
      authorId: null == authorId
          ? _value.authorId
          : authorId // ignore: cast_nullable_to_non_nullable
              as String,
      authorName: null == authorName
          ? _value.authorName
          : authorName // ignore: cast_nullable_to_non_nullable
              as String,
      authorAvatarUrl: freezed == authorAvatarUrl
          ? _value.authorAvatarUrl
          : authorAvatarUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      parentId: freezed == parentId
          ? _value.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      replies: null == replies
          ? _value.replies
          : replies // ignore: cast_nullable_to_non_nullable
              as List<EventComment>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EventCommentImplCopyWith<$Res>
    implements $EventCommentCopyWith<$Res> {
  factory _$$EventCommentImplCopyWith(
          _$EventCommentImpl value, $Res Function(_$EventCommentImpl) then) =
      __$$EventCommentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String eventId,
      String authorId,
      String authorName,
      String? authorAvatarUrl,
      String content,
      String? parentId,
      DateTime createdAt,
      List<EventComment> replies});
}

/// @nodoc
class __$$EventCommentImplCopyWithImpl<$Res>
    extends _$EventCommentCopyWithImpl<$Res, _$EventCommentImpl>
    implements _$$EventCommentImplCopyWith<$Res> {
  __$$EventCommentImplCopyWithImpl(
      _$EventCommentImpl _value, $Res Function(_$EventCommentImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? eventId = null,
    Object? authorId = null,
    Object? authorName = null,
    Object? authorAvatarUrl = freezed,
    Object? content = null,
    Object? parentId = freezed,
    Object? createdAt = null,
    Object? replies = null,
  }) {
    return _then(_$EventCommentImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      eventId: null == eventId
          ? _value.eventId
          : eventId // ignore: cast_nullable_to_non_nullable
              as String,
      authorId: null == authorId
          ? _value.authorId
          : authorId // ignore: cast_nullable_to_non_nullable
              as String,
      authorName: null == authorName
          ? _value.authorName
          : authorName // ignore: cast_nullable_to_non_nullable
              as String,
      authorAvatarUrl: freezed == authorAvatarUrl
          ? _value.authorAvatarUrl
          : authorAvatarUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      content: null == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      parentId: freezed == parentId
          ? _value.parentId
          : parentId // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      replies: null == replies
          ? _value._replies
          : replies // ignore: cast_nullable_to_non_nullable
              as List<EventComment>,
    ));
  }
}

/// @nodoc

class _$EventCommentImpl implements _EventComment {
  const _$EventCommentImpl(
      {required this.id,
      required this.eventId,
      required this.authorId,
      required this.authorName,
      this.authorAvatarUrl,
      required this.content,
      this.parentId,
      required this.createdAt,
      final List<EventComment> replies = const []})
      : _replies = replies;

  @override
  final String id;
  @override
  final String eventId;
  @override
  final String authorId;
  @override
  final String authorName;
  @override
  final String? authorAvatarUrl;
  @override
  final String content;
  @override
  final String? parentId;
  @override
  final DateTime createdAt;
  final List<EventComment> _replies;
  @override
  @JsonKey()
  List<EventComment> get replies {
    if (_replies is EqualUnmodifiableListView) return _replies;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_replies);
  }

  @override
  String toString() {
    return 'EventComment(id: $id, eventId: $eventId, authorId: $authorId, authorName: $authorName, authorAvatarUrl: $authorAvatarUrl, content: $content, parentId: $parentId, createdAt: $createdAt, replies: $replies)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EventCommentImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.eventId, eventId) || other.eventId == eventId) &&
            (identical(other.authorId, authorId) ||
                other.authorId == authorId) &&
            (identical(other.authorName, authorName) ||
                other.authorName == authorName) &&
            (identical(other.authorAvatarUrl, authorAvatarUrl) ||
                other.authorAvatarUrl == authorAvatarUrl) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            const DeepCollectionEquality().equals(other._replies, _replies));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      eventId,
      authorId,
      authorName,
      authorAvatarUrl,
      content,
      parentId,
      createdAt,
      const DeepCollectionEquality().hash(_replies));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EventCommentImplCopyWith<_$EventCommentImpl> get copyWith =>
      __$$EventCommentImplCopyWithImpl<_$EventCommentImpl>(this, _$identity);
}

abstract class _EventComment implements EventComment {
  const factory _EventComment(
      {required final String id,
      required final String eventId,
      required final String authorId,
      required final String authorName,
      final String? authorAvatarUrl,
      required final String content,
      final String? parentId,
      required final DateTime createdAt,
      final List<EventComment> replies}) = _$EventCommentImpl;

  @override
  String get id;
  @override
  String get eventId;
  @override
  String get authorId;
  @override
  String get authorName;
  @override
  String? get authorAvatarUrl;
  @override
  String get content;
  @override
  String? get parentId;
  @override
  DateTime get createdAt;
  @override
  List<EventComment> get replies;
  @override
  @JsonKey(ignore: true)
  _$$EventCommentImplCopyWith<_$EventCommentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
