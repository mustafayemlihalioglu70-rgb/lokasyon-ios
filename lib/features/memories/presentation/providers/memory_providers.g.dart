// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$memoryRepositoryHash() => r'de4dc80670c04413347b9860b2a09fad110f4610';

/// See also [memoryRepository].
@ProviderFor(memoryRepository)
final memoryRepositoryProvider = AutoDisposeProvider<MemoryRepository>.internal(
  memoryRepository,
  name: r'memoryRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$memoryRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef MemoryRepositoryRef = AutoDisposeProviderRef<MemoryRepository>;
String _$memoryDetailNotifierHash() =>
    r'c9a594411e7ad6243ab660ee6448a2522b76ca1f';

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

abstract class _$MemoryDetailNotifier
    extends BuildlessAutoDisposeAsyncNotifier<Memory> {
  late final String memoryId;

  FutureOr<Memory> build(
    String memoryId,
  );
}

/// See also [MemoryDetailNotifier].
@ProviderFor(MemoryDetailNotifier)
const memoryDetailNotifierProvider = MemoryDetailNotifierFamily();

/// See also [MemoryDetailNotifier].
class MemoryDetailNotifierFamily extends Family<AsyncValue<Memory>> {
  /// See also [MemoryDetailNotifier].
  const MemoryDetailNotifierFamily();

  /// See also [MemoryDetailNotifier].
  MemoryDetailNotifierProvider call(
    String memoryId,
  ) {
    return MemoryDetailNotifierProvider(
      memoryId,
    );
  }

  @override
  MemoryDetailNotifierProvider getProviderOverride(
    covariant MemoryDetailNotifierProvider provider,
  ) {
    return call(
      provider.memoryId,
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
  String? get name => r'memoryDetailNotifierProvider';
}

/// See also [MemoryDetailNotifier].
class MemoryDetailNotifierProvider
    extends AutoDisposeAsyncNotifierProviderImpl<MemoryDetailNotifier, Memory> {
  /// See also [MemoryDetailNotifier].
  MemoryDetailNotifierProvider(
    String memoryId,
  ) : this._internal(
          () => MemoryDetailNotifier()..memoryId = memoryId,
          from: memoryDetailNotifierProvider,
          name: r'memoryDetailNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$memoryDetailNotifierHash,
          dependencies: MemoryDetailNotifierFamily._dependencies,
          allTransitiveDependencies:
              MemoryDetailNotifierFamily._allTransitiveDependencies,
          memoryId: memoryId,
        );

  MemoryDetailNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.memoryId,
  }) : super.internal();

  final String memoryId;

  @override
  FutureOr<Memory> runNotifierBuild(
    covariant MemoryDetailNotifier notifier,
  ) {
    return notifier.build(
      memoryId,
    );
  }

  @override
  Override overrideWith(MemoryDetailNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: MemoryDetailNotifierProvider._internal(
        () => create()..memoryId = memoryId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        memoryId: memoryId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<MemoryDetailNotifier, Memory>
      createElement() {
    return _MemoryDetailNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MemoryDetailNotifierProvider && other.memoryId == memoryId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, memoryId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin MemoryDetailNotifierRef on AutoDisposeAsyncNotifierProviderRef<Memory> {
  /// The parameter `memoryId` of this provider.
  String get memoryId;
}

class _MemoryDetailNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<MemoryDetailNotifier,
        Memory> with MemoryDetailNotifierRef {
  _MemoryDetailNotifierProviderElement(super.provider);

  @override
  String get memoryId => (origin as MemoryDetailNotifierProvider).memoryId;
}

String _$memoryCommentsNotifierHash() =>
    r'33b7bcd87dae57dd49aedf7360d0545de2302adc';

abstract class _$MemoryCommentsNotifier
    extends BuildlessAutoDisposeAsyncNotifier<List<MemoryComment>> {
  late final String memoryId;

  FutureOr<List<MemoryComment>> build(
    String memoryId,
  );
}

/// See also [MemoryCommentsNotifier].
@ProviderFor(MemoryCommentsNotifier)
const memoryCommentsNotifierProvider = MemoryCommentsNotifierFamily();

/// See also [MemoryCommentsNotifier].
class MemoryCommentsNotifierFamily
    extends Family<AsyncValue<List<MemoryComment>>> {
  /// See also [MemoryCommentsNotifier].
  const MemoryCommentsNotifierFamily();

  /// See also [MemoryCommentsNotifier].
  MemoryCommentsNotifierProvider call(
    String memoryId,
  ) {
    return MemoryCommentsNotifierProvider(
      memoryId,
    );
  }

  @override
  MemoryCommentsNotifierProvider getProviderOverride(
    covariant MemoryCommentsNotifierProvider provider,
  ) {
    return call(
      provider.memoryId,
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
  String? get name => r'memoryCommentsNotifierProvider';
}

/// See also [MemoryCommentsNotifier].
class MemoryCommentsNotifierProvider
    extends AutoDisposeAsyncNotifierProviderImpl<MemoryCommentsNotifier,
        List<MemoryComment>> {
  /// See also [MemoryCommentsNotifier].
  MemoryCommentsNotifierProvider(
    String memoryId,
  ) : this._internal(
          () => MemoryCommentsNotifier()..memoryId = memoryId,
          from: memoryCommentsNotifierProvider,
          name: r'memoryCommentsNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$memoryCommentsNotifierHash,
          dependencies: MemoryCommentsNotifierFamily._dependencies,
          allTransitiveDependencies:
              MemoryCommentsNotifierFamily._allTransitiveDependencies,
          memoryId: memoryId,
        );

  MemoryCommentsNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.memoryId,
  }) : super.internal();

  final String memoryId;

  @override
  FutureOr<List<MemoryComment>> runNotifierBuild(
    covariant MemoryCommentsNotifier notifier,
  ) {
    return notifier.build(
      memoryId,
    );
  }

  @override
  Override overrideWith(MemoryCommentsNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: MemoryCommentsNotifierProvider._internal(
        () => create()..memoryId = memoryId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        memoryId: memoryId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<MemoryCommentsNotifier,
      List<MemoryComment>> createElement() {
    return _MemoryCommentsNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MemoryCommentsNotifierProvider &&
        other.memoryId == memoryId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, memoryId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin MemoryCommentsNotifierRef
    on AutoDisposeAsyncNotifierProviderRef<List<MemoryComment>> {
  /// The parameter `memoryId` of this provider.
  String get memoryId;
}

class _MemoryCommentsNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<MemoryCommentsNotifier,
        List<MemoryComment>> with MemoryCommentsNotifierRef {
  _MemoryCommentsNotifierProviderElement(super.provider);

  @override
  String get memoryId => (origin as MemoryCommentsNotifierProvider).memoryId;
}

String _$memoryCreationNotifierHash() =>
    r'3ab6510ecc6ff9d01abc35f70fc47c6481202aaa';

/// See also [MemoryCreationNotifier].
@ProviderFor(MemoryCreationNotifier)
final memoryCreationNotifierProvider =
    AutoDisposeAsyncNotifierProvider<MemoryCreationNotifier, Memory?>.internal(
  MemoryCreationNotifier.new,
  name: r'memoryCreationNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$memoryCreationNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MemoryCreationNotifier = AutoDisposeAsyncNotifier<Memory?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
