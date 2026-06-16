import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationService {

  // ── Request permissions + get current position ────────
  static Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // ── Stream position updates ───────────────────────────
  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy:          LocationAccuracy.high,
        distanceFilter:    10, // update every 10 meters
        timeLimit:         Duration(seconds: 3),
      ),
    );
  }

  // ── Calculate distance between two points (meters) ───
  static double distanceBetween(
    double startLat, double startLng,
    double endLat,   double endLng,
  ) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }

  // ── Convert Position to LatLng ────────────────────────
  static LatLng toLatLng(Position position) =>
      LatLng(position.latitude, position.longitude);

  // ── Check if location services enabled ───────────────
  static Future<bool> isServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();
}