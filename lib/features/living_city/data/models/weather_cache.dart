import 'package:isar/isar.dart';

part 'weather_cache.g.dart';

@collection
class WeatherCache {
  Id id = Isar.autoIncrement;

  String? condition; // 'sunny', 'cloudy', 'rain', 'snow', 'storm', 'fog'
  double? temperature;
  String? description;
  double? latitude;
  double? longitude;
  
  DateTime? cachedAt;
}
