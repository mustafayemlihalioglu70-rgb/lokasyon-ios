import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/discover/data/models/discover_marker_cache.dart';
import '../../features/living_city/data/models/weather_cache.dart';
import '../../features/social_feed/data/models/feed_cache.dart';
import '../../features/social_feed/data/models/story_cache.dart';
import '../../features/social_feed/data/models/pending_sync_action.dart';
import '../../features/profile/data/models/profile_cache.dart';
import '../../features/memories/data/models/memory_cache.dart';
import '../../features/memories/data/models/pending_memory_upload.dart';
import '../../features/events/data/models/event_cache.dart';
import '../../features/events/data/models/pending_event_action.dart';
import 'logger_service.dart';

class IsarService {
  IsarService._();

  static Isar? _isar;

  static Isar get instance {
    if (_isar == null) {
      throw StateError('Isar is not initialized. Call IsarService.init() first.');
    }
    return _isar!;
  }

  static Future<void> init() async {
    if (_isar != null) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      _isar = await Isar.open(
        [
          DiscoverMarkerCacheSchema,
          WeatherCacheSchema,
          FeedCacheSchema,
          StoryCacheSchema,
          PendingSyncActionSchema,
          ProfileCacheSchema,
          MemoryCacheSchema,
          PendingMemoryUploadSchema,
          EventCacheSchema,
          PendingEventActionSchema,
        ],
        directory: dir.path,
      );
      LoggerService.i('Isar local database initialized successfully at: ${dir.path}');
    } catch (e, stack) {
      LoggerService.e('Failed to initialize Isar database', e, stack);
      rethrow;
    }
  }

  static Future<void> clearCache() async {
    try {
      final isarInstance = instance;
      await isarInstance.writeTxn(() async {
        await isarInstance.clear();
      });
      LoggerService.i('Isar database cache cleared successfully.');
    } catch (e, stack) {
      LoggerService.e('Failed to clear Isar cache', e, stack);
    }
  }
}
