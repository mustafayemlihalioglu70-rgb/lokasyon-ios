import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/services/logger_service.dart';
import '../models/event_model.dart';
import '../models/event_participant_model.dart';
import '../models/event_comment_model.dart';

abstract class EventRemoteDataSource {
  Future<EventModel?> getEvent(String eventId);
  Future<void> createEvent(EventModel event);
  Future<void> updateEvent(EventModel event);
  Future<void> cancelEvent(String eventId);
  Future<void> joinEvent({
    required String eventId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  });
  Future<void> leaveEvent({
    required String eventId,
    required String userId,
  });
  Future<List<EventParticipantModel>> getParticipants(String eventId);
  Future<List<EventCommentModel>> getComments(String eventId);
  Future<EventCommentModel> addComment({
    required String eventId,
    required String content,
    String? parentId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  });
  Future<void> reportEvent({
    required String eventId,
    required String userId,
    required String reason,
    String? details,
  });
}

class EventRemoteDataSourceImpl implements EventRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<EventModel?> getEvent(String eventId) async {
    try {
      final doc = await _firestore.collection('events').doc(eventId).get();
      if (!doc.exists || doc.data() == null) return null;
      return EventModel.fromJson({
        ...doc.data()!,
        'id': doc.id,
      });
    } catch (e, stack) {
      LoggerService.e('Failed to fetch event from remote: $eventId', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> createEvent(EventModel event) async {
    try {
      await _firestore.collection('events').doc(event.id).set(event.toFirestore());
    } catch (e, stack) {
      LoggerService.e('Failed to write event to Firestore: ${event.id}', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> updateEvent(EventModel event) async {
    try {
      await _firestore.collection('events').doc(event.id).update({
        'title': event.title,
        'description': event.description,
        'startAt': Timestamp.fromDate(event.startAt),
        'endAt': Timestamp.fromDate(event.endAt),
        'capacity': event.capacity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      LoggerService.e('Failed to update event: ${event.id}', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> cancelEvent(String eventId) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      LoggerService.e('Failed to cancel event: $eventId', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> joinEvent({
    required String eventId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  }) async {
    try {
      final eventRef = _firestore.collection('events').doc(eventId);
      final participantRef = eventRef.collection('participants').doc(userId);

      await _firestore.runTransaction((transaction) async {
        final eventDoc = await transaction.get(eventRef);
        if (!eventDoc.exists) {
          throw Exception('Etkinlik bulunamadı.');
        }

        final eventData = eventDoc.data()!;
        final status = eventData['status'] as String? ?? 'active';
        if (status != 'active') {
          throw Exception('Bu etkinlik aktif değil.');
        }

        final endAtTimestamp = eventData['endAt'] as Timestamp?;
        if (endAtTimestamp != null && endAtTimestamp.toDate().isBefore(DateTime.now())) {
          throw Exception('Bu etkinliğin süresi geçmiş.');
        }

        final capacity = (eventData['capacity'] as num?)?.toInt() ?? 0;
        final currentCount = (eventData['participantCount'] as num?)?.toInt() ?? 0;

        final participantDoc = await transaction.get(participantRef);
        if (participantDoc.exists) {
          return;
        }

        if (capacity > 0 && currentCount >= capacity) {
          throw Exception('Etkinlik kapasitesi dolu.');
        }

        final participant = EventParticipantModel(
          userId: userId,
          userName: userName,
          userAvatarUrl: userAvatarUrl,
          joinedAt: DateTime.now(),
        );

        transaction.set(participantRef, participant.toFirestore());
        transaction.update(eventRef, {
          'participantCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e, stack) {
      LoggerService.e('Failed to join event transaction: $eventId', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> leaveEvent({required String eventId, required String userId}) async {
    try {
      final eventRef = _firestore.collection('events').doc(eventId);
      final participantRef = eventRef.collection('participants').doc(userId);

      await _firestore.runTransaction((transaction) async {
        final participantDoc = await transaction.get(participantRef);
        if (!participantDoc.exists) {
          return;
        }

        transaction.delete(participantRef);
        transaction.update(eventRef, {
          'participantCount': FieldValue.increment(-1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e, stack) {
      LoggerService.e('Failed to leave event transaction: $eventId', e, stack);
      rethrow;
    }
  }

  @override
  Future<List<EventParticipantModel>> getParticipants(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('events')
          .doc(eventId)
          .collection('participants')
          .orderBy('joinedAt', descending: false)
          .get();

      return snapshot.docs.map((doc) {
        return EventParticipantModel.fromJson({
          ...doc.data(),
          'userId': doc.id,
        });
      }).toList();
    } catch (e, stack) {
      LoggerService.e('Failed to get participants for event: $eventId', e, stack);
      rethrow;
    }
  }

  @override
  Future<List<EventCommentModel>> getComments(String eventId) async {
    try {
      final snapshot = await _firestore
          .collection('events')
          .doc(eventId)
          .collection('comments')
          .orderBy('createdAt', descending: false)
          .get();

      return snapshot.docs.map((doc) {
        return EventCommentModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    } catch (e, stack) {
      LoggerService.e('Failed to get comments for event: $eventId', e, stack);
      rethrow;
    }
  }

  @override
  Future<EventCommentModel> addComment({
    required String eventId,
    required String content,
    String? parentId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  }) async {
    try {
      final commentsRef = _firestore
          .collection('events')
          .doc(eventId)
          .collection('comments')
          .doc();

      final model = EventCommentModel(
        id: commentsRef.id,
        eventId: eventId,
        authorId: userId,
        authorName: userName,
        authorAvatarUrl: userAvatarUrl,
        content: content,
        parentId: parentId,
        createdAt: DateTime.now(),
      );

      await commentsRef.set(model.toFirestore());
      return model;
    } catch (e, stack) {
      LoggerService.e('Failed to add comment on event: $eventId', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> reportEvent({
    required String eventId,
    required String userId,
    required String reason,
    String? details,
  }) async {
    try {
      final reportRef = _firestore.collection('event_reports').doc();
      await reportRef.set({
        'eventId': eventId,
        'userId': userId,
        'reason': reason,
        'details': details,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      LoggerService.e('Failed to report event: $eventId', e, stack);
      rethrow;
    }
  }
}
