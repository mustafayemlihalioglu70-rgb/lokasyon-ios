class GeohashHelper {
  GeohashHelper._();

  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';
  static const Map<String, int> _base32Map = {
    '0': 0, '1': 1, '2': 2, '3': 3, '4': 4, '5': 5, '6': 6, '7': 7,
    '8': 8, '9': 9, 'b': 10, 'c': 11, 'd': 12, 'e': 13, 'f': 14, 'g': 15,
    'h': 16, 'j': 17, 'k': 18, 'm': 19, 'n': 20, 'p': 21, 'q': 22, 'r': 23,
    's': 24, 't': 25, 'u': 26, 'v': 27, 'w': 28, 'x': 29, 'y': 30, 'z': 31
  };

  /// Encodes latitude and longitude into a geohash of specified precision.
  static String encode(double latitude, double longitude, {int precision = 9}) {
    double minLat = -90.0, maxLat = 90.0;
    double minLng = -180.0, maxLng = 180.0;
    
    final buffer = StringBuffer();
    bool isEven = true;
    int bit = 0;
    int ch = 0;
    
    while (buffer.length < precision) {
      if (isEven) {
        final mid = (minLng + maxLng) / 2;
        if (longitude > mid) {
          ch |= 1 << (4 - bit);
          minLng = mid;
        } else {
          maxLng = mid;
        }
      } else {
        final mid = (minLat + maxLat) / 2;
        if (latitude > mid) {
          ch |= 1 << (4 - bit);
          minLat = mid;
        } else {
          maxLat = mid;
        }
      }
      
      isEven = !isEven;
      if (bit < 4) {
        bit++;
      } else {
        buffer.write(_base32[ch]);
        bit = 0;
        ch = 0;
      }
    }
    return buffer.toString();
  }

  /// Decodes a geohash into its bounding box: [minLat, maxLat, minLng, maxLng].
  static List<double> decode(String geohash) {
    double minLat = -90.0, maxLat = 90.0;
    double minLng = -180.0, maxLng = 180.0;
    
    bool isEven = true;
    for (int i = 0; i < geohash.length; i++) {
      final c = geohash[i];
      final cd = _base32Map[c];
      if (cd == null) continue;
      
      for (int mask = 16; mask > 0; mask >>= 1) {
        if (isEven) {
          final mid = (minLng + maxLng) / 2;
          if ((cd & mask) != 0) {
            minLng = mid;
          } else {
            maxLng = mid;
          }
        } else {
          final mid = (minLat + maxLat) / 2;
          if ((cd & mask) != 0) {
            minLat = mid;
          } else {
            maxLat = mid;
          }
        }
        isEven = !isEven;
      }
    }
    return [minLat, maxLat, minLng, maxLng];
  }

  /// Returns geohash cell sizes (latitude error, longitude error) for a given precision.
  static List<double> getCellSizes(int precision) {
    switch (precision) {
      case 1: return [45.0, 45.0];
      case 2: return [9.0, 9.0];
      case 3: return [2.8125, 2.8125];
      case 4: return [0.703125, 0.703125];
      case 5: return [0.087890625, 0.17578125];
      case 6: return [0.02197265625, 0.02197265625];
      case 7: return [0.00274658203, 0.00549316406];
      default: return [0.0006866455, 0.0006866455];
    }
  }

  /// Returns the recommended geohash precision based on zoom level.
  static int getPrecisionForZoom(double zoom) {
    if (zoom < 4) return 1;
    if (zoom < 7) return 2;
    if (zoom < 10) return 3;
    if (zoom < 12) return 4;
    if (zoom < 14) return 5;
    if (zoom < 16) return 6;
    return 7;
  }

  /// Calculates all unique geohashes that intersect the given viewport bounds.
  static List<String> getGeohashesInBounds({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
    required int precision,
  }) {
    final sizes = getCellSizes(precision);
    final latStep = sizes[0];
    final lngStep = sizes[1];

    final Set<String> geohashes = {};

    // Iterate across the bounds
    for (double lat = minLat; lat <= maxLat + latStep; lat += latStep) {
      final currentLat = lat.clamp(-90.0, 90.0);
      for (double lng = minLng; lng <= maxLng + lngStep; lng += lngStep) {
        final currentLng = lng.clamp(-180.0, 180.0);
        geohashes.add(encode(currentLat, currentLng, precision: precision));
      }
    }
    
    // Also include corners to ensure full coverage
    geohashes.add(encode(minLat, minLng, precision: precision));
    geohashes.add(encode(minLat, maxLng, precision: precision));
    geohashes.add(encode(maxLat, minLng, precision: precision));
    geohashes.add(encode(maxLat, maxLng, precision: precision));

    return geohashes.toList();
  }
}
