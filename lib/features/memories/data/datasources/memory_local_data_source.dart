import 'package:isar/isar.dart';
import '../../../../core/services/isar_service.dart';
import '../models/memory_cache.dart';
import '../models/pending_memory_upload.dart';

abstract class MemoryLocalDataSource {
  Future<MemoryCache?> getCachedMemory(String memoryId);
  Future<void> cacheMemory(MemoryCache memory);
  Future<void> cacheMemories(List<MemoryCache> memories);
  Future<List<MemoryCache>> getCachedMemories();
  Future<void> updateMemoryLikeInCache(String memoryId, bool isLiked);
  
  // Pending upload queue operations
  Future<void> queuePendingUpload(PendingMemoryUpload upload);
  Future<void> updatePendingUploadStatus(int id, String status);
  Future<List<PendingMemoryUpload>> getPendingUploads();
  Future<void> removePendingUpload(int id);
}

class MemoryLocalDataSourceImpl implements MemoryLocalDataSource {
  Isar get _isar => IsarService.instance;

  @override
  Future<MemoryCache?> getCachedMemory(String memoryId) async {
    return _isar.memoryCaches.filter().remoteIdEqualTo(memoryId).findFirst();
  }

  @override
  Future<void> cacheMemory(MemoryCache memory) async {
    await _isar.writeTxn(() async {
      await _isar.memoryCaches.put(memory);
    });
  }

  @override
  Future<void> cacheMemories(List<MemoryCache> memories) async {
    await _isar.writeTxn(() async {
      await _isar.memoryCaches.putAll(memories);
    });
  }

  @override
  Future<List<MemoryCache>> getCachedMemories() async {
    return _isar.memoryCaches.where().sortByCreatedAtDesc().findAll();
  }

  @override
  Future<void> updateMemoryLikeInCache(String memoryId, bool isLiked) async {
    await _isar.writeTxn(() async {
      final cache = await _isar.memoryCaches.filter().remoteIdEqualTo(memoryId).findFirst();
      if (cache != null) {
        cache.likeCount = isLiked ? (cache.likeCount ?? 0) + 1 : (cache.likeCount ?? 1) - 1;
        await _isar.memoryCaches.put(cache);
      }
    });
  }

  @override
  Future<void> queuePendingUpload(PendingMemoryUpload upload) async {
    await _isar.writeTxn(() async {
      await _isar.pendingMemoryUploads.put(upload);
    });
  }

  @override
  Future<void> updatePendingUploadStatus(int id, String status) async {
    await _isar.writeTxn(() async {
      final upload = await _isar.pendingMemoryUploads.get(id);
      if (upload != null) {
        upload.status = status;
        await _isar.pendingMemoryUploads.put(upload);
      }
    });
  }

  @override
  Future<List<PendingMemoryUpload>> getPendingUploads() async {
    return _isar.pendingMemoryUploads.where().sortByCreatedAt().findAll();
  }

  @override
  Future<void> removePendingUpload(int id) async {
    await _isar.writeTxn(() async {
      await _isar.pendingMemoryUploads.delete(id);
    });
  }
}
