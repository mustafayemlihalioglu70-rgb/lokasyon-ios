import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'logger_service.dart';

class LocationService {
  LocationService._();

  static Future<String> getDetailedAddress(double lat, double lng) async {
    try {
      final dio = Dio();
      dio.options.headers['User-Agent'] = 'LokasyonApp/1.0';
      final response = await dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'json',
          'lat': lat,
          'lon': lng,
          'zoom': 18,
          'addressdetails': 1,
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        final address = response.data['address'] as Map<String, dynamic>?;
        if (address != null) {
          final road = address['road'] as String?;
          final suburb = address['suburb'] as String? ?? address['neighbourhood'] as String?;
          final town = address['town'] as String? ?? address['district'] as String? ?? address['city_district'] as String?;
          final city = address['city'] as String? ?? address['province'] as String? ?? address['state'] as String?;
          
          final List<String> parts = [];
          if (road != null && road.isNotEmpty) parts.add(road);
          if (suburb != null && suburb.isNotEmpty) parts.add(suburb);
          if (town != null && town.isNotEmpty) parts.add(town);
          if (city != null && city.isNotEmpty) parts.add(city);
          
          if (parts.isNotEmpty) {
            return parts.take(3).join(', ');
          }
        }
      }
    } catch (e) {
      LoggerService.w('Reverse geocoding failed: $e');
    }
    return 'Bilinmeyen Konum';
  }

  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  static Position get _fallbackPosition => Position(
        latitude: 41.0082,
        longitude: 28.9784,
        timestamp: DateTime.now(),
        accuracy: 5.0,
        altitude: 0.0,
        altitudeAccuracy: 0.0,
        heading: 0.0,
        headingAccuracy: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        isMocked: true,
      );

  static Future<Position?> getCurrentPosition() async {
    try {
      final isEnabled = await isLocationServiceEnabled();
      if (!isEnabled) {
        LoggerService.w('Location services are disabled. Using fallback mock position.');
        return _fallbackPosition;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          LoggerService.w('Location permissions are denied. Using fallback mock position.');
          return _fallbackPosition;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        LoggerService.w('Location permissions are permanently denied. Using fallback mock position.');
        return _fallbackPosition;
      }

      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 5),
          ),
        );
      } catch (e) {
        LoggerService.w('Geolocator.getCurrentPosition failed: $e. Using fallback mock position.');
        return _fallbackPosition;
      }
    } catch (e, stack) {
      LoggerService.e('Failed to get current position, using fallback', e, stack);
      return _fallbackPosition;
    }
  }

  static Future<Position?> getBestAccuracyPosition({
    int attempts = 3,
    Duration interval = const Duration(milliseconds: 1500),
  }) async {
    Position? bestPosition;
    LoggerService.d('Querying GPS $attempts times to find the best accuracy reading...');

    for (int i = 0; i < attempts; i++) {
      final pos = await getCurrentPosition();
      if (pos != null) {
        LoggerService.d('Attempt ${i + 1}: lat=${pos.latitude}, lng=${pos.longitude}, accuracy=${pos.accuracy}m, mocked=${pos.isMocked}');
        if (bestPosition == null || pos.accuracy < bestPosition.accuracy) {
          bestPosition = pos;
        }
      }
      if (i < attempts - 1) {
        await Future<void>.delayed(interval);
      }
    }

    if (bestPosition != null) {
      LoggerService.i('Best accuracy found: ${bestPosition.accuracy} meters');
    }
    return bestPosition;
  }

  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }

  static bool verifyGPSAccuracy(Position position, {double maxAccuracyMeters = 200.0}) {
    final accuracy = position.accuracy;
    LoggerService.d('Verifying GPS accuracy: current=$accuracy meters, maxAllowed=$maxAccuracyMeters meters');
    return accuracy <= maxAccuracyMeters;
  }
}
