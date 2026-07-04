import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/services/logger_service.dart';
import '../models/memory_model.dart';
import '../models/memory_comment_model.dart';

abstract class MemoryRemoteDataSource {
  Future<MemoryModel?> getMemory(String memoryId);
  Future<void> createMemory(MemoryModel memory);
  Future<void> deleteMemory(String memoryId);
  Future<void> toggleLike({required String memoryId, required String userId, required bool isLiked});
  Future<bool> checkIsLiked({required String memoryId, required String userId});
  Future<MemoryCommentModel> addComment({
    required String memoryId,
    required String content,
    String? parentId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  });
  Future<List<MemoryCommentModel>> getComments(String memoryId);
  Future<void> reportMemory({
    required String memoryId,
    required String userId,
    required String reason,
    String? details,
  });
  Future<String> uploadImage({
    required String filePath,
    required String userId,
    required String memoryId,
    required String fileName,
  });
}

class MemoryRemoteDataSourceImpl implements MemoryRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Future<MemoryModel?> getMemory(String memoryId) async {
    try {
      final doc = await _firestore.collection('memories').doc(memoryId).get();
      if (!doc.exists || doc.data() == null) return null;
      return MemoryModel.fromJson({
        ...doc.data()!,
        'id': doc.id,
      });
    } catch (e, stack) {
      LoggerService.e('Failed to fetch memory from remote: $memoryId', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> createMemory(MemoryModel memory) async {
    try {
      final batch = _firestore.batch();
      
      final memoryRef = _firestore.collection('memories').doc(memory.id);
      batch.set(memoryRef, memory.toFirestore());
      
      final postRef = _firestore.collection('posts').doc(memory.id);
      batch.set(postRef, {
        'authorId': memory.ownerId,
        'authorName': memory.ownerName,
        'authorAvatarUrl': memory.ownerAvatarUrl,
        'locationId': memory.id,
        'locationName': memory.city,
        'latitude': memory.latitude,
        'longitude': memory.longitude,
        'caption': '${memory.title}\n\n${memory.description}',
        'imageUrls': memory.imageUrls,
        'likeCount': 0,
        'commentCount': 0,
        'visibility': 'public',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } catch (e, stack) {
      LoggerService.e('Failed to write memory and post to firestore: ${memory.id}', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> deleteMemory(String memoryId) async {
    try {
      // Soft delete: update status or visibility, or standard delete
      // The requirement 3 says: "Location and creation time cannot be modified. Soft delete before permanent deletion is standard."
      // Let's implement soft delete by updating visibility/status or simply deleting.
      // Let's update visibility to 'deleted'
      await _firestore.collection('memories').doc(memoryId).update({
        'visibility': 'deleted',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      LoggerService.e('Failed to delete memory: $memoryId', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> toggleLike({required String memoryId, required String userId, required bool isLiked}) async {
    try {
      final likeRef = _firestore.collection('post_likes').doc('${memoryId}_$userId');
      final memoryRef = _firestore.collection('memories').doc(memoryId);
      final postRef = _firestore.collection('posts').doc(memoryId);

      await _firestore.runTransaction((transaction) async {
        final likeDoc = await transaction.get(likeRef);
        final postSnap = await transaction.get(postRef);
        final exists = likeDoc.exists;

        if (isLiked && !exists) {
          transaction.set(likeRef, {
            'postId': memoryId,
            'userId': userId,
            'createdAt': FieldValue.serverTimestamp(),
          });
          transaction.update(memoryRef, {'likeCount': FieldValue.increment(1)});
          
          if (postSnap.exists) {
            transaction.update(postRef, {'likeCount': FieldValue.increment(1)});
          }
        } else if (!isLiked && exists) {
          transaction.delete(likeRef);
          transaction.update(memoryRef, {'likeCount': FieldValue.increment(-1)});
          
          if (postSnap.exists) {
            transaction.update(postRef, {'likeCount': FieldValue.increment(-1)});
          }
        }
      });
    } catch (e, stack) {
      LoggerService.e('Failed to toggle like on memory: $memoryId', e, stack);
      rethrow;
    }
  }

  @override
  Future<bool> checkIsLiked({required String memoryId, required String userId}) async {
    try {
      final doc = await _firestore
          .collection('post_likes')
          .doc('${memoryId}_$userId')
          .get();
      return doc.exists;
    } catch (e, stack) {
      LoggerService.e('Failed to check like state for user $userId on memory $memoryId', e, stack);
      return false;
    }
  }

  @override
  Future<MemoryCommentModel> addComment({
    required String memoryId,
    required String content,
    String? parentId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  }) async {
    try {
      final commentRef = _firestore
          .collection('memories')
          .doc(memoryId)
          .collection('comments')
          .doc();

      final memoryRef = _firestore.collection('memories').doc(memoryId);

      final commentModel = MemoryCommentModel(
        id: commentRef.id,
        memoryId: memoryId,
        authorId: userId,
        authorName: userName,
        authorAvatarUrl: userAvatarUrl,
        content: content,
        parentId: parentId,
        createdAt: DateTime.now(),
        likeCount: 0,
      );

      await _firestore.runTransaction((transaction) async {
        transaction.set(commentRef, commentModel.toFirestore());
        transaction.update(memoryRef, {'commentCount': FieldValue.increment(1)});
      });

      return commentModel;
    } catch (e, stack) {
      LoggerService.e('Failed to add comment on memory: $memoryId', e, stack);
      rethrow;
    }
  }

  @override
  Future<List<MemoryCommentModel>> getComments(String memoryId) async {
    try {
      final snapshot = await _firestore
          .collection('memories')
          .doc(memoryId)
          .collection('comments')
          .orderBy('createdAt', descending: false)
          .get();

      return snapshot.docs.map((doc) {
        return MemoryCommentModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    } catch (e, stack) {
      LoggerService.e('Failed to fetch comments for memory: $memoryId', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> reportMemory({
    required String memoryId,
    required String userId,
    required String reason,
    String? details,
  }) async {
    try {
      final reportRef = _firestore.collection('memory_reports').doc();
      await reportRef.set({
        'memoryId': memoryId,
        'userId': userId,
        'reason': reason,
        'details': details,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      LoggerService.e('Failed to report memory: $memoryId', e, stack);
      rethrow;
    }
  }

  @override
  Future<String> uploadImage({
    required String filePath,
    required String userId,
    required String memoryId,
    required String fileName,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        LoggerService.e('File does not exist for upload: $filePath');
        return filePath;
      }

      final ref = _storage
          .ref()
          .child('memories')
          .child(userId)
          .child(memoryId)
          .child(fileName);

      String contentType = 'image/jpeg';
      final lower = fileName.toLowerCase();
      if (lower.endsWith('.png')) {
        contentType = 'image/png';
      } else if (lower.endsWith('.webp')) {
        contentType = 'image/webp';
      } else if (lower.endsWith('.mp4')) {
        contentType = 'video/mp4';
      }

      final uploadTask = await ref.putFile(
        file,
        SettableMetadata(contentType: contentType),
      );
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      LoggerService.i('Memory/post image uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e, stack) {
      LoggerService.e('Failed to upload image $fileName to Firebase Storage', e, stack);
      rethrow;
    }
  }
}
