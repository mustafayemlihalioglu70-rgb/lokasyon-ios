// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'living_city_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$weatherHash() => r'471774c0497732b56b530bb4ab1ea5f9668f3fa4';

/// See also [weather].
@ProviderFor(weather)
final weatherProvider = AutoDisposeFutureProvider<WeatherData>.internal(
  weather,
  name: r'weatherProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$weatherHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef WeatherRef = AutoDisposeFutureProviderRef<WeatherData>;
String _$cityScoreHash() => r'e8253459f77461db0f7f76b7a650f03c50199e02';

/// See also [cityScore].
@ProviderFor(cityScore)
final cityScoreProvider = AutoDisposeFutureProvider<int>.internal(
  cityScore,
  name: r'cityScoreProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$cityScoreHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef CityScoreRef = AutoDisposeFutureProviderRef<int>;
String _$livingCityHash() => r'90a28f6ceca749f9c690d9165873282e213777e0';

/// See also [livingCity].
@ProviderFor(livingCity)
final livingCityProvider = AutoDisposeProvider<LivingCityState?>.internal(
  livingCity,
  name: r'livingCityProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$livingCityHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef LivingCityRef = AutoDisposeProviderRef<LivingCityState?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
