import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/weather_data.dart';
import '../../data/repositories_impl/living_city_repository_impl.dart';
import '../../../discover/presentation/providers/discover_providers.dart';

part 'living_city_providers.g.dart';

enum DayNightCycle {
  morning,
  day,
  sunset,
  night;

  String get value => name;
}

enum Season {
  spring,
  summer,
  autumn,
  winter;

  String get value => name;
}

class LivingCityState {
  final WeatherData weather;
  final DayNightCycle timeOfDay;
  final Season season;
  final int cityScore;

  const LivingCityState({
    required this.weather,
    required this.timeOfDay,
    required this.season,
    required this.cityScore,
  });
}

@riverpod
Future<WeatherData> weather(WeatherRef ref) async {
  final locationState = ref.watch(currentLocationNotifierProvider);
  final pos = locationState.position;
  final repo = LivingCityRepositoryImpl();

  // If location is loading or not available, use default Istanbul coordinates
  final lat = pos?.latitude ?? 41.0082;
  final lng = pos?.longitude ?? 28.9784;

  final res = await repo.getCurrentWeather(latitude: lat, longitude: lng);
  return res.fold(
    onSuccess: (data) => data,
    onFailure: (_) => WeatherData(
      condition: WeatherCondition.cloudy,
      temperature: 20.0,
      description: 'Bulutlu',
      timestamp: DateTime.now(),
    ),
  );
}

@riverpod
Future<int> cityScore(CityScoreRef ref) async {
  final repo = LivingCityRepositoryImpl();
  final res = await repo.getCityScore(city: 'Istanbul');
  return res.fold(
    onSuccess: (data) => data,
    onFailure: (_) => 78,
  );
}

@riverpod
LivingCityState? livingCity(LivingCityRef ref) {
  final weatherAsync = ref.watch(weatherProvider);
  final scoreAsync = ref.watch(cityScoreProvider);

  if (weatherAsync.hasValue && scoreAsync.hasValue) {
    final weather = weatherAsync.value!;
    final score = scoreAsync.value!;
    
    final timeOfDay = _calculateDayNightCycle();
    final season = _calculateSeason();

    return LivingCityState(
      weather: weather,
      timeOfDay: timeOfDay,
      season: season,
      cityScore: score,
    );
  }

  return null;
}

DayNightCycle _calculateDayNightCycle() {
  final hour = DateTime.now().hour;
  if (hour >= 6 && hour < 10) return DayNightCycle.morning;
  if (hour >= 10 && hour < 18) return DayNightCycle.day;
  if (hour >= 18 && hour < 20) return DayNightCycle.sunset;
  return DayNightCycle.night;
}

Season _calculateSeason() {
  final month = DateTime.now().month;
  if (month >= 3 && month <= 5) return Season.spring;
  if (month >= 6 && month <= 8) return Season.summer;
  if (month >= 9 && month <= 11) return Season.autumn;
  return Season.winter;
}
