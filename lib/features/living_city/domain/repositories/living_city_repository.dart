import '../../../../core/utils/result.dart';
import '../../../../core/errors/failures.dart';
import '../entities/weather_data.dart';

abstract class LivingCityRepository {
  /// Fetches weather data for a given location, checking cache with 15-minute TTL.
  Future<Result<WeatherData, Failure>> getCurrentWeather({
    required double latitude,
    required double longitude,
  });

  /// Fetches the City Vitality Score (0-100) for a given city name.
  Future<Result<int, Failure>> getCityScore({required String city});
}
