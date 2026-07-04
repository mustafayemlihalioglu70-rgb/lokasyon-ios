import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_comment.freezed.dart';

@freezed
class EventComment with _$EventComment {
  const factory EventComment({
    required String id,
    required String eventId,
    required String authorId,
    required String authorName,
    String? authorAvatarUrl,
    required String content,
    String? parentId,
    required DateTime createdAt,
    @Default([]) List<EventComment> replies,
  }) = _EventComment;
}
