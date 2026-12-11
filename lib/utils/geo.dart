import 'dart:math';

/// Basit enlem/boylam noktası.
class GeoPoint {
  final double lat;
  final double lng;
  const GeoPoint(this.lat, this.lng);

  /// Bu noktadan kuzeye [northKm], doğuya [eastKm] kaydırılmış yeni nokta.
  GeoPoint offsetKm(double northKm, double eastKm) {
    final dLat = northKm / 110.574;
    final dLng = eastKm / (111.320 * cos(lat * pi / 180));
    return GeoPoint(lat + dLat, lng + dLng);
  }

  String get mapsUrl => 'https://maps.google.com/?q=$lat,$lng';
}

/// İki nokta arasındaki kuş uçuşu mesafe (km) - Haversine formülü.
double distanceKm(GeoPoint a, GeoPoint b) {
  const r = 6371.0;
  final dLat = _rad(b.lat - a.lat);
  final dLng = _rad(b.lng - a.lng);
  final h = sin(dLat / 2) * sin(dLat / 2) +
      cos(_rad(a.lat)) * cos(_rad(b.lat)) * sin(dLng / 2) * sin(dLng / 2);
  return 2 * r * asin(sqrt(h));
}

double _rad(double deg) => deg * pi / 180;

String formatKm(double km) =>
    km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';

final _rnd = Random();
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch}${_rnd.nextInt(9999)}';
