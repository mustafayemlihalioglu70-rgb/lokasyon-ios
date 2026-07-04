// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discover_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$searchResultsHash() => r'92c85b66c12420bcf7c8a1d58cb4941411d0f86d';

/// See also [searchResults].
@ProviderFor(searchResults)
final searchResultsProvider =
    AutoDisposeFutureProvider<List<DiscoverMarker>>.internal(
  searchResults,
  name: r'searchResultsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$searchResultsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SearchResultsRef = AutoDisposeFutureProviderRef<List<DiscoverMarker>>;
String _$currentLocationNotifierHash() =>
    r'10ebd88560f0307cbf2e47eacb18c3f2f51c29ff';

/// See also [CurrentLocationNotifier].
@ProviderFor(CurrentLocationNotifier)
final currentLocationNotifierProvider = AutoDisposeNotifierProvider<
    CurrentLocationNotifier, LocationState>.internal(
  CurrentLocationNotifier.new,
  name: r'currentLocationNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currentLocationNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$CurrentLocationNotifier = AutoDisposeNotifier<LocationState>;
String _$discoverMapNotifierHash() =>
    r'222d76a77f2a7e5594f6de3870cba66af6313811';

/// See also [DiscoverMapNotifier].
@ProviderFor(DiscoverMapNotifier)
final discoverMapNotifierProvider =
    AutoDisposeNotifierProvider<DiscoverMapNotifier, MapViewportState>.internal(
  DiscoverMapNotifier.new,
  name: r'discoverMapNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$discoverMapNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DiscoverMapNotifier = AutoDisposeNotifier<MapViewportState>;
String _$filterNotifierHash() => r'4654f9aa58c7826375c0526edca2510af51c733e';

/// See also [FilterNotifier].
@ProviderFor(FilterNotifier)
final filterNotifierProvider =
    AutoDisposeNotifierProvider<FilterNotifier, List<String>>.internal(
  FilterNotifier.new,
  name: r'filterNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$filterNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$FilterNotifier = AutoDisposeNotifier<List<String>>;
String _$searchNotifierHash() => r'4a724f3020ff17284e23b95c643f202b5f6291f2';

/// See also [SearchNotifier].
@ProviderFor(SearchNotifier)
final searchNotifierProvider =
    AutoDisposeNotifierProvider<SearchNotifier, String>.internal(
  SearchNotifier.new,
  name: r'searchNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$searchNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SearchNotifier = AutoDisposeNotifier<String>;
String _$selectedMarkerNotifierHash() =>
    r'186319e3e8775df51961c8587ef3f510d8e5cb67';

/// See also [SelectedMarkerNotifier].
@ProviderFor(SelectedMarkerNotifier)
final selectedMarkerNotifierProvider = AutoDisposeNotifierProvider<
    SelectedMarkerNotifier, DiscoverMarker?>.internal(
  SelectedMarkerNotifier.new,
  name: r'selectedMarkerNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$selectedMarkerNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SelectedMarkerNotifier = AutoDisposeNotifier<DiscoverMarker?>;
String _$markerNotifierHash() => r'ad007842baf0c4f160f998047843898c15f3b1da';

/// See also [MarkerNotifier].
@ProviderFor(MarkerNotifier)
final markerNotifierProvider = AutoDisposeAsyncNotifierProvider<MarkerNotifier,
    List<DiscoverMarker>>.internal(
  MarkerNotifier.new,
  name: r'markerNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$markerNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MarkerNotifier = AutoDisposeAsyncNotifier<List<DiscoverMarker>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
