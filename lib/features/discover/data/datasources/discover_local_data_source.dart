import 'package:isar/isar.dart';
import '../../../../core/services/isar_service.dart';
import '../models/discover_marker_cache.dart';

abstract class DiscoverLocalDataSource {
  Future<List<DiscoverMarkerCache>> getMarkersInBounds({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
  });

  Future<void> saveMarkers(List<DiscoverMarkerCache> markers);

  Future<void> clearExpiredMarkers();

  Future<void> deleteMarkersByGeohashes(List<String> geohashes);
}

class DiscoverLocalDataSourceImpl implements DiscoverLocalDataSource {
  Isar get _isar => IsarService.instance;

  @override
  Future<List<DiscoverMarkerCache>> getMarkersInBounds({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
  }) async {
    // Isar range query on latitude
    final results = await _isar.discoverMarkerCaches
        .filter()
        .latitudeGreaterThan(minLat)
        .and()
        .latitudeLessThan(maxLat)
        .findAll();

    // Client-side filtering on longitude
    return results.where((marker) {
      final lng = marker.longitude ?? 0.0;
      return lng >= minLng && lng <= maxLng;
    }).toList();
  }

  @override
  Future<void> saveMarkers(List<DiscoverMarkerCache> markers) async {
    if (markers.isEmpty) return;
    await _isar.writeTxn(() async {
      await _isar.discoverMarkerCaches.putAll(markers);
    });
  }

  @override
  Future<void> clearExpiredMarkers() async {
    final now = DateTime.now();
    final memoryEventExpiry = now.subtract(const Duration(minutes: 5));
    final businessExpiry = now.subtract(const Duration(minutes: 30));

    await _isar.writeTxn(() async {
      // Find expired memory/event markers
      final expiredMemoriesEvents = await _isar.discoverMarkerCaches
          .filter()
          .cachedAtLessThan(memoryEventExpiry)
          .and()
          .group((q) => q.typeEqualTo('memory').or().typeEqualTo('event'))
          .findAll();

      // Find expired business markers
      final expiredBusinesses = await _isar.discoverMarkerCaches
          .filter()
          .cachedAtLessThan(businessExpiry)
          .and()
          .group((q) => q.typeEqualTo('business').or().typeEqualTo('sponsoredBusiness'))
          .findAll();

      final allExpiredIds = [
        ...expiredMemoriesEvents.map((e) => e.id),
        ...expiredBusinesses.map((e) => e.id),
      ];

      if (allExpiredIds.isNotEmpty) {
        await _isar.discoverMarkerCaches.deleteAll(allExpiredIds);
      }
    });
  }

  @override
  Future<void> deleteMarkersByGeohashes(List<String> geohashes) async {
    if (geohashes.isEmpty) return;
    await _isar.writeTxn(() async {
      final List<int> idsToDelete = [];
      for (final gh in geohashes) {
        final matches = await _isar.discoverMarkerCaches
            .filter()
            .geohashStartsWith(gh)
            .findAll();
        idsToDelete.addAll(matches.map((m) => m.id));
      }
      if (idsToDelete.isNotEmpty) {
        await _isar.discoverMarkerCaches.deleteAll(idsToDelete);
      }
    });
  }
}
