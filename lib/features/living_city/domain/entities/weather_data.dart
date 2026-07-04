enum WeatherCondition {
  sunny,
  cloudy,
  rain,
  snow,
  storm,
  fog;

  static WeatherCondition fromString(String val) {
    return WeatherCondition.values.firstWhere(
      (e) => e.name == val,
      orElse: () => WeatherCondition.cloudy,
    );
  }
}

class WeatherData {
  final WeatherCondition condition;
  final double temperature;
  final String description;
  final DateTime timestamp;

  const WeatherData({
    required this.condition,
    required this.temperature,
    required this.description,
    required this.timestamp,
  });
}
