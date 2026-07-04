import 'package:freezed_annotation/freezed_annotation.dart';

part 'discover_marker.freezed.dart';

enum DiscoverMarkerType {
  memory,
  event,
  business,
  sponsoredBusiness;

  String get value => name;

  static DiscoverMarkerType fromString(String val) {
    return DiscoverMarkerType.values.firstWhere(
      (e) => e.name == val,
      orElse: () => DiscoverMarkerType.memory,
    );
  }
}

@freezed
class DiscoverMarker with _$DiscoverMarker {
  const factory DiscoverMarker({
    required String id,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required DiscoverMarkerType type,
    String? imageUrl,
    required String geohash,
    DateTime? createdAt,
    DateTime? startAt,
    DateTime? endAt,
    @Default(false) bool isSponsored,
  }) = _DiscoverMarker;
}
