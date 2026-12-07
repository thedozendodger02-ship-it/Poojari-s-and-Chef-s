import 'dart:math';

import 'package:geolocator/geolocator.dart';

/// A place on the map, as captured by the phone's GPS.
class GeoPoint {
  const GeoPoint(this.lat, this.lng, {this.accuracyM, this.mocked = false});
  final double lat;
  final double lng;

  /// GPS accuracy in metres, as reported by the phone.
  final int? accuracyM;

  /// The phone said the location came from a fake-GPS app.
  final bool mocked;

  /// Straight-line distance in kilometres.
  double distanceKm(GeoPoint o) {
    const r = 6371.0;
    double rad(double d) => d * pi / 180;
    final dLat = rad(o.lat - lat), dLng = rad(o.lng - lng);
    final a = pow(sin(dLat / 2), 2) + cos(rad(lat)) * cos(rad(o.lat)) * pow(sin(dLng / 2), 2);
    return 2 * r * asin(sqrt(a));
  }

  bool get inIndia => lat >= 6 && lat <= 37.5 && lng >= 68 && lng <= 97.5;

  String get label => '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

  Uri get mapLink => Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
}

/// Kadapa town centre, to flag listings far from the launch city.
const kadapaCentre = GeoPoint(14.4673, 78.8242);
const farFromKadapaKm = 60.0;

/// Why a location could not be taken.
enum LocationProblem { serviceOff, denied, deniedForever, failed }

class LocationException implements Exception {
  const LocationException(this.problem);
  final LocationProblem problem;
}

/// Takes the current GPS position. Replaced in tests.
Future<GeoPoint> Function() captureLocation = _gps;

Future<GeoPoint> _gps() async {
  if (!await Geolocator.isLocationServiceEnabled()) throw const LocationException(LocationProblem.serviceOff);
  var perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
  if (perm == LocationPermission.denied) throw const LocationException(LocationProblem.denied);
  if (perm == LocationPermission.deniedForever) throw const LocationException(LocationProblem.deniedForever);
  try {
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, timeLimit: Duration(seconds: 30)),
    );
    return GeoPoint(p.latitude, p.longitude, accuracyM: p.accuracy.round(), mocked: p.isMocked);
  } catch (_) {
    throw const LocationException(LocationProblem.failed);
  }
}
