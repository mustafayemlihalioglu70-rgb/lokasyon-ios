import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'profile_providers.dart';

part 'profile_prefetch_provider.g.dart';

@riverpod
class ProfilePrefetch extends _$ProfilePrefetch {
  final Set<String> _prefetchedUids = {};

  @override
  void build() {}

  Future<void> prefetch(String uid) async {
    if (uid.isEmpty) return;
    if (_prefetchedUids.contains(uid)) return;
    _prefetchedUids.add(uid);

    final repo = ref.read(profileRepositoryProvider);
    // Prefetch into local Isar cache in background
    unawaited(repo.getProfile(uid));
    unawaited(repo.getStatistics(uid));
  }
}
