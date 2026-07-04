import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory_comment.freezed.dart';

@freezed
class MemoryComment with _$MemoryComment {
  const factory MemoryComment({
    required String id,
    required String memoryId,
    required String authorId,
    required String authorName,
    String? authorAvatarUrl,
    required String content,
    String? parentId,
    required DateTime createdAt,
    @Default(0) int likeCount,
    @Default([]) List<MemoryComment> replies,
  }) = _MemoryComment;
}
