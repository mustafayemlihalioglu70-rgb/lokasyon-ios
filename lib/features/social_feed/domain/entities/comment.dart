class Comment {
  final String commentId;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String content;
  final String? parentId; // Null for top-level comments
  final DateTime createdAt;
  final int likeCount;
  final List<Comment> replies;

  const Comment({
    required this.commentId,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.content,
    this.parentId,
    required this.createdAt,
    this.likeCount = 0,
    this.replies = const [],
  });

  Comment copyWith({
    String? commentId,
    String? postId,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    String? content,
    String? parentId,
    DateTime? createdAt,
    int? likeCount,
    List<Comment>? replies,
  }) {
    return Comment(
      commentId: commentId ?? this.commentId,
      postId: postId ?? this.postId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      content: content ?? this.content,
      parentId: parentId ?? this.parentId,
      createdAt: createdAt ?? this.createdAt,
      likeCount: likeCount ?? this.likeCount,
      replies: replies ?? this.replies,
    );
  }
}
