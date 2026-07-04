import 'dart:io';
import 'package:uuid/uuid.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/memory.dart';
import '../../domain/entities/memory_comment.dart';
import '../../domain/entities/memory_report_reason.dart';
import '../../domain/repositories/memory_repository.dart';
import '../datasources/memory_remote_data_source.dart';
import '../datasources/memory_local_data_source.dart';
import '../datasources/memory_image_processor.dart';
import '../models/memory_model.dart';
import '../models/memory_cache.dart';
import '../models/pending_memory_upload.dart';
import '../../../../core/utils/geohash_helper.dart';
import '../../../discover/domain/entities/discover_marker.dart';
import '../../../discover/data/datasources/discover_local_data_source.dart';
import '../../../discover/data/models/discover_marker_mapper.dart';

class MemoryRepositoryImpl implements MemoryRepository {
  final MemoryRemoteDataSource remoteDataSource;
  final MemoryLocalDataSource localDataSource;
  final MemoryImageProcessor imageProcessor;

  // DI Overrides for testing
  bool Function()? isOnlineOverride;
  String Function()? currentUserIdOverride;
  String Function()? currentUserNameOverride;
  String Function()? currentUserAvatarOverride;

  MemoryRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.imageProcessor,
    this.isOnlineOverride,
    this.currentUserIdOverride,
    this.currentUserNameOverride,
    this.currentUserAvatarOverride,
  });

  Future<bool> _isOnline() async {
    if (isOnlineOverride != null) return isOnlineOverride!();
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult.isNotEmpty && !connectivityResult.contains(ConnectivityResult.none);
  }

  String _currentUserId() {
    if (currentUserIdOverride != null) return currentUserIdOverride!();
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? 'anon';
    } catch (_) {
      return 'anon';
    }
  }

  Future<String> _currentUserName() async {
    if (currentUserNameOverride != null) return currentUserNameOverride!();
    try {
      final uid = _currentUserId();
      if (uid != 'anon') {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          final displayName = data['displayName'] as String?;
          if (displayName != null && displayName.trim().isNotEmpty) {
            return displayName;
          }
          final username = data['username'] as String?;
          if (username != null && username.trim().isNotEmpty) {
            return username;
          }
        }
      }
    } catch (_) {}
    
    try {
      final user = FirebaseAuth.instance.currentUser;
      return user?.displayName ?? user?.email ?? 'Kullanıcı';
    } catch (_) {
      return 'Anonim';
    }
  }

  Future<String?> _currentUserAvatar() async {
    if (currentUserAvatarOverride != null) return currentUserAvatarOverride!();
    try {
      final uid = _currentUserId();
      if (uid != 'anon') {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final avatar = doc.data()!['avatarUrl'] as String?;
          if (avatar != null && avatar.isNotEmpty) {
            return avatar;
          }
        }
      }
    } catch (_) {}

    try {
      return FirebaseAuth.instance.currentUser?.photoURL;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<Memory, Failure>> createMemory({
    required String title,
    required String description,
    required List<String> localImagePaths,
    required double latitude,
    required double longitude,
    required String city,
    required String country,
  }) async {
    try {
      // 1. Validation: Max Media Limit (Improvement #6)
      if (localImagePaths.isEmpty) {
        return const FailureResult(ValidationFailure('En az bir adet fotoğraf eklemelisiniz.'));
      }
      if (localImagePaths.length > 10) {
        return const FailureResult(ValidationFailure('Maksimum 10 adet fotoğraf ekleyebilirsiniz.'));
      }

      // 2. Validation: Max File Size (Improvement #6)
      for (final path in localImagePaths) {
        final file = File(path);
        if (!await file.exists()) {
          return FailureResult(ValidationFailure('Dosya bulunamadı: $path'));
        }
        final size = await file.length();
        if (size > 10 * 1024 * 1024) { // 10MB limit
          return const FailureResult(ValidationFailure('Fotoğraf boyutu 10MB\'ı aşamaz.'));
        }
      }

      final userId = _currentUserId();
      final userName = await _currentUserName();
      final userAvatar = await _currentUserAvatar();
      final memoryId = const Uuid().v4();
      final now = DateTime.now();

      final online = await _isOnline();
      if (!online) {
        // Queue upload locally as 'Pending' (Improvement #4)
        final pending = PendingMemoryUpload()
          ..title = title
          ..description = description
          ..latitude = latitude
          ..longitude = longitude
          ..city = city
          ..country = country
          ..localImagePaths = localImagePaths
          ..status = 'Pending'
          ..isMockLocation = false
          ..createdAt = now;

        await localDataSource.queuePendingUpload(pending);
        LoggerService.i('Memory upload queued locally due to offline state.');

        // Save local cache entry so the user sees it immediately in offline state
        final cache = MemoryCache()
          ..remoteId = memoryId
          ..ownerId = userId
          ..ownerName = userName
          ..ownerAvatarUrl = userAvatar
          ..title = title
          ..description = description
          ..latitude = latitude
          ..longitude = longitude
          ..city = city
          ..country = country
          ..imageUrls = []
          ..thumbnailUrl = null
          ..likeCount = 0
          ..commentCount = 0
          ..createdAt = now
          ..updatedAt = now
          ..isMockLocation = false
          ..cachedAt = now;

        await localDataSource.cacheMemory(cache);

        return Success(Memory(
          id: memoryId,
          ownerId: userId,
          ownerName: userName,
          ownerAvatarUrl: userAvatar,
          title: title,
          description: description,
          latitude: latitude,
          longitude: longitude,
          city: city,
          country: country,
          imageUrls: [],
          thumbnailUrl: null,
          likeCount: 0,
          commentCount: 0,
          createdAt: now,
          updatedAt: now,
          isMockLocation: false,
        ));
      }

      // 3. Sequential Image Pipeline (EXIF stripping, compression, thumbnailing) (Improvement #7)
      final List<String> remoteImageUrls = [];
      String? remoteThumbnailUrl;

      try {
        LoggerService.d('Starting sequential image processing pipeline...');
        final List<Map<String, File>> processedImages = [];
        
        for (int i = 0; i < localImagePaths.length; i++) {
          final processed = await imageProcessor.processImage(File(localImagePaths[i]), memoryId, i);
          processedImages.add(processed);
        }

        LoggerService.d('Image processing completed. Initiating upload to Storage...');

        // Upload only after all files are processed successfully (Improvement #7)
        for (int i = 0; i < processedImages.length; i++) {
          final processed = processedImages[i];
          final compFile = processed['compressed']!;
          final thumbFile = processed['thumbnail']!;

          final compUrl = await remoteDataSource.uploadImage(
            filePath: compFile.path,
            userId: userId,
            memoryId: memoryId,
            fileName: 'image_${i.toString().padLeft(3, '0')}.jpg',
          );
          remoteImageUrls.add(compUrl);

          if (i == 0) {
            remoteThumbnailUrl = await remoteDataSource.uploadImage(
              filePath: thumbFile.path,
              userId: userId,
              memoryId: memoryId,
              fileName: 'thumbnail.jpg',
            );
          }
        }
      } catch (e, stack) {
        LoggerService.e('Failed in the image processing/upload pipeline', e, stack);
        return const FailureResult(ValidationFailure('Görseller işlenirken veya yüklenirken bir hata oluştu. Lütfen tekrar deneyin.'));
      }

      // 4. Firestore Document Write
      final model = MemoryModel(
        id: memoryId,
        ownerId: userId,
        ownerName: userName,
        ownerAvatarUrl: userAvatar,
        title: title,
        description: description,
        latitude: latitude,
        longitude: longitude,
        city: city,
        country: country,
        imageUrls: remoteImageUrls,
        thumbnailUrl: remoteThumbnailUrl ?? (remoteImageUrls.isNotEmpty ? remoteImageUrls.first : null),
        likeCount: 0,
        commentCount: 0,
        createdAt: now,
        updatedAt: now,
        isMockLocation: false, // will update during sync if position reported mocked
      );

      await remoteDataSource.createMemory(model);

      // Cache locally
      final cache = MemoryCache()
        ..remoteId = memoryId
        ..ownerId = userId
        ..ownerName = userName
        ..ownerAvatarUrl = userAvatar
        ..title = title
        ..description = description
        ..latitude = latitude
        ..longitude = longitude
        ..city = city
        ..country = country
        ..imageUrls = remoteImageUrls
        ..thumbnailUrl = remoteThumbnailUrl
        ..likeCount = 0
        ..commentCount = 0
        ..createdAt = now
        ..updatedAt = now
        ..isMockLocation = false
        ..cachedAt = now;

      await localDataSource.cacheMemory(cache);

      // Also save to Discover local marker cache so memory instantly appears on map
      final discoverMarker = DiscoverMarker(
        id: memoryId,
        title: title,
        description: description,
        latitude: latitude,
        longitude: longitude,
        type: DiscoverMarkerType.memory,
        imageUrl: remoteThumbnailUrl ?? (remoteImageUrls.isNotEmpty ? remoteImageUrls.first : null),
        geohash: GeohashHelper.encode(latitude, longitude, precision: 9),
        createdAt: now,
        isSponsored: false,
      );
      await DiscoverLocalDataSourceImpl().saveMarkers([
        DiscoverMarkerMapper.toCache(discoverMarker),
      ]);

      return Success(model.toEntity());
    } catch (e, stack) {
      LoggerService.e('Failed to create memory', e, stack);
      return const FailureResult(ServerFailure('Anı oluşturulurken beklenmeyen bir hata meydana geldi.'));
    }
  }

  @override
  Future<Result<void, Failure>> deleteMemory(String memoryId) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('İnternet bağlantısı yok, anı silinemedi.'));
      }
      await remoteDataSource.deleteMemory(memoryId);
      
      // Update local cache
      final cache = await localDataSource.getCachedMemory(memoryId);
      if (cache != null) {
        // Cache soft delete or delete
        cache.title = '[Silinmiş Anı]';
        cache.description = 'Bu anı silinmiştir.';
        cache.imageUrls = [];
        cache.thumbnailUrl = null;
        await localDataSource.cacheMemory(cache);
      }
      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to delete memory', e, stack);
      return const FailureResult(ServerFailure('Anı silinirken hata oluştu.'));
    }
  }

  @override
  Future<Result<Memory, Failure>> getMemory(String memoryId) async {
    try {
      final cache = await localDataSource.getCachedMemory(memoryId);
      final online = await _isOnline();

      if (cache != null) {
        // Return cache immediately (Cache-First)
        if (online) {
          // Sync in background
          _syncMemoryInBackground(memoryId);
        }
        
        // Map to entity
        return Success(Memory(
          id: cache.remoteId ?? '',
          ownerId: cache.ownerId ?? '',
          ownerName: cache.ownerName ?? '',
          ownerAvatarUrl: cache.ownerAvatarUrl,
          title: cache.title ?? '',
          description: cache.description ?? '',
          latitude: cache.latitude ?? 0.0,
          longitude: cache.longitude ?? 0.0,
          city: cache.city ?? '',
          country: cache.country ?? '',
          imageUrls: cache.imageUrls ?? [],
          thumbnailUrl: cache.thumbnailUrl,
          likeCount: cache.likeCount ?? 0,
          commentCount: cache.commentCount ?? 0,
          createdAt: cache.createdAt ?? DateTime.now(),
          updatedAt: cache.updatedAt ?? DateTime.now(),
          isMockLocation: cache.isMockLocation ?? false,
        ));
      }

      if (!online) {
        return const FailureResult(NetworkFailure('İnternet bağlantısı yok ve önbellekte bulunamadı.'));
      }

      final remote = await remoteDataSource.getMemory(memoryId);
      if (remote == null) {
        return const FailureResult(ValidationFailure('Anı bulunamadı.'));
      }

      // Cache it
      final newCache = MemoryCache()
        ..remoteId = remote.id
        ..ownerId = remote.ownerId
        ..ownerName = remote.ownerName
        ..ownerAvatarUrl = remote.ownerAvatarUrl
        ..title = remote.title
        ..description = remote.description
        ..latitude = remote.latitude
        ..longitude = remote.longitude
        ..city = remote.city
        ..country = remote.country
        ..imageUrls = remote.imageUrls
        ..thumbnailUrl = remote.thumbnailUrl
        ..likeCount = remote.likeCount
        ..commentCount = remote.commentCount
        ..createdAt = remote.createdAt
        ..updatedAt = remote.updatedAt
        ..isMockLocation = remote.isMockLocation
        ..cachedAt = DateTime.now();

      await localDataSource.cacheMemory(newCache);

      return Success(remote.toEntity());
    } catch (e, stack) {
      LoggerService.e('Failed to get memory detail', e, stack);
      return const FailureResult(ServerFailure('Anı detayları yüklenemedi.'));
    }
  }

  Future<void> _syncMemoryInBackground(String memoryId) async {
    try {
      final remote = await remoteDataSource.getMemory(memoryId);
      if (remote != null) {
        final cache = await localDataSource.getCachedMemory(memoryId);
        if (cache != null) {
          // Compare and rewrite only on modifications
          bool modified = cache.title != remote.title ||
              cache.description != remote.description ||
              cache.likeCount != remote.likeCount ||
              cache.commentCount != remote.commentCount ||
              cache.thumbnailUrl != remote.thumbnailUrl ||
              cache.imageUrls?.length != remote.imageUrls.length;

          if (modified) {
            cache.title = remote.title;
            cache.description = remote.description;
            cache.likeCount = remote.likeCount;
            cache.commentCount = remote.commentCount;
            cache.thumbnailUrl = remote.thumbnailUrl;
            cache.imageUrls = remote.imageUrls;
            cache.updatedAt = remote.updatedAt;
            cache.cachedAt = DateTime.now();
            await localDataSource.cacheMemory(cache);
            LoggerService.d('Local cache for memory $memoryId synchronized.');
          }
        }
      }
    } catch (e) {
      LoggerService.w('Background sync failed for memory: $memoryId');
    }
  }

  @override
  Future<Result<void, Failure>> toggleLike({required String memoryId, required bool isLiked}) async {
    try {
      // Optimistic update
      await localDataSource.updateMemoryLikeInCache(memoryId, isLiked);

      final online = await _isOnline();
      if (!online) {
        // Return success for offline queue, we don't have pending likes queue for memories
        // but let's assume it updates local and will sync on full sync, or return failure.
        // As per requirements: only offline uploads survive in PendingMemoryUpload.
        return const Success(null);
      }

      await remoteDataSource.toggleLike(
        memoryId: memoryId,
        userId: _currentUserId(),
        isLiked: isLiked,
      );
      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to toggle like on memory $memoryId', e, stack);
      // Rollback cache
      await localDataSource.updateMemoryLikeInCache(memoryId, !isLiked);
      return const FailureResult(ServerFailure('Beğeni işlemi başarısız oldu.'));
    }
  }

  @override
  Future<Result<MemoryComment, Failure>> addComment({
    required String memoryId,
    required String content,
    String? parentId,
  }) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('İnternet bağlantısı yok, yorum eklenemedi.'));
      }

      final commentModel = await remoteDataSource.addComment(
        memoryId: memoryId,
        content: content,
        parentId: parentId,
        userId: _currentUserId(),
        userName: await _currentUserName(),
        userAvatarUrl: await _currentUserAvatar(),
      );

      // Increment comment count in cache
      final cache = await localDataSource.getCachedMemory(memoryId);
      if (cache != null) {
        cache.commentCount = (cache.commentCount ?? 0) + 1;
        await localDataSource.cacheMemory(cache);
      }

      return Success(commentModel.toEntity());
    } catch (e, stack) {
      LoggerService.e('Failed to add comment to memory $memoryId', e, stack);
      return const FailureResult(ServerFailure('Yorum eklenirken hata oluştu.'));
    }
  }

  @override
  Future<Result<List<MemoryComment>, Failure>> getComments(String memoryId) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('İnternet bağlantısı yok, yorumlar yüklenemedi.'));
      }

      final models = await remoteDataSource.getComments(memoryId);
      
      // Build comment hierarchy (replies up to depth 2)
      final List<MemoryComment> topLevel = [];
      final Map<String, List<MemoryComment>> repliesMap = {};

      for (final m in models) {
        if (m.parentId == null) {
          topLevel.add(m.toEntity());
        } else {
          final reply = m.toEntity();
          repliesMap.putIfAbsent(m.parentId!, () => []).add(reply);
        }
      }

      final List<MemoryComment> result = [];
      for (final parent in topLevel) {
        final replies = repliesMap[parent.id] ?? const [];
        result.add(parent.copyWith(replies: replies));
      }

      return Success(result);
    } catch (e, stack) {
      LoggerService.e('Failed to fetch comments for memory $memoryId', e, stack);
      return const FailureResult(ServerFailure('Yorumlar yüklenemedi.'));
    }
  }

  @override
  Future<Result<void, Failure>> reportMemory({
    required String memoryId,
    required MemoryReportReason reason,
    String? details,
  }) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('İnternet bağlantısı yok, rapor gönderilemedi.'));
      }

      await remoteDataSource.reportMemory(
        memoryId: memoryId,
        userId: _currentUserId(),
        reason: reason.value,
        details: details,
      );
      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Failed to report memory $memoryId', e, stack);
      return const FailureResult(ServerFailure('Rapor gönderilirken hata oluştu.'));
    }
  }

  @override
  Future<Result<void, Failure>> syncOfflineQueue() async {
    try {
      final online = await _isOnline();
      if (!online) return const Success(null);

      final pendingUploads = await localDataSource.getPendingUploads();
      if (pendingUploads.isEmpty) return const Success(null);

      LoggerService.i('Flushing offline memory upload queue (${pendingUploads.length} items)...');

      for (final pending in List<PendingMemoryUpload>.from(pendingUploads)) {
        // Skip completed items
        if (pending.status == 'Completed') continue;

        // Set status to Uploading (Improvement #4)
        await localDataSource.updatePendingUploadStatus(pending.id, 'Uploading');

        try {
          final List<String> remoteUrls = [];
          String? remoteThumbUrl;

          final tempMemoryId = const Uuid().v4();
          final userId = _currentUserId();

          // 1. Process files sequentially (EXIF removal, compression) (Improvement #7)
          final List<Map<String, File>> processed = [];
          for (int i = 0; i < pending.localImagePaths.length; i++) {
            final file = File(pending.localImagePaths[i]);
            if (await file.exists()) {
              final proc = await imageProcessor.processImage(file, tempMemoryId, i);
              processed.add(proc);
            }
          }

          // 2. Upload to storage
          for (int i = 0; i < processed.length; i++) {
            final proc = processed[i];
            final compFile = proc['compressed']!;
            final thumbFile = proc['thumbnail']!;

            final compUrl = await remoteDataSource.uploadImage(
              filePath: compFile.path,
              userId: userId,
              memoryId: tempMemoryId,
              fileName: 'image_${i.toString().padLeft(3, '0')}.jpg',
            );
            remoteUrls.add(compUrl);

            if (i == 0) {
              remoteThumbUrl = await remoteDataSource.uploadImage(
                filePath: thumbFile.path,
                userId: userId,
                memoryId: tempMemoryId,
                fileName: 'thumbnail.jpg',
              );
            }
          }

          // 3. Write document to Firestore
          final model = MemoryModel(
            id: tempMemoryId,
            ownerId: userId,
            ownerName: await _currentUserName(),
            ownerAvatarUrl: await _currentUserAvatar(),
            title: pending.title,
            description: pending.description,
            latitude: pending.latitude,
            longitude: pending.longitude,
            city: pending.city,
            country: pending.country,
            imageUrls: remoteUrls,
            thumbnailUrl: remoteThumbUrl ?? (remoteUrls.isNotEmpty ? remoteUrls.first : null),
            likeCount: 0,
            commentCount: 0,
            createdAt: pending.createdAt,
            updatedAt: DateTime.now(),
            isMockLocation: pending.isMockLocation,
          );

          await remoteDataSource.createMemory(model);

          // Update status to Completed (Improvement #4)
          await localDataSource.updatePendingUploadStatus(pending.id, 'Completed');
          
          // Remove from queue
          await localDataSource.removePendingUpload(pending.id);
          LoggerService.i('Offline memory upload successfully synced: ${pending.title}');
        } catch (e) {
          LoggerService.e('Failed to sync offline memory: ${pending.title}', e);
          // Set status to Failed (Improvement #4)
          await localDataSource.updatePendingUploadStatus(pending.id, 'Failed');
        }
      }

      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Offline queue sync execution failed', e, stack);
      return const FailureResult(ServerFailure('Senkronizasyon işlemi sırasında hata oluştu.'));
    }
  }
}
