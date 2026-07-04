import 'package:flutter_test/flutter_test.dart';
import 'package:lokasyon/core/utils/geohash_helper.dart';

void main() {
  group('GeohashHelper', () {
    test('should encode coordinates correctly', () {
      final hash = GeohashHelper.encode(41.0082, 28.9784, precision: 6);
      expect(hash.length, 6);
      expect(hash.startsWith('sxk'), true); // Istanbul geohash region
    });

    test('should decode geohash back to coordinates range', () {
      final hash = GeohashHelper.encode(41.0082, 28.9784, precision: 9);
      final bounds = GeohashHelper.decode(hash);
      
      // bounds: [minLat, maxLat, minLng, maxLng]
      expect(41.0082 >= bounds[0] && 41.0082 <= bounds[1], true);
      expect(28.9784 >= bounds[2] && 28.9784 <= bounds[3], true);
    });

    test('should select correct precision based on zoom level', () {
      expect(GeohashHelper.getPrecisionForZoom(15.0), 6);
      expect(GeohashHelper.getPrecisionForZoom(13.0), 5);
      expect(GeohashHelper.getPrecisionForZoom(8.0), 3);
    });

    test('should compute geohashes in bounds', () {
      final geohashes = GeohashHelper.getGeohashesInBounds(
        minLat: 41.00,
        maxLat: 41.02,
        minLng: 28.96,
        maxLng: 28.99,
        precision: 6,
      );
      
      expect(geohashes.isNotEmpty, true);
      for (final gh in geohashes) {
        expect(gh.length, 6);
        expect(gh.startsWith('sxk'), true);
      }
    });
  });
}
