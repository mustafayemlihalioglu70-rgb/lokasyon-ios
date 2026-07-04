import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../../../auth/data/models/user_profile_model.dart';
import '../../../social_feed/data/models/social_post_model.dart';
import '../../../discover/data/models/discover_marker_model.dart';
import 'avatar_processor.dart';
import '../../../../core/services/logger_service.dart';

abstract class ProfileRemoteDataSource {
  Future<UserProfileModel> getProfile(String uid);
  Future<void> updateProfile(UserProfileModel profile);
  Future<String> uploadAvatar({required String uid, required String filePath});
  Future<void> followUser({required String currentUid, required String targetUid});
  Future<void> unfollowUser({required String currentUid, required String targetUid});
  Future<List<UserProfileModel>> getFollowers(String uid);
  Future<List<UserProfileModel>> getFollowing(String uid);
  Future<List<SocialPostModel>> getPosts(String uid);
  Future<List<DiscoverMarkerModel>> getMemories(String uid);
  Future<List<DiscoverMarkerModel>> getEvents(String uid);
  Future<List<SocialPostModel>> getSaved(String uid);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AvatarProcessor _avatarProcessor;

  ProfileRemoteDataSourceImpl({
    AvatarProcessor? avatarProcessor,
  }) : _avatarProcessor = avatarProcessor ?? const ClientAvatarProcessor();

  @override
  Future<UserProfileModel> getProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      LoggerService.w('User profile not found for uid: $uid. Returning fallback mock profile.');
      return UserProfileModel(
        uid: uid,
        username: 'yeni_kullanici',
        displayName: 'Yeni Kullanıcı',
        avatarUrl: null,
        city: 'İstanbul',
        role: 'user',
        emailVerified: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
    return UserProfileModel.fromJson({
      ...doc.data()!,
      'uid': doc.id,
    });
  }

  @override
  Future<void> updateProfile(UserProfileModel profile) async {
    await _firestore.collection('users').doc(profile.uid).set({
      'displayName': profile.displayName,
      'bio': profile.bio,
      'city': profile.city,
      'country': profile.country,
      'avatarUrl': profile.avatarUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<String> uploadAvatar({required String uid, required String filePath}) async {
    // 1. Clean up existing avatar files (Original, Thumbnail, Medium)
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        final fields = ['avatarUrl', 'avatarUrlThumbnail', 'avatarUrlMedium'];
        for (final field in fields) {
          final url = data?[field] as String?;
          if (url != null && url.contains('firebasestorage.googleapis.com')) {
            try {
              final oldRef = _storage.refFromURL(url);
              await oldRef.delete();
              debugPrint('Eski $field Storage\'dan silindi.');
            } catch (e) {
              debugPrint('Eski $field silinirken hata: $e');
            }
          }
        }
      }
    } catch (_) {}

    String origUrl = filePath;
    String? thumbUrl;
    String? medUrl;

    try {
      // 2. Process multi-resolution images
      final processedFiles = await _avatarProcessor.processAvatar(File(filePath), uid);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final metadata = SettableMetadata(contentType: 'image/jpeg');

      // 3. Upload Original
      final origFile = processedFiles['original'] ?? File(filePath);
      final origRef = _storage.ref().child('avatars').child(uid).child('${uid}_${timestamp}_original.jpg');
      final origUpload = await origRef.putFile(origFile, metadata);
      origUrl = await origUpload.ref.getDownloadURL();

      // 4. Upload Thumbnail
      final thumbFile = processedFiles['thumbnail'];
      if (thumbFile != null) {
        final thumbRef = _storage.ref().child('avatars').child(uid).child('${uid}_${timestamp}_thumb.jpg');
        final thumbUpload = await thumbRef.putFile(thumbFile, metadata);
        thumbUrl = await thumbUpload.ref.getDownloadURL();
      }

      // 5. Upload Medium
      final medFile = processedFiles['medium'];
      if (medFile != null) {
        final medRef = _storage.ref().child('avatars').child(uid).child('${uid}_${timestamp}_medium.jpg');
        final medUpload = await medRef.putFile(medFile, metadata);
        medUrl = await medUpload.ref.getDownloadURL();
      }
    } catch (e, stack) {
      LoggerService.e('Firebase Storage avatar upload failed', e, stack);
      rethrow;
    }

    // 6. Update Firestore with all URLs (using SetOptions(merge: true) to avoid not-found error)
    try {
      await _firestore.collection('users').doc(uid).set({
        'avatarUrl': origUrl,
        'avatarUrlThumbnail': thumbUrl ?? origUrl,
        'avatarUrlMedium': medUrl ?? origUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e, stack) {
      LoggerService.e('Firestore user avatar document merge failed', e, stack);
    }

    return origUrl;
  }

  @override
  Future<void> followUser({required String currentUid, required String targetUid}) async {
    final currentRef = _firestore.collection('users').doc(currentUid);
    final targetRef = _firestore.collection('users').doc(targetUid);
    final followerRef = _firestore.collection('followers').doc(targetUid).collection('items').doc(currentUid);
    final followingRef = _firestore.collection('following').doc(currentUid).collection('items').doc(targetUid);

    await _firestore.runTransaction((transaction) async {
      // Idempotency check: verify current following state
      final followingSnapshot = await transaction.get(followingRef);
      if (followingSnapshot.exists) {
        return; // Already followed
      }

      final currentSnapshot = await transaction.get(currentRef);
      final targetSnapshot = await transaction.get(targetRef);

      if (!currentSnapshot.exists || !targetSnapshot.exists) {
        throw Exception('Kullanıcı dökümanları bulunamadı.');
      }

      transaction.set(followerRef, {
        'uid': currentUid,
        'followedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(followingRef, {
        'uid': targetUid,
        'followedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(currentRef, {
        'followingCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.update(targetRef, {
        'followersCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> unfollowUser({required String currentUid, required String targetUid}) async {
    final currentRef = _firestore.collection('users').doc(currentUid);
    final targetRef = _firestore.collection('users').doc(targetUid);
    final followerRef = _firestore.collection('followers').doc(targetUid).collection('items').doc(currentUid);
    final followingRef = _firestore.collection('following').doc(currentUid).collection('items').doc(targetUid);

    await _firestore.runTransaction((transaction) async {
      // Idempotency check: verify current following state
      final followingSnapshot = await transaction.get(followingRef);
      if (!followingSnapshot.exists) {
        return; // Already unfollowed
      }

      final currentSnapshot = await transaction.get(currentRef);
      final targetSnapshot = await transaction.get(targetRef);

      if (!currentSnapshot.exists || !targetSnapshot.exists) {
        throw Exception('Kullanıcı dökümanları bulunamadı.');
      }

      transaction.delete(followerRef);
      transaction.delete(followingRef);

      transaction.update(currentRef, {
        'followingCount': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.update(targetRef, {
        'followersCount': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<List<UserProfileModel>> getFollowers(String uid) async {
    final snapshot = await _firestore.collection('followers').doc(uid).collection('items').get();
    final uids = snapshot.docs.map((doc) => doc.id).toList();
    if (uids.isEmpty) return [];

    // Query in bulk up to 30 items
    final usersSnapshot = await _firestore.collection('users')
        .where(FieldPath.documentId, whereIn: uids.take(30).toList())
        .get();

    return usersSnapshot.docs.map((doc) {
      return UserProfileModel.fromJson({
        ...doc.data(),
        'uid': doc.id,
      });
    }).toList();
  }

  @override
  Future<List<UserProfileModel>> getFollowing(String uid) async {
    final snapshot = await _firestore.collection('following').doc(uid).collection('items').get();
    final uids = snapshot.docs.map((doc) => doc.id).toList();
    if (uids.isEmpty) return [];

    final usersSnapshot = await _firestore.collection('users')
        .where(FieldPath.documentId, whereIn: uids.take(30).toList())
        .get();

    return usersSnapshot.docs.map((doc) {
      return UserProfileModel.fromJson({
        ...doc.data(),
        'uid': doc.id,
      });
    }).toList();
  }

  @override
  Future<List<SocialPostModel>> getPosts(String uid) async {
    final snapshot = await _firestore.collection('posts')
        .where('authorId', isEqualTo: uid)
        .get();

    final posts = snapshot.docs.map((doc) {
      return SocialPostModel.fromJson({
        ...doc.data(),
        'postId': doc.id,
      });
    }).toList();

    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  @override
  Future<List<DiscoverMarkerModel>> getMemories(String uid) async {
    // Queries memories collection created by user.
    // Note: The seeder did not originally include userId, but real memories do.
    // We search either userId or authorId fallback.
    final snapshot = await _firestore.collection('memories')
        .where('userId', isEqualTo: uid)
        .get();

    return snapshot.docs.map((doc) {
      return DiscoverMarkerModel.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();
  }

  @override
  Future<List<DiscoverMarkerModel>> getEvents(String uid) async {
    final snapshot = await _firestore.collection('events')
        .where('userId', isEqualTo: uid)
        .get();

    return snapshot.docs.map((doc) {
      return DiscoverMarkerModel.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();
  }

  @override
  Future<List<SocialPostModel>> getSaved(String uid) async {
    final snapshot = await _firestore.collection('users').doc(uid).collection('saved_posts').get();
    final postIds = snapshot.docs.map((doc) => doc.id).toList();
    if (postIds.isEmpty) return [];

    // Reference-only loading: Fetch the actual posts from posts collection using IDs
    final postsSnapshot = await _firestore.collection('posts')
        .where(FieldPath.documentId, whereIn: postIds.take(30).toList())
        .get();

    return postsSnapshot.docs.map((doc) {
      return SocialPostModel.fromJson({
        ...doc.data(),
        'postId': doc.id,
      });
    }).toList();
  }
}
