// Tests for every location permission case, with a fake GPS
// (so no phone is needed).

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

import 'package:cinema_versal/services/location_service.dart';

/// A pretend GPS: we choose what it answers.
class FakeGps extends GeolocatorPlatform {
  bool gpsOn = true;
  LocationPermission permission = LocationPermission.denied;
  LocationPermission answerToPopup = LocationPermission.whileInUse;
  bool turnOffWhileSearching = false;
  bool noFreshFix = false; // like iOS "location unknown"
  Position? lastKnown;
  int popupsShown = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => gpsOn;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    popupsShown++;
    permission = answerToPopup;
    return permission;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    if (turnOffWhileSearching) throw const LocationServiceDisabledException();
    if (noFreshFix) throw Exception('kCLErrorDomain error 0');
    return cairo;
  }

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async => lastKnown;

  static final cairo = Position(
    latitude: 30.04,
    longitude: 31.23,
    timestamp: DateTime(2026),
    accuracy: 20,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

/// Runs getPosition and returns the problem (null = it worked).
Future<LocationProblem?> problemOf({bool askPermission = true}) async {
  try {
    await LocationService.getPosition(askPermission: askPermission);
    return null;
  } on LocationException catch (e) {
    return e.problem;
  }
}

void main() {
  late FakeGps gps;

  setUp(() {
    gps = FakeGps();
    GeolocatorPlatform.instance = gps;
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('already allowed: works, no popup', () async {
    gps.permission = LocationPermission.whileInUse;
    expect(await problemOf(), isNull);
    expect(gps.popupsShown, 0);
  });

  test('first time + user allows: works', () async {
    expect(await problemOf(), isNull);
    expect(gps.popupsShown, 1);
  });

  test('user taps "Don\'t allow" (Android): denied', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    gps.answerToPopup = LocationPermission.denied;
    expect(await problemOf(), LocationProblem.denied);
  });

  test('blocked forever: needs settings', () async {
    gps.permission = LocationPermission.deniedForever;
    expect(await problemOf(), LocationProblem.deniedForever);
    expect(gps.popupsShown, 0);
  });

  test('iPhone restricted (popup can\'t show): needs settings', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    gps.answerToPopup = LocationPermission.denied;
    expect(await problemOf(), LocationProblem.deniedForever);
  });

  test('GPS off', () async {
    gps.gpsOn = false;
    expect(await problemOf(), LocationProblem.gpsOff);
  });

  test('GPS turned off while searching', () async {
    gps.permission = LocationPermission.whileInUse;
    gps.turnOffWhileSearching = true;
    expect(await problemOf(), LocationProblem.gpsOff);
  });

  test('no fresh fix: uses the last known position', () async {
    gps.permission = LocationPermission.whileInUse;
    gps.noFreshFix = true;
    gps.lastKnown = FakeGps.cairo;
    expect(await problemOf(), isNull);
  });

  test('no fresh fix and no last position: failed', () async {
    gps.permission = LocationPermission.whileInUse;
    gps.noFreshFix = true;
    expect(await problemOf(), LocationProblem.failed);
  });

  test('booking mode never shows the popup', () async {
    expect(await problemOf(askPermission: false), LocationProblem.denied);
    expect(gps.popupsShown, 0);
  });

  test('booking mode works when already allowed', () async {
    gps.permission = LocationPermission.always;
    expect(await problemOf(askPermission: false), isNull);
  });
}
