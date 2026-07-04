// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$profileLocalDataSourceHash() =>
    r'cf8b0454ce74b0c966cb521b2709f5e1a1d54502';

/// See also [profileLocalDataSource].
@ProviderFor(profileLocalDataSource)
final profileLocalDataSourceProvider =
    AutoDisposeProvider<ProfileLocalDataSource>.internal(
  profileLocalDataSource,
  name: r'profileLocalDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$profileLocalDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ProfileLocalDataSourceRef
    = AutoDisposeProviderRef<ProfileLocalDataSource>;
String _$profileRemoteDataSourceHash() =>
    r'e4c1c1887a1b6a88fcdd478fced427961e477780';

/// See also [profileRemoteDataSource].
@ProviderFor(profileRemoteDataSource)
final profileRemoteDataSourceProvider =
    AutoDisposeProvider<ProfileRemoteDataSource>.internal(
  profileRemoteDataSource,
  name: r'profileRemoteDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$profileRemoteDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ProfileRemoteDataSourceRef
    = AutoDisposeProviderRef<ProfileRemoteDataSource>;
String _$profileRepositoryHash() => r'388356eb917db4ef917844c3102d1f2a77547913';

/// See also [profileRepository].
@ProviderFor(profileRepository)
final profileRepositoryProvider =
    AutoDisposeProvider<ProfileRepository>.internal(
  profileRepository,
  name: r'profileRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$profileRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ProfileRepositoryRef = AutoDisposeProviderRef<ProfileRepository>;
String _$profilePostsHash() => r'3b52c46690eccb45e2ba60d8a9903c6a810cc742';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [profilePosts].
@ProviderFor(profilePosts)
const profilePostsProvider = ProfilePostsFamily();

/// See also [profilePosts].
class ProfilePostsFamily extends Family<AsyncValue<List<SocialPost>>> {
  /// See also [profilePosts].
  const ProfilePostsFamily();

  /// See also [profilePosts].
  ProfilePostsProvider call(
    String uid,
  ) {
    return ProfilePostsProvider(
      uid,
    );
  }

  @override
  ProfilePostsProvider getProviderOverride(
    covariant ProfilePostsProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'profilePostsProvider';
}

/// See also [profilePosts].
class ProfilePostsProvider extends AutoDisposeFutureProvider<List<SocialPost>> {
  /// See also [profilePosts].
  ProfilePostsProvider(
    String uid,
  ) : this._internal(
          (ref) => profilePosts(
            ref as ProfilePostsRef,
            uid,
          ),
          from: profilePostsProvider,
          name: r'profilePostsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$profilePostsHash,
          dependencies: ProfilePostsFamily._dependencies,
          allTransitiveDependencies:
              ProfilePostsFamily._allTransitiveDependencies,
          uid: uid,
        );

  ProfilePostsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  Override overrideWith(
    FutureOr<List<SocialPost>> Function(ProfilePostsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ProfilePostsProvider._internal(
        (ref) => create(ref as ProfilePostsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<SocialPost>> createElement() {
    return _ProfilePostsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfilePostsProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProfilePostsRef on AutoDisposeFutureProviderRef<List<SocialPost>> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _ProfilePostsProviderElement
    extends AutoDisposeFutureProviderElement<List<SocialPost>>
    with ProfilePostsRef {
  _ProfilePostsProviderElement(super.provider);

  @override
  String get uid => (origin as ProfilePostsProvider).uid;
}

String _$profileMemoriesHash() => r'556f872e2c8d1e4e22ee1ce05dd1168e2b412b10';

/// See also [profileMemories].
@ProviderFor(profileMemories)
const profileMemoriesProvider = ProfileMemoriesFamily();

/// See also [profileMemories].
class ProfileMemoriesFamily extends Family<AsyncValue<List<DiscoverMarker>>> {
  /// See also [profileMemories].
  const ProfileMemoriesFamily();

  /// See also [profileMemories].
  ProfileMemoriesProvider call(
    String uid,
  ) {
    return ProfileMemoriesProvider(
      uid,
    );
  }

  @override
  ProfileMemoriesProvider getProviderOverride(
    covariant ProfileMemoriesProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'profileMemoriesProvider';
}

/// See also [profileMemories].
class ProfileMemoriesProvider
    extends AutoDisposeFutureProvider<List<DiscoverMarker>> {
  /// See also [profileMemories].
  ProfileMemoriesProvider(
    String uid,
  ) : this._internal(
          (ref) => profileMemories(
            ref as ProfileMemoriesRef,
            uid,
          ),
          from: profileMemoriesProvider,
          name: r'profileMemoriesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$profileMemoriesHash,
          dependencies: ProfileMemoriesFamily._dependencies,
          allTransitiveDependencies:
              ProfileMemoriesFamily._allTransitiveDependencies,
          uid: uid,
        );

  ProfileMemoriesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  Override overrideWith(
    FutureOr<List<DiscoverMarker>> Function(ProfileMemoriesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ProfileMemoriesProvider._internal(
        (ref) => create(ref as ProfileMemoriesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<DiscoverMarker>> createElement() {
    return _ProfileMemoriesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileMemoriesProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProfileMemoriesRef on AutoDisposeFutureProviderRef<List<DiscoverMarker>> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _ProfileMemoriesProviderElement
    extends AutoDisposeFutureProviderElement<List<DiscoverMarker>>
    with ProfileMemoriesRef {
  _ProfileMemoriesProviderElement(super.provider);

  @override
  String get uid => (origin as ProfileMemoriesProvider).uid;
}

String _$profileEventsHash() => r'd573c3add4296142cf0837b1037f1040068af227';

/// See also [profileEvents].
@ProviderFor(profileEvents)
const profileEventsProvider = ProfileEventsFamily();

/// See also [profileEvents].
class ProfileEventsFamily extends Family<AsyncValue<List<DiscoverMarker>>> {
  /// See also [profileEvents].
  const ProfileEventsFamily();

  /// See also [profileEvents].
  ProfileEventsProvider call(
    String uid,
  ) {
    return ProfileEventsProvider(
      uid,
    );
  }

  @override
  ProfileEventsProvider getProviderOverride(
    covariant ProfileEventsProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'profileEventsProvider';
}

/// See also [profileEvents].
class ProfileEventsProvider
    extends AutoDisposeFutureProvider<List<DiscoverMarker>> {
  /// See also [profileEvents].
  ProfileEventsProvider(
    String uid,
  ) : this._internal(
          (ref) => profileEvents(
            ref as ProfileEventsRef,
            uid,
          ),
          from: profileEventsProvider,
          name: r'profileEventsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$profileEventsHash,
          dependencies: ProfileEventsFamily._dependencies,
          allTransitiveDependencies:
              ProfileEventsFamily._allTransitiveDependencies,
          uid: uid,
        );

  ProfileEventsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  Override overrideWith(
    FutureOr<List<DiscoverMarker>> Function(ProfileEventsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ProfileEventsProvider._internal(
        (ref) => create(ref as ProfileEventsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<DiscoverMarker>> createElement() {
    return _ProfileEventsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileEventsProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProfileEventsRef on AutoDisposeFutureProviderRef<List<DiscoverMarker>> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _ProfileEventsProviderElement
    extends AutoDisposeFutureProviderElement<List<DiscoverMarker>>
    with ProfileEventsRef {
  _ProfileEventsProviderElement(super.provider);

  @override
  String get uid => (origin as ProfileEventsProvider).uid;
}

String _$profileSavedHash() => r'471527a1a87bdd048f8a3cc1f0f3ba47725b9a2b';

/// See also [profileSaved].
@ProviderFor(profileSaved)
const profileSavedProvider = ProfileSavedFamily();

/// See also [profileSaved].
class ProfileSavedFamily extends Family<AsyncValue<List<SocialPost>>> {
  /// See also [profileSaved].
  const ProfileSavedFamily();

  /// See also [profileSaved].
  ProfileSavedProvider call(
    String uid,
  ) {
    return ProfileSavedProvider(
      uid,
    );
  }

  @override
  ProfileSavedProvider getProviderOverride(
    covariant ProfileSavedProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'profileSavedProvider';
}

/// See also [profileSaved].
class ProfileSavedProvider extends AutoDisposeFutureProvider<List<SocialPost>> {
  /// See also [profileSaved].
  ProfileSavedProvider(
    String uid,
  ) : this._internal(
          (ref) => profileSaved(
            ref as ProfileSavedRef,
            uid,
          ),
          from: profileSavedProvider,
          name: r'profileSavedProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$profileSavedHash,
          dependencies: ProfileSavedFamily._dependencies,
          allTransitiveDependencies:
              ProfileSavedFamily._allTransitiveDependencies,
          uid: uid,
        );

  ProfileSavedProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  Override overrideWith(
    FutureOr<List<SocialPost>> Function(ProfileSavedRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ProfileSavedProvider._internal(
        (ref) => create(ref as ProfileSavedRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<SocialPost>> createElement() {
    return _ProfileSavedProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileSavedProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProfileSavedRef on AutoDisposeFutureProviderRef<List<SocialPost>> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _ProfileSavedProviderElement
    extends AutoDisposeFutureProviderElement<List<SocialPost>>
    with ProfileSavedRef {
  _ProfileSavedProviderElement(super.provider);

  @override
  String get uid => (origin as ProfileSavedProvider).uid;
}

String _$profileStateHash() => r'2408b3da2b943a452a5c12d77322f312daae8625';

abstract class _$ProfileState
    extends BuildlessAutoDisposeAsyncNotifier<UserProfile> {
  late final String uid;

  FutureOr<UserProfile> build(
    String uid,
  );
}

/// See also [ProfileState].
@ProviderFor(ProfileState)
const profileStateProvider = ProfileStateFamily();

/// See also [ProfileState].
class ProfileStateFamily extends Family<AsyncValue<UserProfile>> {
  /// See also [ProfileState].
  const ProfileStateFamily();

  /// See also [ProfileState].
  ProfileStateProvider call(
    String uid,
  ) {
    return ProfileStateProvider(
      uid,
    );
  }

  @override
  ProfileStateProvider getProviderOverride(
    covariant ProfileStateProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'profileStateProvider';
}

/// See also [ProfileState].
class ProfileStateProvider
    extends AutoDisposeAsyncNotifierProviderImpl<ProfileState, UserProfile> {
  /// See also [ProfileState].
  ProfileStateProvider(
    String uid,
  ) : this._internal(
          () => ProfileState()..uid = uid,
          from: profileStateProvider,
          name: r'profileStateProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$profileStateHash,
          dependencies: ProfileStateFamily._dependencies,
          allTransitiveDependencies:
              ProfileStateFamily._allTransitiveDependencies,
          uid: uid,
        );

  ProfileStateProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  FutureOr<UserProfile> runNotifierBuild(
    covariant ProfileState notifier,
  ) {
    return notifier.build(
      uid,
    );
  }

  @override
  Override overrideWith(ProfileState Function() create) {
    return ProviderOverride(
      origin: this,
      override: ProfileStateProvider._internal(
        () => create()..uid = uid,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<ProfileState, UserProfile>
      createElement() {
    return _ProfileStateProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileStateProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProfileStateRef on AutoDisposeAsyncNotifierProviderRef<UserProfile> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _ProfileStateProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ProfileState, UserProfile>
    with ProfileStateRef {
  _ProfileStateProviderElement(super.provider);

  @override
  String get uid => (origin as ProfileStateProvider).uid;
}

String _$profileStatisticsStateHash() =>
    r'0b07210764a514a3ae4d539c1f17b8b0002e0932';

abstract class _$ProfileStatisticsState
    extends BuildlessAutoDisposeAsyncNotifier<UserStatistics> {
  late final String uid;

  FutureOr<UserStatistics> build(
    String uid,
  );
}

/// See also [ProfileStatisticsState].
@ProviderFor(ProfileStatisticsState)
const profileStatisticsStateProvider = ProfileStatisticsStateFamily();

/// See also [ProfileStatisticsState].
class ProfileStatisticsStateFamily extends Family<AsyncValue<UserStatistics>> {
  /// See also [ProfileStatisticsState].
  const ProfileStatisticsStateFamily();

  /// See also [ProfileStatisticsState].
  ProfileStatisticsStateProvider call(
    String uid,
  ) {
    return ProfileStatisticsStateProvider(
      uid,
    );
  }

  @override
  ProfileStatisticsStateProvider getProviderOverride(
    covariant ProfileStatisticsStateProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'profileStatisticsStateProvider';
}

/// See also [ProfileStatisticsState].
class ProfileStatisticsStateProvider
    extends AutoDisposeAsyncNotifierProviderImpl<ProfileStatisticsState,
        UserStatistics> {
  /// See also [ProfileStatisticsState].
  ProfileStatisticsStateProvider(
    String uid,
  ) : this._internal(
          () => ProfileStatisticsState()..uid = uid,
          from: profileStatisticsStateProvider,
          name: r'profileStatisticsStateProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$profileStatisticsStateHash,
          dependencies: ProfileStatisticsStateFamily._dependencies,
          allTransitiveDependencies:
              ProfileStatisticsStateFamily._allTransitiveDependencies,
          uid: uid,
        );

  ProfileStatisticsStateProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  FutureOr<UserStatistics> runNotifierBuild(
    covariant ProfileStatisticsState notifier,
  ) {
    return notifier.build(
      uid,
    );
  }

  @override
  Override overrideWith(ProfileStatisticsState Function() create) {
    return ProviderOverride(
      origin: this,
      override: ProfileStatisticsStateProvider._internal(
        () => create()..uid = uid,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<ProfileStatisticsState,
      UserStatistics> createElement() {
    return _ProfileStatisticsStateProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileStatisticsStateProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProfileStatisticsStateRef
    on AutoDisposeAsyncNotifierProviderRef<UserStatistics> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _ProfileStatisticsStateProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ProfileStatisticsState,
        UserStatistics> with ProfileStatisticsStateRef {
  _ProfileStatisticsStateProviderElement(super.provider);

  @override
  String get uid => (origin as ProfileStatisticsStateProvider).uid;
}

String _$profileFollowActionHash() =>
    r'5761e2146a9d191cb73cde66e20b0d3bc7e1f442';

/// See also [ProfileFollowAction].
@ProviderFor(ProfileFollowAction)
final profileFollowActionProvider =
    AutoDisposeAsyncNotifierProvider<ProfileFollowAction, void>.internal(
  ProfileFollowAction.new,
  name: r'profileFollowActionProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$profileFollowActionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ProfileFollowAction = AutoDisposeAsyncNotifier<void>;
String _$profileFollowersHash() => r'2186189b4627398896c4679418dc7d587a9d6be7';

abstract class _$ProfileFollowers
    extends BuildlessAutoDisposeAsyncNotifier<List<UserProfile>> {
  late final String uid;

  FutureOr<List<UserProfile>> build(
    String uid,
  );
}

/// See also [ProfileFollowers].
@ProviderFor(ProfileFollowers)
const profileFollowersProvider = ProfileFollowersFamily();

/// See also [ProfileFollowers].
class ProfileFollowersFamily extends Family<AsyncValue<List<UserProfile>>> {
  /// See also [ProfileFollowers].
  const ProfileFollowersFamily();

  /// See also [ProfileFollowers].
  ProfileFollowersProvider call(
    String uid,
  ) {
    return ProfileFollowersProvider(
      uid,
    );
  }

  @override
  ProfileFollowersProvider getProviderOverride(
    covariant ProfileFollowersProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'profileFollowersProvider';
}

/// See also [ProfileFollowers].
class ProfileFollowersProvider extends AutoDisposeAsyncNotifierProviderImpl<
    ProfileFollowers, List<UserProfile>> {
  /// See also [ProfileFollowers].
  ProfileFollowersProvider(
    String uid,
  ) : this._internal(
          () => ProfileFollowers()..uid = uid,
          from: profileFollowersProvider,
          name: r'profileFollowersProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$profileFollowersHash,
          dependencies: ProfileFollowersFamily._dependencies,
          allTransitiveDependencies:
              ProfileFollowersFamily._allTransitiveDependencies,
          uid: uid,
        );

  ProfileFollowersProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  FutureOr<List<UserProfile>> runNotifierBuild(
    covariant ProfileFollowers notifier,
  ) {
    return notifier.build(
      uid,
    );
  }

  @override
  Override overrideWith(ProfileFollowers Function() create) {
    return ProviderOverride(
      origin: this,
      override: ProfileFollowersProvider._internal(
        () => create()..uid = uid,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<ProfileFollowers, List<UserProfile>>
      createElement() {
    return _ProfileFollowersProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileFollowersProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProfileFollowersRef
    on AutoDisposeAsyncNotifierProviderRef<List<UserProfile>> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _ProfileFollowersProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ProfileFollowers,
        List<UserProfile>> with ProfileFollowersRef {
  _ProfileFollowersProviderElement(super.provider);

  @override
  String get uid => (origin as ProfileFollowersProvider).uid;
}

String _$profileFollowingHash() => r'6e8b673db5741210ecdc242e7637c3655de60fea';

abstract class _$ProfileFollowing
    extends BuildlessAutoDisposeAsyncNotifier<List<UserProfile>> {
  late final String uid;

  FutureOr<List<UserProfile>> build(
    String uid,
  );
}

/// See also [ProfileFollowing].
@ProviderFor(ProfileFollowing)
const profileFollowingProvider = ProfileFollowingFamily();

/// See also [ProfileFollowing].
class ProfileFollowingFamily extends Family<AsyncValue<List<UserProfile>>> {
  /// See also [ProfileFollowing].
  const ProfileFollowingFamily();

  /// See also [ProfileFollowing].
  ProfileFollowingProvider call(
    String uid,
  ) {
    return ProfileFollowingProvider(
      uid,
    );
  }

  @override
  ProfileFollowingProvider getProviderOverride(
    covariant ProfileFollowingProvider provider,
  ) {
    return call(
      provider.uid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'profileFollowingProvider';
}

/// See also [ProfileFollowing].
class ProfileFollowingProvider extends AutoDisposeAsyncNotifierProviderImpl<
    ProfileFollowing, List<UserProfile>> {
  /// See also [ProfileFollowing].
  ProfileFollowingProvider(
    String uid,
  ) : this._internal(
          () => ProfileFollowing()..uid = uid,
          from: profileFollowingProvider,
          name: r'profileFollowingProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$profileFollowingHash,
          dependencies: ProfileFollowingFamily._dependencies,
          allTransitiveDependencies:
              ProfileFollowingFamily._allTransitiveDependencies,
          uid: uid,
        );

  ProfileFollowingProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uid,
  }) : super.internal();

  final String uid;

  @override
  FutureOr<List<UserProfile>> runNotifierBuild(
    covariant ProfileFollowing notifier,
  ) {
    return notifier.build(
      uid,
    );
  }

  @override
  Override overrideWith(ProfileFollowing Function() create) {
    return ProviderOverride(
      origin: this,
      override: ProfileFollowingProvider._internal(
        () => create()..uid = uid,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uid: uid,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<ProfileFollowing, List<UserProfile>>
      createElement() {
    return _ProfileFollowingProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileFollowingProvider && other.uid == uid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ProfileFollowingRef
    on AutoDisposeAsyncNotifierProviderRef<List<UserProfile>> {
  /// The parameter `uid` of this provider.
  String get uid;
}

class _ProfileFollowingProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ProfileFollowing,
        List<UserProfile>> with ProfileFollowingRef {
  _ProfileFollowingProviderElement(super.provider);

  @override
  String get uid => (origin as ProfileFollowingProvider).uid;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
