import 'dart:math' as math;

abstract final class GeoHash {
  static const _alphabet = '0123456789bcdefghjkmnpqrstuvwxyz';
  static const _earthRadiusKm = 6371.0;

  static String encode(double latitude, double longitude, {int precision = 4}) {
    var latMin = -90.0;
    var latMax = 90.0;
    var lonMin = -180.0;
    var lonMax = 180.0;
    var even = true;
    var bits = 0;
    var value = 0;
    final output = StringBuffer();
    while (output.length < precision) {
      value <<= 1;
      if (even) {
        final middle = (lonMin + lonMax) / 2;
        if (longitude >= middle) {
          value |= 1;
          lonMin = middle;
        } else {
          lonMax = middle;
        }
      } else {
        final middle = (latMin + latMax) / 2;
        if (latitude >= middle) {
          value |= 1;
          latMin = middle;
        } else {
          latMax = middle;
        }
      }
      even = !even;
      bits++;
      if (bits == 5) {
        output.write(_alphabet[value]);
        bits = 0;
        value = 0;
      }
    }
    return output.toString();
  }

  static ({double latitude, double longitude})? decodeCenter(String hash) {
    if (hash.isEmpty) return null;

    var latMin = -90.0;
    var latMax = 90.0;
    var lonMin = -180.0;
    var lonMax = 180.0;
    var even = true;

    for (final character in hash.split('')) {
      final value = _alphabet.indexOf(character);
      if (value < 0) return null;
      for (var mask = 16; mask > 0; mask >>= 1) {
        if (even) {
          final middle = (lonMin + lonMax) / 2;
          if ((value & mask) != 0) {
            lonMin = middle;
          } else {
            lonMax = middle;
          }
        } else {
          final middle = (latMin + latMax) / 2;
          if ((value & mask) != 0) {
            latMin = middle;
          } else {
            latMax = middle;
          }
        }
        even = !even;
      }
    }

    return (
      latitude: (latMin + latMax) / 2,
      longitude: (lonMin + lonMax) / 2,
    );
  }

  static double? distanceToHashKm(
    double latitude,
    double longitude,
    String hash,
  ) {
    final center = decodeCenter(hash);
    if (center == null) return null;

    final lat1 = _radians(latitude);
    final lat2 = _radians(center.latitude);
    final deltaLat = lat2 - lat1;
    final deltaLon = _radians(center.longitude - longitude);
    final a = math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
    return 2 * _earthRadiusKm * math.asin(math.sqrt(a.clamp(0.0, 1.0)));
  }

  static double _radians(double degrees) => degrees * math.pi / 180;
}
