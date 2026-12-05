import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';

/// Why we couldn't get the location, so the screen can show the right button.
enum LocationProblem {
  gpsOff, // location is turned off on the phone
  denied, // the user said "Don't allow"
  deniedForever, // blocked: only the phone settings can fix it
  failed, // anything else (no signal, timeout...)
}

class LocationException implements Exception {
  final LocationProblem problem;
  const LocationException(this.problem);

  String get message {
    switch (problem) {
      case LocationProblem.gpsOff:
        return 'Location is turned off.\nTurn it on to find cinemas near you.';
      case LocationProblem.denied:
        return 'We need your location to find cinemas near you.';
      case LocationProblem.deniedForever:
        return 'Location is blocked for Cinema Versal.\n'
            'Allow it in the phone settings.';
      case LocationProblem.failed:
        return "Couldn't get your location. Please try again.";
    }
  }
}

/// GPS: asks for permission and gets the phone's position.
class LocationService {
  /// askPermission: false = never show the permission popup,
  /// just fail if location is not allowed yet (used by the booking screen).
  static Future<Position> getPosition({bool askPermission = true}) async {
    try {
      // 1. Is location (GPS) turned on?
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationException(LocationProblem.gpsOff);
      }

      // 2. Do we have permission? If not, ask.
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (!askPermission) {
          throw const LocationException(LocationProblem.denied);
        }
        permission = await Geolocator.requestPermission();

        // On iPhone, "Don't allow" already comes back as deniedForever.
        // Still "denied" after asking = location is restricted
        // (e.g. parental controls): the popup can't show, so asking
        // again is useless. Send the user to the settings instead.
        if (permission == LocationPermission.denied &&
            defaultTargetPlatform == TargetPlatform.iOS) {
          throw const LocationException(LocationProblem.deniedForever);
        }
      }
      if (permission == LocationPermission.denied) {
        throw const LocationException(LocationProblem.denied);
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationException(LocationProblem.deniedForever);
      }

      // 3. Get the position. "medium" is enough to find cinemas
      // and it is faster + uses less battery than "best".
      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 15),
          ),
        );
      } on LocationServiceDisabledException {
        rethrow;
      } catch (e) {
        // no fresh fix (timeout, or iOS says "location unknown"):
        // use the last position the phone knows
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) return last;
        rethrow;
      }
    } on LocationException {
      rethrow;
    } on LocationServiceDisabledException {
      // location was turned off while we were waiting for the position
      throw const LocationException(LocationProblem.gpsOff);
    } catch (e) {
      throw const LocationException(LocationProblem.failed);
    }
  }

  /// Opens the right settings page for the problem.
  static Future<void> openSettings(LocationProblem problem) async {
    if (problem == LocationProblem.gpsOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  /// Distance between two points in km.
  static double distanceKm(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
  }
}
