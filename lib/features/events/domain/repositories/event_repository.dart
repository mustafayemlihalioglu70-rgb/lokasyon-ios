import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/event.dart';
import '../entities/event_comment.dart';
import '../entities/event_participant.dart';

abstract class EventRepository {
  Future<Result<Event, Failure>> createEvent({
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    required DateTime startAt,
    required DateTime endAt,
    required String visibility,
    required int capacity,
    required String city,
    required String country,
  });

  Future<Result<Event, Failure>> updateEvent({
    required String eventId,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    int? capacity,
  });

  Future<Result<Event, Failure>> getEvent(String eventId);

  Future<Result<void, Failure>> cancelEvent(String eventId);

  Future<Result<void, Failure>> joinEvent(String eventId);

  Future<Result<void, Failure>> leaveEvent(String eventId);

  Future<Result<List<EventParticipant>, Failure>> getParticipants(String eventId);

  Future<Result<List<EventComment>, Failure>> getComments(String eventId);

  Future<Result<EventComment, Failure>> addComment({
    required String eventId,
    required String content,
    String? parentId,
  });

  Future<Result<void, Failure>> syncOfflineQueue();
}
