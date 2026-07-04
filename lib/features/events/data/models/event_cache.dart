import 'package:isar/isar.dart';

part 'event_cache.g.dart';

@collection
class EventCache {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  String? remoteId;

  String? hostId;
  String? hostName;
  String? hostAvatarUrl;
  String? title;
  String? description;
  double? latitude;
  double? longitude;
  String? city;
  String? country;
  DateTime? startAt;
  DateTime? endAt;
  String? visibility;
  int? capacity;
  int? participantCount;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? isMockLocation;

  DateTime? cachedAt;
}
