import 'package:freezed_annotation/freezed_annotation.dart';

part 'discover_marker_model.freezed.dart';
part 'discover_marker_model.g.dart';

@freezed
class DiscoverMarkerModel with _$DiscoverMarkerModel {
  const factory DiscoverMarkerModel({
    required String id,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required String type, // 'memory', 'event', 'business', 'sponsoredBusiness'
    String? imageUrl,
    required String geohash,
    @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
    DateTime? createdAt,
    @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
    DateTime? startAt,
    @JsonKey(fromJson: _dateTimeFromTimestamp, toJson: _dateTimeToTimestamp)
    DateTime? endAt,
    @Default(false) bool isSponsored,
  }) = _DiscoverMarkerModel;

  factory DiscoverMarkerModel.fromJson(Map<String, dynamic> json) =>
      _$DiscoverMarkerModelFromJson(json);
}

DateTime? _dateTimeFromTimestamp(dynamic value) {
  if (value == null) return null;
  if (value is String) return DateTime.tryParse(value);
  if (value is DateTime) return value;
  try {
    return (value as dynamic).toDate() as DateTime;
  } catch (_) {
    return null;
  }
}

dynamic _dateTimeToTimestamp(DateTime? dateTime) {
  return dateTime?.toIso8601String();
}
