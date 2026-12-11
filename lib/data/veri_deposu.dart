import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/emergency_contact.dart';
import '../models/jsona_donusturulebilir.dart';
import '../models/need_request.dart';
import '../models/status_message.dart';

/// Uygulamanın verilerini nereye kaydettiğini belirleyen SOYUT (abstract) sınıf.
///
/// Bu sınıftan doğrudan nesne oluşturulamaz; yalnızca alt sınıfları
/// (`extends VeriDeposu`) kullanılır:
///  - [YerelVeriDeposu]: telefonun hafızası (SharedPreferences) — uygulamada
///  - [BellekVeriDeposu]: sadece RAM — testlerde
///  - İleride `FirebaseVeriDeposu`: sunucu — ekranlarda hiçbir şey değişmeden
///    eklenebilir. (Çok biçimlilik / polymorphism)
///
/// Alt sınıflar yalnızca en temel okuma/yazma işlemlerini yazar; listeleri
/// JSON'a çevirme gibi ORTAK kod bu sınıfta durur ve alt sınıflara MİRAS kalır.
abstract class VeriDeposu {
  // ------------------------------------------------------------------
  // Alt sınıfların doldurmak ZORUNDA olduğu (soyut) metotlar
  // ------------------------------------------------------------------

  /// Depoyu kullanıma hazırlar (dosya açmak, bağlantı kurmak gibi).
  Future<void> hazirla();

  String? metinOku(String anahtar);
  Future<void> metinYaz(String anahtar, String deger);

  bool? evetHayirOku(String anahtar);
  Future<void> evetHayirYaz(String anahtar, bool deger);

  double? sayiOku(String anahtar);
  Future<void> sayiYaz(String anahtar, double deger);

  // ------------------------------------------------------------------
  // Tüm alt sınıflara MİRAS kalan ortak metotlar
  // ------------------------------------------------------------------

  /// Kayıtlı bir listeyi okur; JSON'dan modele çevirir.
  /// Kayıt yoksa ya da bozuksa boş liste döner (uygulama çökmesin).
  List<T> listeOku<T>(
      String anahtar, T Function(Map<String, dynamic> json) donustur) {
    final ham = metinOku(anahtar);
    if (ham == null) return [];
    try {
      return (jsonDecode(ham) as List)
          .map((e) => donustur(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Bir listeyi JSON metnine çevirip kaydeder.
  Future<void> listeYaz(String anahtar, List<JsonaDonusturulebilir> liste) =>
      metinYaz(anahtar, jsonEncode(liste.map((e) => e.toJson()).toList()));

  // Uygulamaya özel kısayollar ------------------------------------------
  List<NeedRequest> ihtiyaclariOku() => listeOku('needs', NeedRequest.fromJson);
  Future<void> ihtiyaclariKaydet(List<NeedRequest> liste) =>
      listeYaz('needs', liste);

  List<EmergencyContact> kisileriOku() =>
      listeOku('contacts', EmergencyContact.fromJson);
  Future<void> kisileriKaydet(List<EmergencyContact> liste) =>
      listeYaz('contacts', liste);

  List<StatusMessage> durumlariOku() =>
      listeOku('statuses', StatusMessage.fromJson);
  Future<void> durumlariKaydet(List<StatusMessage> liste) =>
      listeYaz('statuses', liste);
}

/// Verileri telefonun kendi hafızasında (SharedPreferences) saklar.
/// Uygulama kapatılıp açılsa da veriler kalır. İnternet gerekmez.
class YerelVeriDeposu extends VeriDeposu {
  late SharedPreferences _prefs;

  @override
  Future<void> hazirla() async {
    _prefs = await SharedPreferences.getInstance();
  }

  @override
  String? metinOku(String anahtar) => _prefs.getString(anahtar);
  @override
  Future<void> metinYaz(String anahtar, String deger) =>
      _prefs.setString(anahtar, deger);

  @override
  bool? evetHayirOku(String anahtar) => _prefs.getBool(anahtar);
  @override
  Future<void> evetHayirYaz(String anahtar, bool deger) =>
      _prefs.setBool(anahtar, deger);

  @override
  double? sayiOku(String anahtar) => _prefs.getDouble(anahtar);
  @override
  Future<void> sayiYaz(String anahtar, double deger) =>
      _prefs.setDouble(anahtar, deger);
}

/// Verileri yalnızca bellekte (RAM) tutar; uygulama kapanınca silinir.
/// Testlerde kullanılır: hızlıdır ve gerçek kayıtlara dokunmaz.
class BellekVeriDeposu extends VeriDeposu {
  final Map<String, Object> _veriler = {};

  @override
  Future<void> hazirla() async {}

  @override
  String? metinOku(String anahtar) => _veriler[anahtar] as String?;
  @override
  Future<void> metinYaz(String anahtar, String deger) async =>
      _veriler[anahtar] = deger;

  @override
  bool? evetHayirOku(String anahtar) => _veriler[anahtar] as bool?;
  @override
  Future<void> evetHayirYaz(String anahtar, bool deger) async =>
      _veriler[anahtar] = deger;

  @override
  double? sayiOku(String anahtar) => _veriler[anahtar] as double?;
  @override
  Future<void> sayiYaz(String anahtar, double deger) async =>
      _veriler[anahtar] = deger;
}
