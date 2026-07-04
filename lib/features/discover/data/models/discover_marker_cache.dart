import 'package:isar/isar.dart';

part 'discover_marker_cache.g.dart';

@collection
class DiscoverMarkerCache {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? remoteId;

  String? type; // 'memory', 'event', 'business', 'sponsoredBusiness'
  String? title;
  String? description;
  double? latitude;
  double? longitude;
  String? imageUrl;
  String? geohash;
  
  // Extra fields for events/businesses
  DateTime? createdAt;
  DateTime? startAt;
  DateTime? endAt;
  bool? isSponsored;
  
  // Cache lifecycle
  DateTime? cachedAt;
}
