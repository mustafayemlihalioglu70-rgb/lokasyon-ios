import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_comment.dart';
import '../../domain/entities/event_participant.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/event_remote_data_source.dart';
import '../datasources/event_local_data_source.dart';
import '../models/event_model.dart';
import '../models/event_cache.dart';
import '../models/pending_event_action.dart';
import '../../../../core/utils/geohash_helper.dart';
import '../../../discover/domain/entities/discover_marker.dart';
import '../../../discover/data/datasources/discover_local_data_source.dart';
import '../../../discover/data/models/discover_marker_mapper.dart';

class EventRepositoryImpl implements EventRepository {
  final EventRemoteDataSource remoteDataSource;
  final EventLocalDataSource localDataSource;
  
  Future<bool> Function()? isOnlineOverride;
  String Function()? currentUserIdOverride;
  String Function()? currentUserNameOverride;
  String Function()? currentUserAvatarOverride;

  EventRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    this.isOnlineOverride,
    this.currentUserIdOverride,
    this.currentUserNameOverride,
    this.currentUserAvatarOverride,
  });

  Future<bool> _isOnline() async {
    if (isOnlineOverride != null) return isOnlineOverride!();
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult.isNotEmpty && !connectivityResult.contains(ConnectivityResult.none);
  }

  String _currentUserId() {
    if (currentUserIdOverride != null) return currentUserIdOverride!();
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? 'anon';
    } catch (_) {
      return 'anon';
    }
  }

  Future<String> _currentUserName() async {
    if (currentUserNameOverride != null) return currentUserNameOverride!();
    try {
      final uid = _currentUserId();
      if (uid != 'anon') {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          final displayName = data['displayName'] as String?;
          if (displayName != null && displayName.trim().isNotEmpty) {
            return displayName;
          }
          final username = data['username'] as String?;
          if (username != null && username.trim().isNotEmpty) {
            return username;
          }
        }
      }
    } catch (_) {}
    
    try {
      return FirebaseAuth.instance.currentUser?.displayName ?? 'Anonim';
    } catch (_) {
      return 'Anonim';
    }
  }

  Future<String?> _currentUserAvatar() async {
    if (currentUserAvatarOverride != null) return currentUserAvatarOverride!();
    try {
      final uid = _currentUserId();
      if (uid != 'anon') {
        final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final avatar = doc.data()!['avatarUrl'] as String?;
          if (avatar != null && avatar.isNotEmpty) {
            return avatar;
          }
        }
      }
    } catch (_) {}

    try {
      return FirebaseAuth.instance.currentUser?.photoURL;
    } catch (_) {
      return null;
    }
  }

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
    try {
      final now = DateTime.now();
      if (startAt.isBefore(now)) {
        return const FailureResult(ValidationFailure('Başlangıç zamanı geçmişte olamaz.'));
      }
      if (endAt.isBefore(startAt)) {
        return const FailureResult(ValidationFailure('Bitiş zamanı başlangıç zamanından önce olamaz.'));
      }

      final eventId = const Uuid().v4();
      final hostId = _currentUserId();
      final hostName = await _currentUserName();
      final hostAvatar = await _currentUserAvatar();

      final model = EventModel(
        id: eventId,
        hostId: hostId,
        hostName: hostName,
        hostAvatarUrl: hostAvatar,
        title: title,
        description: description,
        latitude: latitude,
        longitude: longitude,
        city: city,
        country: country,
        startAt: startAt,
        endAt: endAt,
        visibility: visibility,
        capacity: capacity,
        participantCount: 0,
        status: 'active',
        createdAt: now,
        updatedAt: now,
        isMockLocation: false,
      );

      final online = await _isOnline();
      if (online) {
        await remoteDataSource.createEvent(model);
        
        // Cache locally
        await localDataSource.cacheEvent(
          EventCache()
            ..remoteId = eventId
            ..hostId = hostId
            ..hostName = hostName
            ..hostAvatarUrl = hostAvatar
            ..title = title
            ..description = description
            ..latitude = latitude
            ..longitude = longitude
            ..city = city
            ..country = country
            ..startAt = startAt
            ..endAt = endAt
            ..visibility = visibility
            ..capacity = capacity
            ..participantCount = 0
            ..status = 'active'
            ..createdAt = now
            ..updatedAt = now
            ..isMockLocation = false
            ..cachedAt = DateTime.now(),
        );

        // Also save to Discover local marker cache so event instantly appears on map
        final discoverMarker = DiscoverMarker(
          id: eventId,
          title: title,
          description: description,
          latitude: latitude,
          longitude: longitude,
          type: DiscoverMarkerType.event,
          geohash: GeohashHelper.encode(latitude, longitude, precision: 9),
          createdAt: now,
          startAt: startAt,
          endAt: endAt,
          isSponsored: false,
        );
        await DiscoverLocalDataSourceImpl().saveMarkers([
          DiscoverMarkerMapper.toCache(discoverMarker),
        ]);

        return Success(model.toEntity());
      } else {
        // Queue offline action
        final pendingAction = PendingEventAction()
          ..actionType = 'create'
          ..eventId = eventId
          ..title = title
          ..description = description
          ..latitude = latitude
          ..longitude = longitude
          ..startAt = startAt
          ..endAt = endAt
          ..visibility = visibility
          ..capacity = capacity
          ..city = city
          ..country = country
          ..status = 'Pending'
          ..createdAt = now
          ..isMockLocation = false;

        await localDataSource.queuePendingAction(pendingAction);
        LoggerService.i('Event creation queued locally due to offline state.');
        return Success(model.toEntity());
      }
    } catch (e, stack) {
      LoggerService.e('Failed to create event', e, stack);
      return const FailureResult(ServerFailure('Etkinlik oluşturulurken bir hata oluştu.'));
    }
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
    try {
      final cached = await localDataSource.getCachedEvent(eventId);
      if (cached == null) {
        return const FailureResult(CacheFailure('Güncellenecek etkinlik bulunamadı.'));
      }

      final updatedTitle = title ?? cached.title ?? '';
      final updatedDescription = description ?? cached.description ?? '';
      final updatedStartAt = startAt ?? cached.startAt ?? DateTime.now();
      final updatedEndAt = endAt ?? cached.endAt ?? DateTime.now();
      final updatedCapacity = capacity ?? cached.capacity ?? 0;

      final updatedModel = EventModel(
        id: eventId,
        hostId: cached.hostId ?? '',
        hostName: cached.hostName ?? '',
        hostAvatarUrl: cached.hostAvatarUrl,
        title: updatedTitle,
        description: updatedDescription,
        latitude: cached.latitude ?? 0.0,
        longitude: cached.longitude ?? 0.0,
        city: cached.city ?? '',
        country: cached.country ?? '',
        startAt: updatedStartAt,
        endAt: updatedEndAt,
        visibility: cached.visibility ?? 'public',
        capacity: updatedCapacity,
        participantCount: cached.participantCount ?? 0,
        status: cached.status ?? 'active',
        createdAt: cached.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        isMockLocation: cached.isMockLocation ?? false,
      );

      final online = await _isOnline();
      if (online) {
        await remoteDataSource.updateEvent(updatedModel);
        
        await localDataSource.cacheEvent(
          EventCache()
            ..id = cached.id
            ..remoteId = eventId
            ..hostId = cached.hostId
            ..hostName = cached.hostName
            ..hostAvatarUrl = cached.hostAvatarUrl
            ..title = updatedTitle
            ..description = updatedDescription
            ..latitude = cached.latitude
            ..longitude = cached.longitude
            ..city = cached.city
            ..country = cached.country
            ..startAt = updatedStartAt
            ..endAt = updatedEndAt
            ..visibility = cached.visibility
            ..capacity = updatedCapacity
            ..participantCount = cached.participantCount
            ..status = cached.status
            ..createdAt = cached.createdAt
            ..updatedAt = updatedModel.updatedAt
            ..isMockLocation = cached.isMockLocation
            ..cachedAt = DateTime.now(),
        );
      } else {
        await localDataSource.cacheEvent(
          EventCache()
            ..id = cached.id
            ..remoteId = eventId
            ..hostId = cached.hostId
            ..hostName = cached.hostName
            ..hostAvatarUrl = cached.hostAvatarUrl
            ..title = updatedTitle
            ..description = updatedDescription
            ..latitude = cached.latitude
            ..longitude = cached.longitude
            ..city = cached.city
            ..country = cached.country
            ..startAt = updatedStartAt
            ..endAt = updatedEndAt
            ..visibility = cached.visibility
            ..capacity = updatedCapacity
            ..participantCount = cached.participantCount
            ..status = cached.status
            ..createdAt = cached.createdAt
            ..updatedAt = updatedModel.updatedAt
            ..isMockLocation = cached.isMockLocation
            ..cachedAt = DateTime.now(),
        );
      }

      return Success(updatedModel.toEntity());
    } catch (e, stack) {
      LoggerService.e('Failed to update event', e, stack);
      return const FailureResult(ServerFailure('Etkinlik güncellenirken hata oluştu.'));
    }
  }

  @override
  Future<Result<Event, Failure>> getEvent(String eventId) async {
    try {
      final online = await _isOnline();
      if (online) {
        final model = await remoteDataSource.getEvent(eventId);
        if (model != null) {
          final entity = model.toEntity();
          await localDataSource.cacheEvent(
            EventCache()
              ..remoteId = entity.id
              ..hostId = entity.hostId
              ..hostName = entity.hostName
              ..hostAvatarUrl = entity.hostAvatarUrl
              ..title = entity.title
              ..description = entity.description
              ..latitude = entity.latitude
              ..longitude = entity.longitude
              ..city = entity.city
              ..country = entity.country
              ..startAt = entity.startAt
              ..endAt = entity.endAt
              ..visibility = entity.visibility
              ..capacity = entity.capacity
              ..participantCount = entity.participantCount
              ..status = entity.status
              ..createdAt = entity.createdAt
              ..updatedAt = entity.updatedAt
              ..isMockLocation = entity.isMockLocation
              ..cachedAt = DateTime.now(),
          );
          return Success(entity);
        }
        return const FailureResult(ServerFailure('Etkinlik bulunamadı.'));
      } else {
        final cached = await localDataSource.getCachedEvent(eventId);
        if (cached != null) {
          return Success(Event(
            id: cached.remoteId ?? '',
            hostId: cached.hostId ?? '',
            hostName: cached.hostName ?? '',
            hostAvatarUrl: cached.hostAvatarUrl,
            title: cached.title ?? '',
            description: cached.description ?? '',
            latitude: cached.latitude ?? 0.0,
            longitude: cached.longitude ?? 0.0,
            city: cached.city ?? '',
            country: cached.country ?? '',
            startAt: cached.startAt ?? DateTime.now(),
            endAt: cached.endAt ?? DateTime.now(),
            visibility: cached.visibility ?? 'public',
            capacity: cached.capacity ?? 0,
            participantCount: cached.participantCount ?? 0,
            status: cached.status ?? 'active',
            createdAt: cached.createdAt ?? DateTime.now(),
            updatedAt: cached.updatedAt ?? DateTime.now(),
            isMockLocation: cached.isMockLocation ?? false,
          ));
        }
        return const FailureResult(CacheFailure('İnternet bağlantısı yok ve önbellekte veri bulunamadı.'));
      }
    } catch (e, stack) {
      LoggerService.e('Failed to get event detail', e, stack);
      return const FailureResult(ServerFailure('Etkinlik detayları alınamadı.'));
    }
  }

  @override
  Future<Result<void, Failure>> cancelEvent(String eventId) async {
    try {
      final online = await _isOnline();
      if (online) {
        await remoteDataSource.cancelEvent(eventId);
        
        final cached = await localDataSource.getCachedEvent(eventId);
        if (cached != null) {
          cached.status = 'cancelled';
          await localDataSource.cacheEvent(cached);
        }
        return const Success(null);
      } else {
        final pendingAction = PendingEventAction()
          ..actionType = 'cancel'
          ..eventId = eventId
          ..status = 'Pending'
          ..createdAt = DateTime.now();

        await localDataSource.queuePendingAction(pendingAction);
        
        final cached = await localDataSource.getCachedEvent(eventId);
        if (cached != null) {
          cached.status = 'cancelled';
          await localDataSource.cacheEvent(cached);
        }

        return const Success(null);
      }
    } catch (e, stack) {
      LoggerService.e('Failed to cancel event: $eventId', e, stack);
      return const FailureResult(ServerFailure('Etkinlik iptal edilemedi.'));
    }
  }

  @override
  Future<Result<void, Failure>> joinEvent(String eventId) async {
    try {
      final userId = _currentUserId();
      final userName = await _currentUserName();
      final userAvatar = await _currentUserAvatar();

      final online = await _isOnline();
      if (online) {
        await remoteDataSource.joinEvent(
          eventId: eventId,
          userId: userId,
          userName: userName,
          userAvatarUrl: userAvatar,
        );

        final cached = await localDataSource.getCachedEvent(eventId);
        if (cached != null) {
          cached.participantCount = (cached.participantCount ?? 0) + 1;
          await localDataSource.cacheEvent(cached);
        }
        return const Success(null);
      } else {
        final pendingAction = PendingEventAction()
          ..actionType = 'join'
          ..eventId = eventId
          ..status = 'Pending'
          ..createdAt = DateTime.now();

        await localDataSource.queuePendingAction(pendingAction);

        final cached = await localDataSource.getCachedEvent(eventId);
        if (cached != null) {
          cached.participantCount = (cached.participantCount ?? 0) + 1;
          await localDataSource.cacheEvent(cached);
        }

        return const Success(null);
      }
    } catch (e, stack) {
      LoggerService.e('Failed to join event: $eventId', e, stack);
      return FailureResult(ServerFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }

  @override
  Future<Result<void, Failure>> leaveEvent(String eventId) async {
    try {
      final userId = _currentUserId();

      final online = await _isOnline();
      if (online) {
        await remoteDataSource.leaveEvent(eventId: eventId, userId: userId);

        final cached = await localDataSource.getCachedEvent(eventId);
        if (cached != null) {
          cached.participantCount = ((cached.participantCount ?? 0) - 1).clamp(0, 999999);
          await localDataSource.cacheEvent(cached);
        }
        return const Success(null);
      } else {
        final pendingAction = PendingEventAction()
          ..actionType = 'leave'
          ..eventId = eventId
          ..status = 'Pending'
          ..createdAt = DateTime.now();

        await localDataSource.queuePendingAction(pendingAction);

        final cached = await localDataSource.getCachedEvent(eventId);
        if (cached != null) {
          cached.participantCount = ((cached.participantCount ?? 0) - 1).clamp(0, 999999);
          await localDataSource.cacheEvent(cached);
        }

        return const Success(null);
      }
    } catch (e, stack) {
      LoggerService.e('Failed to leave event: $eventId', e, stack);
      return FailureResult(ServerFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }

  @override
  Future<Result<List<EventParticipant>, Failure>> getParticipants(String eventId) async {
    try {
      final online = await _isOnline();
      if (online) {
        final models = await remoteDataSource.getParticipants(eventId);
        final list = models.map((m) => m.toEntity()).toList();
        return Success(list);
      } else {
        return const Success([]);
      }
    } catch (e, stack) {
      LoggerService.e('Failed to get participants', e, stack);
      return const FailureResult(ServerFailure('Katılımcı listesi yüklenemedi.'));
    }
  }

  @override
  Future<Result<List<EventComment>, Failure>> getComments(String eventId) async {
    try {
      final online = await _isOnline();
      if (online) {
        final models = await remoteDataSource.getComments(eventId);
        
        final List<EventComment> rootComments = [];
        final Map<String, List<EventComment>> repliesMap = {};

        for (final model in models) {
          final entity = model.toEntity();
          if (entity.parentId == null) {
            rootComments.add(entity);
          } else {
            repliesMap.putIfAbsent(entity.parentId!, () => []).add(entity);
          }
        }

        final List<EventComment> finalComments = [];
        for (final root in rootComments) {
          final replies = repliesMap[root.id] ?? [];
          finalComments.add(root.copyWith(replies: replies));
        }

        return Success(finalComments);
      } else {
        return const Success([]);
      }
    } catch (e, stack) {
      LoggerService.e('Failed to get event comments', e, stack);
      return const FailureResult(ServerFailure('Yorumlar yüklenemedi.'));
    }
  }

  @override
  Future<Result<EventComment, Failure>> addComment({
    required String eventId,
    required String content,
    String? parentId,
  }) async {
    try {
      final online = await _isOnline();
      if (!online) {
        return const FailureResult(NetworkFailure('Yorum yapabilmek için internet bağlantısı gerekmektedir.'));
      }

      final userId = _currentUserId();
      final userName = await _currentUserName();
      final userAvatar = await _currentUserAvatar();

      final model = await remoteDataSource.addComment(
        eventId: eventId,
        content: content,
        parentId: parentId,
        userId: userId,
        userName: userName,
        userAvatarUrl: userAvatar,
      );

      return Success(model.toEntity());
    } catch (e, stack) {
      LoggerService.e('Failed to add comment to event: $eventId', e, stack);
      return const FailureResult(ServerFailure('Yorum gönderilirken hata oluştu.'));
    }
  }

  @override
  Future<Result<void, Failure>> syncOfflineQueue() async {
    try {
      final online = await _isOnline();
      if (!online) return const Success(null);

      final pendingActions = await localDataSource.getPendingActions();
      if (pendingActions.isEmpty) return const Success(null);

      LoggerService.i('Flushing offline event actions queue (${pendingActions.length} items)...');

      for (final action in List<PendingEventAction>.from(pendingActions)) {
        if (action.status == 'Completed') continue;

        await localDataSource.updatePendingActionStatus(action.id, 'Uploading');

        try {
          if (action.actionType == 'create') {
            final hostId = _currentUserId();
            final hostName = await _currentUserName();
            final hostAvatar = await _currentUserAvatar();

            final model = EventModel(
              id: action.eventId ?? '',
              hostId: hostId,
              hostName: hostName,
              hostAvatarUrl: hostAvatar,
              title: action.title ?? '',
              description: action.description ?? '',
              latitude: action.latitude ?? 0.0,
              longitude: action.longitude ?? 0.0,
              city: action.city ?? '',
              country: action.country ?? '',
              startAt: action.startAt ?? DateTime.now(),
              endAt: action.endAt ?? DateTime.now(),
              visibility: action.visibility ?? 'public',
              capacity: action.capacity ?? 0,
              participantCount: 0,
              status: 'active',
              createdAt: action.createdAt ?? DateTime.now(),
              updatedAt: DateTime.now(),
              isMockLocation: action.isMockLocation ?? false,
            );

            await remoteDataSource.createEvent(model);
          } else if (action.actionType == 'join') {
            final userId = _currentUserId();
            final userName = await _currentUserName();
            final userAvatar = await _currentUserAvatar();

            await remoteDataSource.joinEvent(
              eventId: action.eventId ?? '',
              userId: userId,
              userName: userName,
              userAvatarUrl: userAvatar,
            );
          } else if (action.actionType == 'leave') {
            final userId = _currentUserId();
            await remoteDataSource.leaveEvent(
              eventId: action.eventId ?? '',
              userId: userId,
            );
          } else if (action.actionType == 'cancel') {
            await remoteDataSource.cancelEvent(action.eventId ?? '');
          }

          await localDataSource.removePendingAction(action.id);
          LoggerService.i('Offline event action successfully synced: ${action.actionType} on ${action.eventId}');
        } catch (e, stack) {
          LoggerService.e('Failed to sync offline event action ${action.id}', e, stack);
          await localDataSource.updatePendingActionStatus(action.id, 'Failed');
          return const FailureResult(ServerFailure('Senkronizasyon işlemi yarıda kaldı.'));
        }
      }

      return const Success(null);
    } catch (e, stack) {
      LoggerService.e('Offline actions queue sync failed', e, stack);
      return const FailureResult(ServerFailure('Senkronizasyon hatası.'));
    }
  }
}
