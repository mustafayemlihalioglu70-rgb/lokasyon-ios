import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokasyon/features/events/presentation/screens/create_event_screen.dart';
import 'package:lokasyon/features/events/presentation/screens/event_detail_screen.dart';
import 'package:lokasyon/features/events/presentation/providers/event_providers.dart';
import 'package:lokasyon/features/events/domain/repositories/event_repository.dart';
import 'package:lokasyon/features/events/domain/entities/event.dart';
import 'package:lokasyon/features/events/domain/entities/event_participant.dart';
import 'package:lokasyon/features/events/domain/entities/event_comment.dart';
import 'package:lokasyon/core/utils/result.dart';
import 'package:lokasyon/core/errors/failures.dart';
import 'package:visibility_detector/visibility_detector.dart';

class MockEventRepository implements EventRepository {
  final Event mockEvent;
  final List<EventParticipant> mockParticipants;
  final List<EventComment> mockComments;

  MockEventRepository({required this.mockEvent, required this.mockParticipants, required this.mockComments});

  @override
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
  }) async {
    return Success(mockEvent);
  }

  @override
  Future<Result<Event, Failure>> updateEvent({
    required String eventId,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    int? capacity,
  }) async {
    return Success(mockEvent);
  }

  @override
  Future<Result<Event, Failure>> getEvent(String eventId) async {
    return Success(mockEvent);
  }

  @override
  Future<Result<void, Failure>> cancelEvent(String eventId) async => const Success(null);

  @override
  Future<Result<void, Failure>> joinEvent(String eventId) async => const Success(null);

  @override
  Future<Result<void, Failure>> leaveEvent(String eventId) async => const Success(null);

  @override
  Future<Result<List<EventParticipant>, Failure>> getParticipants(String eventId) async {
    return Success(mockParticipants);
  }

  @override
  Future<Result<List<EventComment>, Failure>> getComments(String eventId) async {
    return Success(mockComments);
  }

  @override
  Future<Result<EventComment, Failure>> addComment({
    required String eventId,
    required String content,
    String? parentId,
  }) async {
    return Success(EventComment(
      id: 'c2',
      eventId: eventId,
      authorId: 'u2',
      authorName: 'Commenter',
      content: content,
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<Result<void, Failure>> syncOfflineQueue() async => const Success(null);
}

void main() {
  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  testWidgets('CreateEventScreen renders all form fields', (WidgetTester tester) async {
    final mockRepo = MockEventRepository(
      mockEvent: Event(
        id: 'e1',
        hostId: 'h1',
        hostName: 'Host User',
        title: 'Title',
        description: 'Desc',
        latitude: 41.0,
        longitude: 29.0,
        city: 'Istanbul',
        country: 'Turkey',
        startAt: DateTime.now(),
        endAt: DateTime.now(),
        visibility: 'public',
        capacity: 10,
        participantCount: 0,
        status: 'active',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      mockParticipants: [],
      mockComments: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(
          home: CreateEventScreen(),
        ),
      ),
    );

    expect(find.byType(TextFormField), findsNWidgets(3)); // Title, Description, Capacity
    expect(find.text('Etkinlik Başlığı'), findsOneWidget);
    expect(find.text('Açıklama'), findsOneWidget);
    expect(find.text('Kapasite'), findsOneWidget);
    expect(find.text('Görünürlük'), findsOneWidget);

    expect(find.text('GPS Doğrulaması Gerekli'), findsOneWidget);
  });

  testWidgets('EventDetailScreen renders details, participants, and comments', (WidgetTester tester) async {
    final mockEvent = Event(
      id: 'e1',
      hostId: 'h1',
      hostName: 'Host User',
      title: 'Amazing Running Event',
      description: 'Run through beautiful sights of Istanbul.',
      latitude: 41.0,
      longitude: 29.0,
      city: 'Istanbul',
      country: 'Turkey',
      startAt: DateTime.now().add(const Duration(hours: 1)),
      endAt: DateTime.now().add(const Duration(hours: 3)),
      visibility: 'public',
      capacity: 20,
      participantCount: 1,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final mockParticipants = [
      EventParticipant(
        userId: 'u2',
        userName: 'Runner Boy',
        joinedAt: DateTime.now(),
      ),
    ];

    final mockComments = [
      EventComment(
        id: 'c1',
        eventId: 'e1',
        authorId: 'u2',
        authorName: 'Runner Boy',
        content: 'I am so excited for this!',
        createdAt: DateTime.now(),
      ),
    ];

    final mockRepo = MockEventRepository(
      mockEvent: mockEvent,
      mockParticipants: mockParticipants,
      mockComments: mockComments,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(
          home: EventDetailScreen(eventId: 'e1'),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Amazing Running Event'), findsOneWidget);
    expect(find.text('Run through beautiful sights of Istanbul.'), findsOneWidget);
    expect(find.text('Katılımcılar'), findsOneWidget);
    expect(find.text('Yorumlar'), findsOneWidget);

    expect(find.text('I am so excited for this!'), findsOneWidget);
  });
}
