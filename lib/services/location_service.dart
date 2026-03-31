import 'package:flutter_exam2/models/fair_model.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Request location permission and get current position
  static Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null; // Permissions are denied
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null; // Permissions are denied forever
    }

    // When we reach here, permissions are granted and we can continue accessing the position of the device.
    return await Geolocator.getCurrentPosition();
  }

  /// Convert coordinates to a readable address
  static Future<String> getAddressFromCoordinates(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      }
    } catch (e) {
      print(e);
    }
    return "Address not found";
  }

  /// Find the nearest fair based on current coordinates
  static FairModel? getNearestFair(double currentLat, double currentLng) {
    if (FairModel.predefinedFairs.isEmpty) return null;

    FairModel? nearest;
    double minDistance = double.infinity;

    for (var fair in FairModel.predefinedFairs) {
      double distance = Geolocator.distanceBetween(
        currentLat,
        currentLng,
        fair.latitude,
        fair.longitude,
      );

      if (distance < minDistance) {
        minDistance = distance;
        nearest = fair;
      }
    }
    return nearest;
  }

  /// Calculate distance between current location and a specific fair in meters
  static double getDistanceToFair(double currentLat, double currentLng, FairModel fair) {
    return Geolocator.distanceBetween(
      currentLat,
      currentLng,
      fair.latitude,
      fair.longitude,
    );
  }

  /// Check if user is within the radius of a fair
  static bool isUserAtFair(double currentLat, double currentLng, FairModel fair) {
    double distance = getDistanceToFair(currentLat, currentLng, fair);
    return distance <= fair.radiusInMeters;
  }
}
