import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../living_city/presentation/providers/living_city_providers.dart';
import '../../../living_city/domain/entities/weather_data.dart';

class WeatherBadge extends ConsumerWidget {
  const WeatherBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final livingState = ref.watch(livingCityProvider);
    if (livingState == null) return const SizedBox.shrink();

    final weather = livingState.weather;
    IconData weatherIcon = Icons.cloud_rounded;
    Color iconColor = AppPalette.darkAccent;

    switch (weather.condition) {
      case WeatherCondition.sunny:
        weatherIcon = Icons.wb_sunny_rounded;
        iconColor = AppPalette.warmAccent;
        break;
      case WeatherCondition.cloudy:
        weatherIcon = Icons.cloud_rounded;
        iconColor = AppPalette.darkAccent;
        break;
      case WeatherCondition.rain:
        weatherIcon = Icons.umbrella_rounded;
        iconColor = const Color(0xFF5A8DB6);
        break;
      case WeatherCondition.snow:
        weatherIcon = Icons.ac_unit_rounded;
        iconColor = const Color(0xFF7CB5D8);
        break;
      case WeatherCondition.storm:
        weatherIcon = Icons.thunderstorm_rounded;
        iconColor = const Color(0xFF6B5B95);
        break;
      case WeatherCondition.fog:
        weatherIcon = Icons.blur_on_rounded;
        iconColor = AppPalette.secondaryText;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppPalette.shadowColor,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: AppPalette.white.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppPalette.white.withValues(alpha: 0.7),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(weatherIcon, color: iconColor, size: 16),
                const SizedBox(width: 6),
                Text(
                  '${weather.temperature.toStringAsFixed(0)}°C',
                  style: const TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.primaryText,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
