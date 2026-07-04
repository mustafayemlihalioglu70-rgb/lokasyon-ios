import 'package:freezed_annotation/freezed_annotation.dart';

part 'event.freezed.dart';

@freezed
class Event with _$Event {
  const factory Event({
    required String id,
    required String hostId,
    required String hostName,
    String? hostAvatarUrl,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required String city,
    required String country,
    required DateTime startAt,
    required DateTime endAt,
    required String visibility, // 'public' | 'private'
    required int capacity,
    required int participantCount,
    required String status, // 'active' | 'ended' | 'cancelled'
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isMockLocation,
  }) = _Event;
}
