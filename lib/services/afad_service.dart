import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Earthquake {
  final String id;
  final String location;
  final double lat;
  final double lng;
  final double magnitude;
  final double depth;
  final DateTime date;

  const Earthquake({
    required this.id,
    required this.location,
    required this.lat,
    required this.lng,
    required this.magnitude,
    required this.depth,
    required this.date,
  });

  static double _d(dynamic v) => double.tryParse('$v') ?? 0;

  factory Earthquake.fromAfad(Map<String, dynamic> j) => Earthquake(
        id: '${j['eventID']}',
        location: (j['location'] ?? '-') as String,
        lat: _d(j['latitude']),
        lng: _d(j['longitude']),
        magnitude: _d(j['magnitude']),
        depth: _d(j['depth']),
        // AFAD saatleri UTC olarak verir, cihaz saatine çeviriyoruz.
        date: DateTime.parse('${j['date']}Z').toLocal(),
      );
}

class EarthquakeFeed {
  final List<Earthquake> items;
  final DateTime? updatedAt;
  final bool fromCache;
  const EarthquakeFeed(this.items, this.updatedAt, this.fromCache);
}

/// AFAD'ın resmi deprem servisinden son depremleri çeker.
/// İnternet yoksa en son kaydedilen listeyi gösterir.
class AfadService {
  static const _endpoint =
      'https://servisnet.afad.gov.tr/apigateway/deprem/apiv2/event/filter';
  static const _cacheKey = 'afad_cache_json';
  static const _cacheTimeKey = 'afad_cache_time';

  String _fmt(DateTime d) => d.toIso8601String().substring(0, 19);

  Future<EarthquakeFeed> fetch(
      {double minMagnitude = 3.0, int days = 7}) async {
    final prefs = await SharedPreferences.getInstance();
    final end = DateTime.now().toUtc();
    final start = end.subtract(Duration(days: days));
    final uri = Uri.parse(_endpoint).replace(queryParameters: {
      'start': _fmt(start),
      'end': _fmt(end),
      'minmag': minMagnitude.toString(),
      'orderby': 'timedesc',
      'limit': '100',
    });
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final body = utf8.decode(res.bodyBytes);
        final items = _parse(body);
        await prefs.setString(_cacheKey, body);
        await prefs.setString(_cacheTimeKey, DateTime.now().toIso8601String());
        return EarthquakeFeed(items, DateTime.now(), false);
      }
    } catch (_) {
      // İnternet yok ya da servis yanıt vermedi -> önbellek.
    }
    final cached = prefs.getString(_cacheKey);
    final time = prefs.getString(_cacheTimeKey);
    if (cached == null) throw Exception('İnternet bağlantısı yok');
    return EarthquakeFeed(
      _parse(cached).where((e) => e.magnitude >= minMagnitude).toList(),
      time == null ? null : DateTime.parse(time),
      true,
    );
  }

  List<Earthquake> _parse(String body) => (jsonDecode(body) as List)
      .map((e) => Earthquake.fromAfad(e as Map<String, dynamic>))
      .toList();
}

/// Doğrulanmış resmi kaynaklar. Uygulama yalnızca bu kurumlara yönlendirir.
class OfficialSource {
  final String name;
  final String description;
  final String url;
  const OfficialSource(this.name, this.description, this.url);
}

const officialSources = [
  OfficialSource('AFAD', 'Afet ve Acil Durum Yönetimi Başkanlığı',
      'https://www.afad.gov.tr'),
  OfficialSource('AFAD Deprem', 'Resmi deprem listesi ve harita',
      'https://deprem.afad.gov.tr'),
  OfficialSource('AKUT', 'Arama Kurtarma Derneği', 'https://www.akut.org.tr'),
  OfficialSource('Kızılay', 'Türk Kızılay - yardım ve kan bağışı',
      'https://www.kizilay.org.tr'),
  OfficialSource('Kandilli', 'Boğaziçi Üni. Kandilli Rasathanesi',
      'http://www.koeri.boun.edu.tr/scripts/lst0.asp'),
];
