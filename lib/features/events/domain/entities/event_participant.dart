import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_participant.freezed.dart';

@freezed
class EventParticipant with _$EventParticipant {
  const factory EventParticipant({
    required String userId,
    required String userName,
    String? userAvatarUrl,
    required DateTime joinedAt,
  }) = _EventParticipant;
}
