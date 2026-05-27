// lib/services/location_service.dart
// GPS LOCATION: DINONAKTIFKAN
// Untuk pengembangan user meminta GPS dinonaktifkan.
// File ini tetap mempertahankan API surface sehingga pemanggil tidak perlu diubah banyak.

import 'dart:async';
import 'dart:math' as math;

/// Sederhana model lokasi internal (menggantikan Position dari geolocator)
class LocationData {
  final double latitude;
  final double longitude;

  const LocationData({required this.latitude, required this.longitude});

  @override
  String toString() => 'LocationData(lat: $latitude, lon: $longitude)';
}

class LocationService {
  /// LOCATION DISABLED
  /// Return null to indicate location not available. Keep signature async for compatibility.
  static Future<LocationData?> getCurrentLocation() async {
    return null;
  }

  /// Stream of location updates - since GPS disabled, return an empty stream that never emits.
  static Stream<LocationData> getLocationStream({
    // kept parameters for API compatibility
    int distanceFilter = 10,
  }) {
    return const Stream<LocationData>.empty();
  }

  /// Distance calculation kept (pure function) - useful if app wants to compute distances
  /// between two known coordinates. This does not require geolocator.
  static double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    // Haversine formula
    const double toRad = math.pi / 180.0;
    final double dLat = (endLatitude - startLatitude) * toRad;
    final double dLon = (endLongitude - startLongitude) * toRad;
    final double lat1 = startLatitude * toRad;
    final double lat2 = endLatitude * toRad;

    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) * math.cos(lat2) * math.sin(dLon / 2) * math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    const double earthRadius = 6371000; // meters
    return earthRadius * c;
  }
}



