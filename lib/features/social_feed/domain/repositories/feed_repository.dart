import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/social_post.dart';
import '../entities/story.dart';
import '../entities/comment.dart';

abstract class FeedRepository {
  Future<Result<List<SocialPost>, Failure>> getFeed({
    int limit = 20,
    dynamic startAfter,
  });

  Future<Result<List<Story>, Failure>> getStories();

  Future<Result<void, Failure>> likePost({
    required String postId,
    required bool isLiked,
  });

  Future<Result<Comment, Failure>> comment({
    required String postId,
    required String content,
    String? parentId,
  });

  Future<Result<void, Failure>> savePost({
    required String postId,
    required bool isSaved,
  });

  Future<Result<List<Comment>, Failure>> getComments({
    required String postId,
  });

  Future<Result<void, Failure>> syncOfflineQueue();
}
