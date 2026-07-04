import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/features/events/data/repositories_impl/event_repository_impl.dart';
import 'package:lokasyon/features/events/data/models/event_model.dart';
import 'package:lokasyon/features/events/data/models/event_participant_model.dart';
import 'package:lokasyon/features/events/data/models/event_comment_model.dart';
import 'package:lokasyon/features/events/data/models/event_cache.dart';
import 'package:lokasyon/features/events/data/models/pending_event_action.dart';
import 'package:lokasyon/features/events/data/datasources/event_remote_data_source.dart';
import 'package:lokasyon/features/events/data/datasources/event_local_data_source.dart';

class MockEventRemoteDataSource implements EventRemoteDataSource {
  List<EventModel> mockEvents = [];
  List<EventParticipantModel> mockParticipants = [];
  List<EventCommentModel> mockComments = [];

  bool createCalled = false;
  bool updateCalled = false;
  bool cancelCalled = false;
  bool joinCalled = false;
  bool leaveCalled = false;

  @override
  Future<EventModel?> getEvent(String eventId) async {
    final list = mockEvents.where((e) => e.id == eventId);
    return list.isNotEmpty ? list.first : null;
  }

  @override
  Future<void> createEvent(EventModel event) async {
    createCalled = true;
    mockEvents.add(event);
  }

  @override
  Future<void> updateEvent(EventModel event) async {
    updateCalled = true;
    mockEvents.removeWhere((e) => e.id == event.id);
    mockEvents.add(event);
  }

  @override
  Future<void> cancelEvent(String eventId) async {
    cancelCalled = true;
    final index = mockEvents.indexWhere((e) => e.id == eventId);
    if (index != -1) {
      final old = mockEvents[index];
      mockEvents[index] = EventModel(
        id: old.id,
        hostId: old.hostId,
        hostName: old.hostName,
        hostAvatarUrl: old.hostAvatarUrl,
        title: old.title,
        description: old.description,
        latitude: old.latitude,
        longitude: old.longitude,
        city: old.city,
        country: old.country,
        startAt: old.startAt,
        endAt: old.endAt,
        visibility: old.visibility,
        capacity: old.capacity,
        participantCount: old.participantCount,
        status: 'cancelled',
        createdAt: old.createdAt,
        updatedAt: DateTime.now(),
        isMockLocation: old.isMockLocation,
      );
    }
  }

  @override
  Future<void> joinEvent({
    required String eventId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  }) async {
    joinCalled = true;
    mockParticipants.add(EventParticipantModel(
      userId: userId,
      userName: userName,
      userAvatarUrl: userAvatarUrl,
      joinedAt: DateTime.now(),
    ));
  }

  @override
  Future<void> leaveEvent({required String eventId, required String userId}) async {
    leaveCalled = true;
    mockParticipants.removeWhere((p) => p.userId == userId);
  }

  @override
  Future<List<EventParticipantModel>> getParticipants(String eventId) async => mockParticipants;

  @override
  Future<List<EventCommentModel>> getComments(String eventId) async => mockComments;

  @override
  Future<EventCommentModel> addComment({
    required String eventId,
    required String content,
    String? parentId,
    required String userId,
    required String userName,
    String? userAvatarUrl,
  }) async {
    final c = EventCommentModel(
      id: 'c1',
      eventId: eventId,
      authorId: userId,
      authorName: userName,
      authorAvatarUrl: userAvatarUrl,
      content: content,
      parentId: parentId,
      createdAt: DateTime.now(),
    );
    mockComments.add(c);
    return c;
  }

  @override
  Future<void> reportEvent({required String eventId, required String userId, required String reason, String? details}) async {}
}

class MockEventLocalDataSource implements EventLocalDataSource {
  List<EventCache> mockCachedEvents = [];
  List<PendingEventAction> mockPendingActions = [];

  bool cacheEventCalled = false;
  bool queueActionCalled = false;

  @override
  Future<EventCache?> getCachedEvent(String eventId) async {
    final list = mockCachedEvents.where((e) => e.remoteId == eventId);
    return list.isNotEmpty ? list.first : null;
  }

  @override
  Future<void> cacheEvent(EventCache event) async {
    cacheEventCalled = true;
    mockCachedEvents.add(event);
  }

  @override
  Future<void> cacheEvents(List<EventCache> events) async {
    mockCachedEvents.addAll(events);
  }

  @override
  Future<List<EventCache>> getCachedEvents() async => mockCachedEvents;

  @override
  Future<void> queuePendingAction(PendingEventAction action) async {
    queueActionCalled = true;
    action.id = mockPendingActions.length + 1;
    mockPendingActions.add(action);
  }

  @override
  Future<List<PendingEventAction>> getPendingActions() async => mockPendingActions;

  @override
  Future<void> updatePendingActionStatus(int id, String status) async {
    final index = mockPendingActions.indexWhere((a) => a.id == id);
    if (index != -1) {
      final old = mockPendingActions[index];
      old.status = status;
    }
  }

  @override
  Future<void> removePendingAction(int id) async {
    mockPendingActions.removeWhere((a) => a.id == id);
  }
}

void main() {
  group('EventRepository unit tests', () {
    late MockEventRemoteDataSource remote;
    late MockEventLocalDataSource local;
    late EventRepositoryImpl repository;

    setUp(() {
      remote = MockEventRemoteDataSource();
      local = MockEventLocalDataSource();
      repository = EventRepositoryImpl(
        remoteDataSource: remote,
        localDataSource: local,
        isOnlineOverride: () async => true,
        currentUserIdOverride: () => 'test_user',
        currentUserNameOverride: () => 'Test User',
      );
    });

    test('should prevent creating events with start date in past', () async {
      final result = await repository.createEvent(
        title: 'Past Event',
        description: 'Should fail',
        latitude: 41.0,
        longitude: 29.0,
        startAt: DateTime.now().subtract(const Duration(hours: 1)),
        endAt: DateTime.now().add(const Duration(hours: 2)),
        visibility: 'public',
        capacity: 10,
        city: 'Istanbul',
        country: 'Turkey',
      );

      expect(result.isFailure, true);
      expect(result.failure!.message, contains('Başlangıç zamanı geçmişte olamaz'));
    });

    test('should prevent creating events with end date before start date', () async {
      final result = await repository.createEvent(
        title: 'Invalid Dates',
        description: 'Should fail',
        latitude: 41.0,
        longitude: 29.0,
        startAt: DateTime.now().add(const Duration(hours: 2)),
        endAt: DateTime.now().add(const Duration(hours: 1)),
        visibility: 'public',
        capacity: 10,
        city: 'Istanbul',
        country: 'Turkey',
      );

      expect(result.isFailure, true);
      expect(result.failure!.message, contains('Bitiş zamanı başlangıç zamanından önce olamaz'));
    });

    test('should queue creation offline with Pending status', () async {
      repository.isOnlineOverride = () async => false; // offline

      final start = DateTime.now().add(const Duration(hours: 1));
      final end = DateTime.now().add(const Duration(hours: 2));

      final result = await repository.createEvent(
        title: 'Offline Event',
        description: 'Queued',
        latitude: 41.0,
        longitude: 29.0,
        startAt: start,
        endAt: end,
        visibility: 'public',
        capacity: 10,
        city: 'Istanbul',
        country: 'Turkey',
      );

      expect(result.isSuccess, true);
      expect(local.queueActionCalled, true);
      expect(local.mockPendingActions.length, 1);
      expect(local.mockPendingActions.first.actionType, 'create');
      expect(local.mockPendingActions.first.status, 'Pending');
      expect(remote.createCalled, false);
    });

    test('should join event and increment participantCount when online', () async {
      repository.isOnlineOverride = () async => true;

      // Seed local cache event
      final cacheEvent = EventCache()
        ..remoteId = 'e1'
        ..hostId = 'host_user'
        ..hostName = 'Host'
        ..title = 'Event title'
        ..capacity = 10
        ..participantCount = 2
        ..status = 'active';
      local.mockCachedEvents.add(cacheEvent);

      final result = await repository.joinEvent('e1');

      expect(result.isSuccess, true);
      expect(remote.joinCalled, true);
      expect(local.mockCachedEvents.first.participantCount, 3);
    });

    test('should sync offline queue sequentially', () async {
      repository.isOnlineOverride = () async => true;

      final start = DateTime.now().add(const Duration(hours: 1));
      final end = DateTime.now().add(const Duration(hours: 2));

      // Seed offline actions
      local.mockPendingActions = [
        PendingEventAction()
          ..id = 1
          ..actionType = 'create'
          ..eventId = 'e_offline'
          ..title = 'Offline Event'
          ..description = 'Desc'
          ..latitude = 41.0
          ..longitude = 29.0
          ..startAt = start
          ..endAt = end
          ..visibility = 'public'
          ..capacity = 15
          ..city = 'Istanbul'
          ..country = 'Turkey'
          ..status = 'Pending'
          ..createdAt = DateTime.now(),
        PendingEventAction()
          ..id = 2
          ..actionType = 'join'
          ..eventId = 'e_offline'
          ..status = 'Pending'
          ..createdAt = DateTime.now().add(const Duration(seconds: 1)),
      ];

      final syncResult = await repository.syncOfflineQueue();

      expect(syncResult.isSuccess, true);
      expect(remote.createCalled, true);
      expect(remote.joinCalled, true);
      expect(local.mockPendingActions.isEmpty, true); // all synced and removed
    });
  });
}
