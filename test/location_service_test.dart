import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:notes_image_location/services/location_service.dart';

class FakeGps extends GeolocatorPlatform {
  bool enabled = true, timeout = false;
  int requests = 0;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission requested = LocationPermission.whileInUse;
  @override
  Future<bool> isLocationServiceEnabled() async => enabled;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return requested;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    if (timeout) throw TimeoutException('no fix');
    return Position(
      longitude: 51.4,
      latitude: 35.7,
      timestamp: DateTime(2026),
      accuracy: 10,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

void main() {
  late GeolocatorPlatform original;
  late FakeGps gps;
  setUp(() {
    original = GeolocatorPlatform.instance;
    gps = FakeGps();
    GeolocatorPlatform.instance = gps;
  });
  tearDown(() {
    GeolocatorPlatform.instance = original;
  });
  test('disabled GPS offers device location settings', () async {
    gps.enabled = false;
    await expectLater(
      LocationService().current(),
      throwsA(
        isA<LocationFailure>().having((e) => e.gps, 'GPS settings', true),
      ),
    );
  });
  test('temporary denial requests permission and can succeed', () async {
    gps.permission = LocationPermission.denied;
    final pos = await LocationService().current();
    expect(pos.latitude, 35.7);
    expect(gps.requests, 1);
  });
  test('denial and permanent denial are recoverable failures', () async {
    gps.permission = LocationPermission.denied;
    gps.requested = LocationPermission.denied;
    await expectLater(
      LocationService().current(),
      throwsA(isA<LocationFailure>()),
    );
    gps.permission = LocationPermission.deniedForever;
    await expectLater(
      LocationService().current(),
      throwsA(
        isA<LocationFailure>().having((e) => e.settings, 'app settings', true),
      ),
    );
  });
  test('GPS timeout becomes an actionable failure', () async {
    gps.timeout = true;
    await expectLater(
      LocationService().current(),
      throwsA(
        isA<LocationFailure>().having(
          (e) => e.message,
          'message',
          contains('دوباره'),
        ),
      ),
    );
  });
}
