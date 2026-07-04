import 'dart:async';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/geohash_helper.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/discover_marker.dart';
import '../../domain/repositories/discover_repository.dart';
import '../datasources/discover_remote_data_source.dart';
import '../datasources/discover_local_data_source.dart';
import '../models/discover_marker_mapper.dart';

class DiscoverRepositoryImpl implements DiscoverRepository {
  final DiscoverRemoteDataSource remoteDataSource;
  final DiscoverLocalDataSource localDataSource;

  int _activeSequenceId = 0;
  
  // Track previously prefetched geohashes to avoid duplicate network queries
  final Set<String> _prefetchedGeohashes = {};

  DiscoverRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Result<List<DiscoverMarker>, Failure>> getVisibleMarkers({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
    required double zoom,
    List<String>? filters,
  }) async {
    try {
      // 1. Get from local cache (Isar) immediately
      final cached = await localDataSource.getMarkersInBounds(
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
      );

      final entities = cached.map((c) => DiscoverMarkerMapper.fromCache(c)).toList();
      final filtered = _applyFilters(entities, filters);

      // Trigger cleanup of expired cache entries in background
      unawaited(localDataSource.clearExpiredMarkers().catchError((Object e) {
        LoggerService.e('Stale cache cleanup failed', e);
      }));

      return Success(filtered);
    } catch (e, stack) {
      LoggerService.e('Failed to load visible markers from cache', e, stack);
      return const FailureResult(CacheFailure('Önbellekten veriler yüklenemedi.'));
    }
  }

  @override
  Future<Result<List<DiscoverMarker>, Failure>> search(String query) async {
    try {
      if (query.trim().isEmpty) return const Success([]);

      // In a real production app, this would query algolia or search collections in Firestore.
      // Here we search local cache first, and return matches.
      // If we want a remote search, we can implement it as a mock or query Firestore.
      final bounds = await localDataSource.getMarkersInBounds(
        minLat: -90.0,
        maxLat: 90.0,
        minLng: -180.0,
        maxLng: 180.0,
      );

      final queryLower = query.toLowerCase().trim();
      final matched = bounds
          .map((c) => DiscoverMarkerMapper.fromCache(c))
          .where((m) =>
              m.title.toLowerCase().contains(queryLower) ||
              m.description.toLowerCase().contains(queryLower))
          .toList();

      return Success(matched);
    } catch (e, stack) {
      LoggerService.e('Search failed', e, stack);
      return const FailureResult(ServerFailure('Arama işlemi başarısız oldu.'));
    }
  }

  @override
  Future<Result<DiscoverMarker, Failure>> getMarkerDetail(String id, String type) async {
    try {
      final remoteModel = await remoteDataSource.getMarkerDetail(id: id, type: type);
      if (remoteModel != null) {
        final entity = DiscoverMarkerMapper.toEntity(remoteModel);
        // Update local cache
        await localDataSource.saveMarkers([DiscoverMarkerMapper.toCache(entity)]);
        return Success(entity);
      }
      return const FailureResult(ServerFailure('Marker detayı bulunamadı.'));
    } catch (e, stack) {
      LoggerService.e('Failed to get marker detail', e, stack);
      return const FailureResult(ServerFailure('Marker detayı yüklenemedi.'));
    }
  }

  @override
  Future<void> prefetchVisibleTiles({
    required double centerLat,
    required double centerLng,
    required double latDelta,
    required double lngDelta,
    required double zoom,
  }) async {
    try {
      // 1. Calculate expanded bounds (1.5x of the viewport)
      final minLat = centerLat - (latDelta * 0.75);
      final maxLat = centerLat + (latDelta * 0.75);
      final minLng = centerLng - (lngDelta * 0.75);
      final maxLng = centerLng + (lngDelta * 0.75);

      final precision = GeohashHelper.getPrecisionForZoom(zoom);
      final geohashes = GeohashHelper.getGeohashesInBounds(
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
        precision: precision,
      );

      // Filter out geohashes that have already been prefetched
      final newGeohashes = geohashes.where((gh) => !_prefetchedGeohashes.contains(gh)).toList();
      if (newGeohashes.isEmpty) return;

      LoggerService.d('Prefetching ${newGeohashes.length} new geohashes around center');

      // Fetch from Firestore and cache in background
      await _fetchAndCacheGeohashes(newGeohashes);
      _prefetchedGeohashes.addAll(newGeohashes);
    } catch (e, stack) {
      LoggerService.e('Failed to prefetch tiles', e, stack);
    }
  }

  /// Refreshes the active viewport from Firestore. Implements Request Sequence validation.
  Future<Result<List<DiscoverMarker>, Failure>> refreshViewport({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
    required double zoom,
    List<String>? filters,
  }) async {
    final sequenceId = ++_activeSequenceId;
    LoggerService.d('Refreshing viewport starting. Sequence ID: $sequenceId');

    try {
      final precision = GeohashHelper.getPrecisionForZoom(zoom);
      final geohashes = GeohashHelper.getGeohashesInBounds(
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
        precision: precision,
      );

      // Check for cancelation before remote call
      if (sequenceId != _activeSequenceId) {
        LoggerService.w('Remote request sequence $sequenceId canceled before network call.');
        return const FailureResult(ServerFailure('İstek iptal edildi.'));
      }

      final List<DiscoverMarker> allFetched = [];

      // Query collections: memories, events, businesses
      final collectionsToQuery = ['memories', 'events', 'businesses'];
      for (final collection in collectionsToQuery) {
        final models = await remoteDataSource.getMarkersInGeohashes(
          geohashes: geohashes,
          collection: collection,
          limit: 100,
        );

        // Map to entity
        for (final m in models) {
          allFetched.add(DiscoverMarkerMapper.toEntity(m));
        }
      }

      // Check sequence ID after slow remote call
      if (sequenceId != _activeSequenceId) {
        LoggerService.w('Remote request sequence $sequenceId discarded. A newer camera movement has occurred.');
        return const FailureResult(ServerFailure('Yeni kamera hareketi nedeniyle istek iptal edildi.'));
      }

      // Save to local cache whenever markers are fetched
      if (allFetched.isNotEmpty) {
        final cacheModels = allFetched.map((e) => DiscoverMarkerMapper.toCache(e)).toList();
        await localDataSource.saveMarkers(cacheModels);
        _prefetchedGeohashes.addAll(geohashes);
      }

      // Filter and return the result
      final filtered = _applyFilters(allFetched, filters);
      return Success(filtered);
    } catch (e, stack) {
      LoggerService.e('Failed to refresh viewport from remote', e, stack);
      return const FailureResult(ServerFailure('Sunucudan veriler güncellenemedi.'));
    }
  }

  Future<void> _fetchAndCacheGeohashes(List<String> geohashes) async {
    final collections = ['memories', 'events', 'businesses'];
    final List<DiscoverMarker> allFetched = [];

    for (final col in collections) {
      final models = await remoteDataSource.getMarkersInGeohashes(
        geohashes: geohashes,
        collection: col,
        limit: 50,
      );
      for (final m in models) {
        allFetched.add(DiscoverMarkerMapper.toEntity(m));
      }
    }

    if (allFetched.isNotEmpty) {
      final cacheModels = allFetched.map((e) => DiscoverMarkerMapper.toCache(e)).toList();
      await localDataSource.saveMarkers(cacheModels);
    }
  }

  List<DiscoverMarker> _applyFilters(List<DiscoverMarker> markers, List<String>? filters) {
    if (filters == null || filters.isEmpty) return markers;

    return markers.where((m) {
      final typeStr = m.type.name;
      
      // Special filters matching
      // filters: ['memories', 'events', 'businesses', 'sponsored']
      if (filters.contains('sponsored') && m.isSponsored) {
        return true;
      }
      
      if (filters.contains('memories') && typeStr == 'memory') return true;
      if (filters.contains('events') && typeStr == 'event') return true;
      if (filters.contains('businesses') && (typeStr == 'business' || typeStr == 'sponsoredBusiness')) return true;

      return false;
    }).toList();
  }
}
