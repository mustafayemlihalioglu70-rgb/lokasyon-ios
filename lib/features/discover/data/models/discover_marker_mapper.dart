import '../../domain/entities/discover_marker.dart';
import 'discover_marker_model.dart';
import 'discover_marker_cache.dart';

class DiscoverMarkerMapper {
  DiscoverMarkerMapper._();

  static DiscoverMarker toEntity(DiscoverMarkerModel model) {
    return DiscoverMarker(
      id: model.id,
      title: model.title,
      description: model.description,
      latitude: model.latitude,
      longitude: model.longitude,
      type: DiscoverMarkerType.fromString(model.type),
      imageUrl: model.imageUrl,
      geohash: model.geohash,
      createdAt: model.createdAt,
      startAt: model.startAt,
      endAt: model.endAt,
      isSponsored: model.isSponsored,
    );
  }

  static DiscoverMarkerModel fromEntity(DiscoverMarker entity) {
    return DiscoverMarkerModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      latitude: entity.latitude,
      longitude: entity.longitude,
      type: entity.type.name,
      imageUrl: entity.imageUrl,
      geohash: entity.geohash,
      createdAt: entity.createdAt,
      startAt: entity.startAt,
      endAt: entity.endAt,
      isSponsored: entity.isSponsored,
    );
  }

  static DiscoverMarker fromCache(DiscoverMarkerCache cache) {
    return DiscoverMarker(
      id: cache.remoteId ?? '',
      title: cache.title ?? '',
      description: cache.description ?? '',
      latitude: cache.latitude ?? 0.0,
      longitude: cache.longitude ?? 0.0,
      type: DiscoverMarkerType.fromString(cache.type ?? 'memory'),
      imageUrl: cache.imageUrl,
      geohash: cache.geohash ?? '',
      createdAt: cache.createdAt,
      startAt: cache.startAt,
      endAt: cache.endAt,
      isSponsored: cache.isSponsored ?? false,
    );
  }

  static DiscoverMarkerCache toCache(DiscoverMarker entity) {
    return DiscoverMarkerCache()
      ..remoteId = entity.id
      ..title = entity.title
      ..description = entity.description
      ..latitude = entity.latitude
      ..longitude = entity.longitude
      ..type = entity.type.name
      ..imageUrl = entity.imageUrl
      ..geohash = entity.geohash
      ..createdAt = entity.createdAt
      ..startAt = entity.startAt
      ..endAt = entity.endAt
      ..isSponsored = entity.isSponsored
      ..cachedAt = DateTime.now();
  }
}
