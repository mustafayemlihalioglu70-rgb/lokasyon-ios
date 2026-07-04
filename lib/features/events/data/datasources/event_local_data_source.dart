import 'package:isar/isar.dart';
import '../../../../core/services/isar_service.dart';
import '../models/event_cache.dart';
import '../models/pending_event_action.dart';

abstract class EventLocalDataSource {
  Future<EventCache?> getCachedEvent(String eventId);
  Future<void> cacheEvent(EventCache event);
  Future<void> cacheEvents(List<EventCache> events);
  Future<List<EventCache>> getCachedEvents();
  Future<void> queuePendingAction(PendingEventAction action);
  Future<List<PendingEventAction>> getPendingActions();
  Future<void> updatePendingActionStatus(int id, String status);
  Future<void> removePendingAction(int id);
}

class EventLocalDataSourceImpl implements EventLocalDataSource {
  Isar get _isar => IsarService.instance;

  @override
  Future<EventCache?> getCachedEvent(String eventId) async {
    return _isar.eventCaches.filter().remoteIdEqualTo(eventId).findFirst();
  }

  @override
  Future<void> cacheEvent(EventCache event) async {
    await _isar.writeTxn(() async {
      await _isar.eventCaches.put(event);
    });
  }

  @override
  Future<void> cacheEvents(List<EventCache> events) async {
    await _isar.writeTxn(() async {
      await _isar.eventCaches.putAll(events);
    });
  }

  @override
  Future<List<EventCache>> getCachedEvents() async {
    return _isar.eventCaches.where().findAll();
  }

  @override
  Future<void> queuePendingAction(PendingEventAction action) async {
    await _isar.writeTxn(() async {
      await _isar.pendingEventActions.put(action);
    });
  }

  @override
  Future<List<PendingEventAction>> getPendingActions() async {
    return _isar.pendingEventActions.where().sortByCreatedAt().findAll();
  }

  @override
  Future<void> updatePendingActionStatus(int id, String status) async {
    await _isar.writeTxn(() async {
      final action = await _isar.pendingEventActions.get(id);
      if (action != null) {
        action.status = status;
        await _isar.pendingEventActions.put(action);
      }
    });
  }

  @override
  Future<void> removePendingAction(int id) async {
    await _isar.writeTxn(() async {
      await _isar.pendingEventActions.delete(id);
    });
  }
}
