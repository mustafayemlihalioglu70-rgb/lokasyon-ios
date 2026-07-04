import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/social_post_model.dart';
import '../models/story_model.dart';
import '../models/comment_model.dart';

abstract class FeedRemoteDataSource {
  Future<List<SocialPostModel>> getFeed({int limit = 20, DocumentSnapshot? startAfter});
  Future<List<StoryModel>> getStories();
  Future<void> likePost({required String postId, required String userId, required bool isLiked});
  Future<CommentModel> addComment({required String postId, required String content, String? parentId, required String userId, required String userName, String? userAvatarUrl});
  Future<void> deleteComment({required String postId, required String commentId});
  Future<void> savePost({required String postId, required String userId, required bool isSaved});
  Future<List<CommentModel>> getComments({required String postId});
  Future<bool> checkIsLiked({required String postId, required String userId});
  Future<bool> checkIsSaved({required String postId, required String userId});
}

class FeedRemoteDataSourceImpl implements FeedRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<SocialPostModel>> getFeed({int limit = 20, DocumentSnapshot? startAfter}) async {
    Query query = _firestore.collection('posts')
        .orderBy('createdAt', descending: true);
        
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    
    query = query.limit(limit);
    final snapshot = await query.get();
    
    return snapshot.docs.map((doc) {
      return SocialPostModel.fromJson({
        ...doc.data() as Map<String, dynamic>,
        'postId': doc.id,
      });
    }).toList();
  }

  @override
  Future<List<StoryModel>> getStories() async {
    final now = DateTime.now();
    final snapshot = await _firestore.collection('stories')
        .where('expiresAt', isGreaterThan: Timestamp.fromDate(now))
        .get();
        
    return snapshot.docs.map((doc) {
      return StoryModel.fromJson({
        ...doc.data(),
        'storyId': doc.id,
      });
    }).toList();
  }

  @override
  Future<void> likePost({required String postId, required String userId, required bool isLiked}) async {
    final likeRef = _firestore.collection('post_likes').doc('${postId}_$userId');
    final postRef = _firestore.collection('posts').doc(postId);
    final memoryRef = _firestore.collection('memories').doc(postId);

    await _firestore.runTransaction((transaction) async {
      final likeSnap = await transaction.get(likeRef);
      final memorySnap = await transaction.get(memoryRef);
      final exists = likeSnap.exists;

      if (isLiked && !exists) {
        transaction.set(likeRef, {
          'postId': postId,
          'userId': userId,
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.update(postRef, {
          'likeCount': FieldValue.increment(1),
        });
        
        if (memorySnap.exists) {
          transaction.update(memoryRef, {
            'likeCount': FieldValue.increment(1),
          });
        }
      } else if (!isLiked && exists) {
        transaction.delete(likeRef);
        transaction.update(postRef, {
          'likeCount': FieldValue.increment(-1),
        });

        if (memorySnap.exists) {
          transaction.update(memoryRef, {
            'likeCount': FieldValue.increment(-1),
          });
        }
      }
    });
  }

  @override
  Future<CommentModel> addComment({
    required String postId,
    required String content,
    String? parentId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  }) async {
    final commentRef = _firestore.collection('comments').doc();
    final commentData = {
      'commentId': commentRef.id,
      'postId': postId,
      'authorId': userId,
      'authorName': userName,
      'authorAvatarUrl': userAvatarUrl,
      'content': content,
      'parentId': parentId,
      'createdAt': FieldValue.serverTimestamp(),
      'likeCount': 0,
    };
    
    await commentRef.set(commentData);
    
    return CommentModel.fromJson({
      ...commentData,
      'createdAt': DateTime.now(),
    });
  }

  @override
  Future<void> deleteComment({required String postId, required String commentId}) async {
    await _firestore.collection('comments').doc(commentId).delete();
  }

  @override
  Future<void> savePost({required String postId, required String userId, required bool isSaved}) async {
    final saveRef = _firestore.collection('users').doc(userId).collection('saved_posts').doc(postId);
    if (isSaved) {
      await saveRef.set({
        'postId': postId,
        'savedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await saveRef.delete();
    }
  }

  @override
  Future<List<CommentModel>> getComments({required String postId}) async {
    final snapshot = await _firestore.collection('comments')
        .where('postId', isEqualTo: postId)
        .get();
        
    final comments = snapshot.docs.map((doc) {
      return CommentModel.fromJson({
        ...doc.data(),
        'commentId': doc.id,
      });
    }).toList();

    comments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return comments;
  }

  @override
  Future<bool> checkIsLiked({required String postId, required String userId}) async {
    final likeDoc = await _firestore.collection('post_likes').doc('${postId}_$userId').get();
    return likeDoc.exists;
  }

  @override
  Future<bool> checkIsSaved({required String postId, required String userId}) async {
    final saveDoc = await _firestore.collection('users').doc(userId).collection('saved_posts').doc(postId).get();
    return saveDoc.exists;
  }
}
