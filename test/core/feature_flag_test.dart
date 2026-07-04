import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokasyon/core/services/feature_flag_service.dart';

void main() {
  test('FeatureFlags local defaults match requirements', () {
    final defaults = FeatureFlags.defaults();
    
    expect(defaults.enableStories, isTrue);
    expect(defaults.enableBusinessDirectory, isTrue);
    expect(defaults.enableWeatherOverlay, isTrue);
    expect(defaults.maxCommentLength, equals(200));
  });

  test('FeatureFlagNotifier initializes with fallback defaults', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final flags = container.read(featureFlagNotifierProvider);
    
    expect(flags.enableStories, isTrue);
    expect(flags.enableBusinessDirectory, isTrue);
    expect(flags.enableWeatherOverlay, isTrue);
    expect(flags.maxCommentLength, equals(200));
  });
}
