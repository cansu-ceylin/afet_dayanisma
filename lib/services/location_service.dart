import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../utils/geo.dart';

class LocationResult {
  final GeoPoint point;

  /// false ise cihaz konumu alınamadı, varsayılan konum kullanılıyor.
  final bool isReal;
  const LocationResult(this.point, this.isReal);
}

class LocationService {
  /// Konum izni verilmezse kullanılan varsayılan nokta (Ankara, Kızılay).
  static const fallback = GeoPoint(39.9208, 32.8541);

  static bool get _isMac =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  static const _macChannel = MethodChannel('afet/location');

  Future<LocationResult> current({bool lowPower = false}) async {
    if (_isMac) return _currentMac();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return await _lastKnownOrFallback();
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return const LocationResult(fallback, false);
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          // Afet modunda düşük doğruluk = daha az pil tüketimi.
          accuracy: lowPower ? LocationAccuracy.low : LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 12),
        ),
      );
      return LocationResult(GeoPoint(pos.latitude, pos.longitude), true);
    } catch (_) {
      return _lastKnownOrFallback();
    }
  }

  /// Mac: konum, macos/Runner/MainFlutterWindow.swift içindeki yerel kod ile
  /// alınır (geolocator eklentisi yeni macOS'ta izni yanlış okuyor).
  Future<LocationResult> _currentMac() async {
    try {
      final r = await _macChannel
          .invokeMapMethod<String, double>('getLocation')
          .timeout(const Duration(seconds: 30));
      if (r != null) {
        return LocationResult(GeoPoint(r['lat']!, r['lng']!), true);
      }
    } catch (_) {
      // İzin yok ya da konum bulunamadı: varsayılan konuma düş.
    }
    return const LocationResult(fallback, false);
  }

  Future<LocationResult> _lastKnownOrFallback() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return LocationResult(GeoPoint(last.latitude, last.longitude), true);
      }
    } catch (_) {}
    return const LocationResult(fallback, false);
  }
}
