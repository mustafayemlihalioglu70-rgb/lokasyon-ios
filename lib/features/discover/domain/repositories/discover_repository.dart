import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../entities/discover_marker.dart';

abstract class DiscoverRepository {
  /// Fetches markers within the visible bounds (from local cache and background remote sync).
  Future<Result<List<DiscoverMarker>, Failure>> getVisibleMarkers({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
    required double zoom,
    List<String>? filters,
  });

  /// Searches for cities, memories, events, or businesses.
  Future<Result<List<DiscoverMarker>, Failure>> search(String query);

  /// Loads full details of a specific marker.
  Future<Result<DiscoverMarker, Failure>> getMarkerDetail(String id, String type);

  /// Prefetches surrounding tiles (larger bounding box) into the local cache.
  Future<void> prefetchVisibleTiles({
    required double centerLat,
    required double centerLng,
    required double latDelta,
    required double lngDelta,
    required double zoom,
  });
}
