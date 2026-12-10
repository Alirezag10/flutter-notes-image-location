import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationFailure implements Exception {
  const LocationFailure(
    this.message, {
    this.settings = false,
    this.gps = false,
  });
  final String message;
  final bool settings;
  final bool gps;
  @override
  String toString() => message;
}

class LocationService {
  Future<Position> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        'GPS خاموش است. مکان دستگاه را روشن کنید.',
        gps: true,
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        'مجوز مکان به‌صورت دائمی رد شده است. آن را در تنظیمات فعال کنید.',
        settings: true,
      );
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      throw const LocationFailure(
        'مجوز مکان داده نشد. می‌توانید بدون مکان ذخیره کنید.',
      );
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );
    } on TimeoutException {
      throw const LocationFailure(
        'موقعیت دریافت نشد. در فضای باز دوباره تلاش کنید.',
      );
    }
  }

  Future<void> settings({bool gps = false}) async {
    if (gps) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  Future<void> openMap(double lat, double lng) async {
    final geo = Uri.parse('geo:$lat,$lng?q=$lat,$lng');
    try {
      if (await launchUrl(geo, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      /* Try the browser fallback. */
    }
    if (!await launchUrl(
      Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': '$lat,$lng',
      }),
      mode: LaunchMode.externalApplication,
    )) {
      throw const LocationFailure('برنامه نقشه یا مرورگر در دسترس نیست.');
    }
  }
}
