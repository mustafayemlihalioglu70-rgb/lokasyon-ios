import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_comment.dart';
import '../../domain/entities/event_participant.dart';
import '../../domain/repositories/event_repository.dart';
import '../../data/datasources/event_remote_data_source.dart';
import '../../data/datasources/event_local_data_source.dart';
import '../../data/repositories_impl/event_repository_impl.dart';
import '../../../discover/presentation/providers/discover_providers.dart';

part 'event_providers.g.dart';

@riverpod
EventRepository eventRepository(EventRepositoryRef ref) {
  return EventRepositoryImpl(
    remoteDataSource: EventRemoteDataSourceImpl(),
    localDataSource: EventLocalDataSourceImpl(),
  );
}

@riverpod
class EventDetailNotifier extends _$EventDetailNotifier {
  @override
  FutureOr<Event> build(String eventId) async {
    final repository = ref.read(eventRepositoryProvider);
    final result = await repository.getEvent(eventId);
    return result.fold(
      onSuccess: (event) => event,
      onFailure: (failure) => throw failure,
    );
  }

  Future<void> join() async {
    final repository = ref.read(eventRepositoryProvider);
    final result = await repository.joinEvent(eventId);
    result.fold(
      onSuccess: (_) {
        ref.invalidateSelf();
      },
      onFailure: (failure) {
        // Log failure
      },
    );
  }

  Future<void> leave() async {
    final repository = ref.read(eventRepositoryProvider);
    final result = await repository.leaveEvent(eventId);
    result.fold(
      onSuccess: (_) {
        ref.invalidateSelf();
      },
      onFailure: (failure) {
        // Log failure
      },
    );
  }

  Future<void> cancel() async {
    final repository = ref.read(eventRepositoryProvider);
    final result = await repository.cancelEvent(eventId);
    result.fold(
      onSuccess: (_) {
        ref.invalidateSelf();
        ref.invalidate(markerNotifierProvider);
      },
      onFailure: (failure) {
        // Log failure
      },
    );
  }
}

@riverpod
class EventCommentsNotifier extends _$EventCommentsNotifier {
  @override
  FutureOr<List<EventComment>> build(String eventId) async {
    final repository = ref.read(eventRepositoryProvider);
    final result = await repository.getComments(eventId);
    return result.fold(
      onSuccess: (comments) => comments,
      onFailure: (failure) => throw failure,
    );
  }

  Future<Result<EventComment, Failure>> postComment(String content, {String? parentId}) async {
    state = const AsyncValue.loading();
    final repository = ref.read(eventRepositoryProvider);
    final result = await repository.addComment(
      eventId: eventId,
      content: content,
      parentId: parentId,
    );

    return result.fold(
      onSuccess: (comment) {
        ref.invalidateSelf();
        return Success(comment);
      },
      onFailure: (failure) {
        ref.invalidateSelf();
        return FailureResult(failure);
      },
    );
  }
}

@riverpod
class EventParticipantsNotifier extends _$EventParticipantsNotifier {
  @override
  FutureOr<List<EventParticipant>> build(String eventId) async {
    final repository = ref.read(eventRepositoryProvider);
    final result = await repository.getParticipants(eventId);
    return result.fold(
      onSuccess: (participants) => participants,
      onFailure: (failure) => throw failure,
    );
  }
}

@riverpod
class EventCreationNotifier extends _$EventCreationNotifier {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<Result<Event, Failure>> create({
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
    state = const AsyncValue.loading();
    final repository = ref.read(eventRepositoryProvider);
    
    final result = await repository.createEvent(
      title: title,
      description: description,
      latitude: latitude,
      longitude: longitude,
      startAt: startAt,
      endAt: endAt,
      visibility: visibility,
      capacity: capacity,
      city: city,
      country: country,
    );

    state = result.fold(
      onSuccess: (_) {
        ref.invalidate(markerNotifierProvider);
        return const AsyncValue.data(null);
      },
      onFailure: (fail) => AsyncValue.error(fail, StackTrace.current),
    );

    return result;
  }
}
