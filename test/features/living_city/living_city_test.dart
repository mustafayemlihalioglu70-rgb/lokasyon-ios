import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/features/living_city/domain/entities/weather_data.dart';
import 'package:lokasyon/features/living_city/data/repositories_impl/living_city_repository_impl.dart';

class TestLivingCityRepository extends LivingCityRepositoryImpl {}

void main() {
  group('LivingCityRepository', () {
    late TestLivingCityRepository repository;

    setUp(() {
      repository = TestLivingCityRepository();
    });

    test('should map WMO weather codes to WeatherCondition correctly', () {
      expect(repository.mapWeatherCode(0), WeatherCondition.sunny);
      expect(repository.mapWeatherCode(1), WeatherCondition.cloudy);
      expect(repository.mapWeatherCode(3), WeatherCondition.cloudy);
      expect(repository.mapWeatherCode(45), WeatherCondition.fog);
      expect(repository.mapWeatherCode(51), WeatherCondition.rain);
      expect(repository.mapWeatherCode(82), WeatherCondition.rain);
      expect(repository.mapWeatherCode(73), WeatherCondition.snow);
      expect(repository.mapWeatherCode(95), WeatherCondition.storm);
    });

    test('should construct weather descriptions correctly', () {
      expect(
        repository.weatherDescription(WeatherCondition.sunny, 25.5),
        'Güneşli, 25.5°C',
      );
      expect(
        repository.weatherDescription(WeatherCondition.rain, 12.0),
        'Yağmurlu, 12.0°C',
      );
    });

    test('getCityScore should return a value between 60 and 100 based on city name', () async {
      final res1 = await repository.getCityScore(city: 'Istanbul');
      final res2 = await repository.getCityScore(city: 'Ankara');

      expect(res1.isSuccess, true);
      expect(res1.value! >= 60 && res1.value! <= 100, true);

      expect(res2.isSuccess, true);
      expect(res2.value! >= 60 && res2.value! <= 100, true);
    });
  });
}
