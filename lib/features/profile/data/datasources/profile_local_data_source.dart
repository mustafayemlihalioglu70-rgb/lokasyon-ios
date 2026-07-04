import 'package:isar/isar.dart';
import '../../../../core/services/isar_service.dart';
import '../models/profile_cache.dart';

abstract class ProfileLocalDataSource {
  Future<ProfileCache?> getProfile(String uid);
  Future<void> saveProfile(ProfileCache cache);
  Future<void> deleteProfile(String uid);
  Future<void> clearExpiredCache();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  Isar get _isar => IsarService.instance;

  @override
  Future<ProfileCache?> getProfile(String uid) async {
    return _isar.profileCaches.filter().uidEqualTo(uid).findFirst();
  }

  @override
  Future<void> saveProfile(ProfileCache cache) async {
    await _isar.writeTxn(() async {
      await _isar.profileCaches.put(cache);
    });
  }

  @override
  Future<void> deleteProfile(String uid) async {
    await _isar.writeTxn(() async {
      final existing = await getProfile(uid);
      if (existing != null) {
        await _isar.profileCaches.delete(existing.id);
      }
    });
  }

  @override
  Future<void> clearExpiredCache() async {
    final expiryTime = DateTime.now().subtract(const Duration(minutes: 15));
    await _isar.writeTxn(() async {
      final expired = await _isar.profileCaches
          .filter()
          .cachedAtLessThan(expiryTime)
          .findAll();
      for (final cache in expired) {
        await _isar.profileCaches.delete(cache.id);
      }
    });
  }
}
