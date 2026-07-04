import 'package:dio/dio.dart';
import 'package:isar/isar.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/services/isar_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/weather_data.dart';
import '../../domain/repositories/living_city_repository.dart';
import '../models/weather_cache.dart';

class LivingCityRepositoryImpl implements LivingCityRepository {
  final Dio _dio = Dio();
  Isar get _isar => IsarService.instance;

  @override
  Future<Result<WeatherData, Failure>> getCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    try {
      // 1. Check local cache
      final cached = await _isar.weatherCaches.where().findFirst();
      if (cached != null && cached.cachedAt != null) {
        final age = DateTime.now().difference(cached.cachedAt!);
        if (age < const Duration(minutes: 15)) {
          LoggerService.d('Returning cached weather data (Age: ${age.inMinutes} mins)');
          return Success(WeatherData(
            condition: WeatherCondition.fromString(cached.condition ?? 'cloudy'),
            temperature: cached.temperature ?? 20.0,
            description: cached.description ?? 'Bulutlu',
            timestamp: cached.cachedAt!,
          ));
        }
      }

      // 2. Fetch from Open-Meteo API
      LoggerService.d('Fetching fresh weather data from Open-Meteo API');
      final response = await _dio.get<Map<String, dynamic>>(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'current_weather': true,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        final current = data['current_weather'] as Map<String, dynamic>;
        final double temp = (current['temperature'] as num).toDouble();
        final int weathercode = (current['weathercode'] as num).toInt();

        final condition = mapWeatherCode(weathercode);
        final description = weatherDescription(condition, temp);

        final freshWeather = WeatherData(
          condition: condition,
          temperature: temp,
          description: description,
          timestamp: DateTime.now(),
        );

        // Cache in Isar
        await _isar.writeTxn(() async {
          await _isar.weatherCaches.clear(); // Only keep one current weather cache
          await _isar.weatherCaches.put(WeatherCache()
            ..condition = condition.name
            ..temperature = temp
            ..description = description
            ..latitude = latitude
            ..longitude = longitude
            ..cachedAt = DateTime.now());
        });

        return Success(freshWeather);
      }

      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: 'Invalid status code from weather provider',
      );
    } catch (e, stack) {
      LoggerService.e('Failed to fetch weather, using stale cache or fallback', e, stack);
      
      // Fallback to cache (even if expired)
      final cached = await _isar.weatherCaches.where().findFirst();
      if (cached != null) {
        return Success(WeatherData(
          condition: WeatherCondition.fromString(cached.condition ?? 'cloudy'),
          temperature: cached.temperature ?? 20.0,
          description: cached.description ?? 'Bulutlu (Önbellek)',
          timestamp: cached.cachedAt ?? DateTime.now(),
        ));
      }

      // Final fallback
      return Success(WeatherData(
        condition: WeatherCondition.cloudy,
        temperature: 20.0,
        description: 'Bulutlu (Hizmet dışı)',
        timestamp: DateTime.now(),
      ));
    }
  }

  @override
  Future<Result<int, Failure>> getCityScore({required String city}) async {
    try {
      // In a real application, fetch from Firestore.
      // For this sprint, we mock a City score based on the city string hash
      // to keep it dynamic and consistent.
      final int hash = city.toLowerCase().hashCode.abs() % 40 + 60; // Returns 60 - 100
      return Success(hash);
    } catch (e, stack) {
      LoggerService.e('Failed to load city vitality score', e, stack);
      return const Success(75); // Safe fallback score
    }
  }

  WeatherCondition mapWeatherCode(int code) {
    // WMO Weather codes
    if (code == 0) return WeatherCondition.sunny;
    if (code >= 1 && code <= 3) return WeatherCondition.cloudy;
    if (code == 45 || code == 48) return WeatherCondition.fog;
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) return WeatherCondition.rain;
    if (code >= 71 && code <= 77 || code == 85 || code == 86) return WeatherCondition.snow;
    if (code >= 95 && code <= 99) return WeatherCondition.storm;
    return WeatherCondition.cloudy;
  }

  String weatherDescription(WeatherCondition condition, double temp) {
    switch (condition) {
      case WeatherCondition.sunny:
        return 'Güneşli, ${temp.toStringAsFixed(1)}°C';
      case WeatherCondition.cloudy:
        return 'Bulutlu, ${temp.toStringAsFixed(1)}°C';
      case WeatherCondition.rain:
        return 'Yağmurlu, ${temp.toStringAsFixed(1)}°C';
      case WeatherCondition.snow:
        return 'Karlı, ${temp.toStringAsFixed(1)}°C';
      case WeatherCondition.storm:
        return 'Fırtınalı, ${temp.toStringAsFixed(1)}°C';
      case WeatherCondition.fog:
        return 'Sisli, ${temp.toStringAsFixed(1)}°C';
    }
  }
}
