import 'package:geolocator/geolocator.dart';
import 'dart:math';
import '../utils/constants.dart';

class LocationService {
  // Check and request location permission
  static Future<bool> checkAndRequestPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Get current location
  static Future<Position?> getCurrentLocation() async {
    final hasPermission = await checkAndRequestPermission();
    if (!hasPermission) return null;

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  // Calculate distance between two points in kilometers
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const p = 0.017453292519943295; // Pi/180
    final a =
        0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  // Check if location is within service radius
  static bool isWithinServiceRadius(double latitude, double longitude) {
    final distance = calculateDistance(
      AppConstants.tokoLatitude,
      AppConstants.tokoLongitude,
      latitude,
      longitude,
    );

    return distance <= AppConstants.maxRadiusKm;
  }

  // Get distance from toko
  static double getDistanceFromToko(double latitude, double longitude) {
    return calculateDistance(
      AppConstants.tokoLatitude,
      AppConstants.tokoLongitude,
      latitude,
      longitude,
    );
  }

  // Format distance for display
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toStringAsFixed(0)} meter';
    } else {
      return '${distanceKm.toStringAsFixed(2)} km';
    }
  }
}
