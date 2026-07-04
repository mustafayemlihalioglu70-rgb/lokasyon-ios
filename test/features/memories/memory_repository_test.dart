import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/features/memories/data/repositories_impl/memory_repository_impl.dart';
import 'package:lokasyon/features/memories/data/models/memory_model.dart';
import 'package:lokasyon/features/memories/data/models/memory_comment_model.dart';
import 'package:lokasyon/features/memories/data/models/memory_cache.dart';
import 'package:lokasyon/features/memories/data/models/pending_memory_upload.dart';
import 'package:lokasyon/features/memories/data/datasources/memory_remote_data_source.dart';
import 'package:lokasyon/features/memories/data/datasources/memory_local_data_source.dart';
import 'package:lokasyon/features/memories/data/datasources/memory_image_processor.dart';

class MockRemoteDataSource implements MemoryRemoteDataSource {
  List<MemoryModel> mockMemories = [];
  List<MemoryCommentModel> mockComments = [];
  bool createCalled = false;
  bool deleteCalled = false;
  bool toggleLikeCalled = false;
  bool addCommentCalled = false;
  bool reportCalled = false;
  int uploadImageCalls = 0;

  @override
  Future<MemoryModel?> getMemory(String memoryId) async {
    final list = mockMemories.where((m) => m.id == memoryId);
    return list.isNotEmpty ? list.first : null;
  }

  @override
  Future<void> createMemory(MemoryModel memory) async {
    createCalled = true;
    mockMemories.add(memory);
  }

  @override
  Future<void> deleteMemory(String memoryId) async {
    deleteCalled = true;
    mockMemories.removeWhere((m) => m.id == memoryId);
  }

  @override
  Future<void> toggleLike({required String memoryId, required String userId, required bool isLiked}) async {
    toggleLikeCalled = true;
  }

  @override
  Future<bool> checkIsLiked({required String memoryId, required String userId}) async => false;

  @override
  Future<MemoryCommentModel> addComment({
    required String memoryId,
    required String content,
    String? parentId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  }) async {
    addCommentCalled = true;
    final c = MemoryCommentModel(
      id: 'c1',
      memoryId: memoryId,
      authorId: userId,
      authorName: userName,
      content: content,
      parentId: parentId,
      createdAt: DateTime.now(),
      likeCount: 0,
    );
    mockComments.add(c);
    return c;
  }

  @override
  Future<List<MemoryCommentModel>> getComments(String memoryId) async => mockComments;

  @override
  Future<void> reportMemory({
    required String memoryId,
    required String userId,
    required String reason,
    String? details,
  }) async {
    reportCalled = true;
  }

  @override
  Future<String> uploadImage({
    required String filePath,
    required String userId,
    required String memoryId,
    required String fileName,
  }) async {
    uploadImageCalls++;
    return 'http://storage.com/$fileName';
  }
}

class MockLocalDataSource implements MemoryLocalDataSource {
  List<MemoryCache> mockCachedMemories = [];
  List<PendingMemoryUpload> mockPendingUploads = [];
  bool cacheMemoryCalled = false;
  bool queueUploadCalled = false;

  @override
  Future<MemoryCache?> getCachedMemory(String memoryId) async {
    final list = mockCachedMemories.where((c) => c.remoteId == memoryId);
    return list.isNotEmpty ? list.first : null;
  }

  @override
  Future<void> cacheMemory(MemoryCache memory) async {
    cacheMemoryCalled = true;
    mockCachedMemories.add(memory);
  }

  @override
  Future<void> cacheMemories(List<MemoryCache> memories) async {
    mockCachedMemories.addAll(memories);
  }

  @override
  Future<List<MemoryCache>> getCachedMemories() async => mockCachedMemories;

  @override
  Future<void> updateMemoryLikeInCache(String memoryId, bool isLiked) async {}

  @override
  Future<void> queuePendingUpload(PendingMemoryUpload upload) async {
    queueUploadCalled = true;
    upload.id = mockPendingUploads.length + 1;
    mockPendingUploads.add(upload);
  }

  @override
  Future<void> updatePendingUploadStatus(int id, String status) async {
    final item = mockPendingUploads.firstWhere((u) => u.id == id);
    item.status = status;
  }

  @override
  Future<List<PendingMemoryUpload>> getPendingUploads() async => mockPendingUploads;

  @override
  Future<void> removePendingUpload(int id) async {
    mockPendingUploads.removeWhere((u) => u.id == id);
  }
}

class MockImageProcessor implements MemoryImageProcessor {
  int processCalls = 0;

  @override
  Future<Map<String, File>> processImage(File originalFile, String id, int index) async {
    processCalls++;
    return {
      'compressed': originalFile,
      'thumbnail': originalFile,
    };
  }
}

void main() {
  group('MemoryRepository unit tests', () {
    late MockRemoteDataSource remote;
    late MockLocalDataSource local;
    late MockImageProcessor imgProc;
    late MemoryRepositoryImpl repository;

    setUp(() {
      remote = MockRemoteDataSource();
      local = MockLocalDataSource();
      imgProc = MockImageProcessor();
      repository = MemoryRepositoryImpl(
        remoteDataSource: remote,
        localDataSource: local,
        imageProcessor: imgProc,
        isOnlineOverride: () => true, // default online
        currentUserIdOverride: () => 'test_user',
        currentUserNameOverride: () => 'Test User',
      );
    });

    test('should validate maximum image count limit (limit to 10)', () async {
      final largeImageList = List.generate(11, (index) => 'test_path_$index.jpg');
      final result = await repository.createMemory(
        title: 'Title',
        description: 'Desc',
        localImagePaths: largeImageList,
        latitude: 41.0,
        longitude: 29.0,
        city: 'Istanbul',
        country: 'Turkey',
      );

      expect(result.isFailure, true);
      expect(result.failure!.message, contains('Maksimum 10 adet fotoğraf'));
    });

    test('should validate local file path existence', () async {
      final result = await repository.createMemory(
        title: 'Title',
        description: 'Desc',
        localImagePaths: ['non_existent_file.jpg'],
        latitude: 41.0,
        longitude: 29.0,
        city: 'Istanbul',
        country: 'Turkey',
      );

      expect(result.isFailure, true);
      expect(result.failure!.message, contains('Dosya bulunamadı'));
    });

    test('should queue local upload with status Pending when offline', () async {
      repository.isOnlineOverride = () => false; // offline

      // Create a dummy file to bypass existence check
      final file = File('test_memory_temp.jpg');
      await file.writeAsString('dummy_bytes');
      addTearDown(() async {
        if (await file.exists()) await file.delete();
      });

      final result = await repository.createMemory(
        title: 'Offline Memory',
        description: 'Description',
        localImagePaths: [file.path],
        latitude: 41.05,
        longitude: 29.02,
        city: 'Istanbul',
        country: 'Turkey',
      );

      expect(result.isSuccess, true);
      expect(local.queueUploadCalled, true);
      expect(local.mockPendingUploads.length, 1);
      expect(local.mockPendingUploads[0].status, 'Pending');
      expect(remote.createCalled, false); // remote should not be called
    });

    test('should run sequential processing before uploading when online', () async {
      repository.isOnlineOverride = () => true; // online

      final file = File('test_memory_temp2.jpg');
      await file.writeAsString('dummy_bytes');
      addTearDown(() async {
        if (await file.exists()) await file.delete();
      });

      final result = await repository.createMemory(
        title: 'Online Memory',
        description: 'Description',
        localImagePaths: [file.path],
        latitude: 41.05,
        longitude: 29.02,
        city: 'Istanbul',
        country: 'Turkey',
      );

      expect(result.isSuccess, true);
      expect(imgProc.processCalls, 1);
      expect(remote.uploadImageCalls, 2); // 1 compressed + 1 thumbnail for index 0
      expect(remote.createCalled, true);
      expect(local.cacheMemoryCalled, true);
    });

    test('should sync offline queue sequentially and update status to Completed', () async {
      repository.isOnlineOverride = () => true;

      final file = File('test_memory_temp3.jpg');
      await file.writeAsString('dummy_bytes');
      addTearDown(() async {
        if (await file.exists()) await file.delete();
      });

      // Seed the offline queue
      local.mockPendingUploads = [
        PendingMemoryUpload()
          ..id = 1
          ..title = 'Offline Memory'
          ..description = 'Description'
          ..latitude = 41.0
          ..longitude = 29.0
          ..city = 'Istanbul'
          ..country = 'Turkey'
          ..localImagePaths = [file.path]
          ..status = 'Pending'
          ..isMockLocation = false
          ..createdAt = DateTime.now()
      ];

      final syncResult = await repository.syncOfflineQueue();

      expect(syncResult.isSuccess, true);
      expect(remote.createCalled, true);
      expect(local.mockPendingUploads.isEmpty, true); // should be removed from queue
    });
  });
}
