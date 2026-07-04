import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lokasyon/features/discover/data/repositories_impl/discover_repository_impl.dart';
import 'package:lokasyon/features/discover/data/models/discover_marker_model.dart';
import 'package:lokasyon/features/discover/data/models/discover_marker_cache.dart';
import 'package:lokasyon/features/discover/data/datasources/discover_remote_data_source.dart';
import 'package:lokasyon/features/discover/data/datasources/discover_local_data_source.dart';

class MockDiscoverRemoteDataSource implements DiscoverRemoteDataSource {
  List<DiscoverMarkerModel> mockModels = [];
  bool shouldFail = false;

  @override
  Future<List<DiscoverMarkerModel>> getMarkersInGeohashes({
    required List<String> geohashes,
    required String collection,
    required int limit,
    Map<String, DocumentSnapshot>? cursors,
    Map<String, DocumentSnapshot>? outCursors,
  }) async {
    if (shouldFail) throw Exception('Network error');
    
    // Map collection queries
    String targetType = 'memory';
    if (collection == 'events') targetType = 'event';
    if (collection == 'businesses') targetType = 'business';

    return mockModels.where((m) => m.type == targetType).toList();
  }

  @override
  Future<DiscoverMarkerModel?> getMarkerDetail({required String id, required String type}) async {
    try {
      return mockModels.firstWhere((m) => m.id == id && m.type == type);
    } catch (_) {
      return null;
    }
  }
}

class MockDiscoverLocalDataSource implements DiscoverLocalDataSource {
  List<DiscoverMarkerCache> cachedMarkers = [];

  @override
  Future<List<DiscoverMarkerCache>> getMarkersInBounds({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
  }) async {
    return cachedMarkers.where((m) {
      final lat = m.latitude ?? 0.0;
      final lng = m.longitude ?? 0.0;
      return lat >= minLat && lat <= maxLat && lng >= minLng && lng <= maxLng;
    }).toList();
  }

  @override
  Future<void> saveMarkers(List<DiscoverMarkerCache> markers) async {
    for (final m in markers) {
      cachedMarkers.removeWhere((existing) => existing.remoteId == m.remoteId);
      cachedMarkers.add(m);
    }
  }

  @override
  Future<void> clearExpiredMarkers() async {}

  @override
  Future<void> deleteMarkersByGeohashes(List<String> geohashes) async {}
}

void main() {
  group('DiscoverRepositoryImpl', () {
    late MockDiscoverRemoteDataSource remoteDataSource;
    late MockDiscoverLocalDataSource localDataSource;
    late DiscoverRepositoryImpl repository;

    final mockMarkerModel = DiscoverMarkerModel(
      id: 'm1',
      title: 'Istanbul Memory',
      description: 'Aciklama',
      latitude: 41.0082,
      longitude: 28.9784,
      type: 'memory',
      geohash: 'sxk97c',
      createdAt: DateTime.now(),
    );

    setUp(() {
      remoteDataSource = MockDiscoverRemoteDataSource();
      localDataSource = MockDiscoverLocalDataSource();
      repository = DiscoverRepositoryImpl(
        remoteDataSource: remoteDataSource,
        localDataSource: localDataSource,
      );
    });

    test('should return cached markers immediately', () async {
      // Seed cache
      localDataSource.cachedMarkers.add(
        DiscoverMarkerCache()
          ..remoteId = 'm1'
          ..title = 'Istanbul Memory'
          ..description = 'Aciklama'
          ..latitude = 41.0082
          ..longitude = 28.9784
          ..type = 'memory'
          ..geohash = 'sxk97c'
          ..cachedAt = DateTime.now(),
      );

      final result = await repository.getVisibleMarkers(
        minLat: 41.00,
        maxLat: 41.02,
        minLng: 28.96,
        maxLng: 28.99,
        zoom: 14.0,
      );

      expect(result.isSuccess, true);
      final list = result.value!;
      expect(list.length, 1);
      expect(list.first.id, 'm1');
    });

    test('refreshViewport should fetch from remote, save to cache and return fresh list', () async {
      remoteDataSource.mockModels.add(mockMarkerModel);

      final result = await repository.refreshViewport(
        minLat: 41.00,
        maxLat: 41.02,
        minLng: 28.96,
        maxLng: 28.99,
        zoom: 14.0,
      );

      expect(result.isSuccess, true);
      expect(result.value!.length, 1);
      expect(result.value!.first.id, 'm1');
      
      // Verify local cache is written
      expect(localDataSource.cachedMarkers.length, 1);
      expect(localDataSource.cachedMarkers.first.remoteId, 'm1');
    });

    test('refreshViewport should discard results if a newer sequence ID is triggered', () async {
      remoteDataSource.mockModels.add(mockMarkerModel);

      // Simulate a fast second camera update before the first request finishes
      final firstFuture = repository.refreshViewport(
        minLat: 41.00,
        maxLat: 41.02,
        minLng: 28.96,
        maxLng: 28.99,
        zoom: 14.0,
      );

      final secondFuture = repository.refreshViewport(
        minLat: 41.01,
        maxLat: 41.03,
        minLng: 28.96,
        maxLng: 28.99,
        zoom: 14.0,
      );

      final firstResult = await firstFuture;
      final secondResult = await secondFuture;

      // First request should be canceled/discarded because a newer request started
      expect(firstResult.isFailure, true);
      
      // Second request should succeed
      expect(secondResult.isSuccess, true);
    });
  });
}
