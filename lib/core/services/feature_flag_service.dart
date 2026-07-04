import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'logger_service.dart';

part 'feature_flag_service.g.dart';

class FeatureFlags {
  final bool enableStories;
  final bool enableBusinessDirectory;
  final bool enableWeatherOverlay;
  final int maxCommentLength;

  const FeatureFlags({
    required this.enableStories,
    required this.enableBusinessDirectory,
    required this.enableWeatherOverlay,
    required this.maxCommentLength,
  });

  factory FeatureFlags.defaults() => const FeatureFlags(
        enableStories: true,
        enableBusinessDirectory: true,
        enableWeatherOverlay: true,
        maxCommentLength: 200,
      );

  factory FeatureFlags.fromRemoteConfig(FirebaseRemoteConfig config) {
    return FeatureFlags(
      enableStories: config.getBool('enableStories'),
      enableBusinessDirectory: config.getBool('enableBusinessDirectory'),
      enableWeatherOverlay: config.getBool('enableWeatherOverlay'),
      maxCommentLength: config.getInt('maxCommentLength'),
    );
  }
}

@riverpod
class FeatureFlagNotifier extends _$FeatureFlagNotifier {
  @override
  FeatureFlags build() {
    _initializeRemoteConfig();
    return FeatureFlags.defaults();
  }

  Future<void> _initializeRemoteConfig() async {
    try {
      final config = FirebaseRemoteConfig.instance;

      await config.setDefaults({
        'enableStories': true,
        'enableBusinessDirectory': true,
        'enableWeatherOverlay': true,
        'maxCommentLength': 200,
      });

      await config.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 15),
        minimumFetchInterval: kDebugMode ? Duration.zero : const Duration(hours: 1),
      ));

      final activated = await config.fetchAndActivate();
      LoggerService.i('Remote Config activated successfully: $activated');
      
      state = FeatureFlags.fromRemoteConfig(config);
    } catch (e, stack) {
      LoggerService.e('Failed to fetch Remote Config. Using fallback defaults.', e, stack);
    }
  }
}
