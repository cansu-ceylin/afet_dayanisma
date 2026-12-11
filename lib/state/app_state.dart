import 'package:flutter/foundation.dart';

import '../data/veri_deposu.dart';
import '../models/emergency_contact.dart';
import '../models/need_request.dart';
import '../models/status_message.dart';
import '../services/location_service.dart';
import '../utils/geo.dart';

/// Uygulamanın tüm durumunu tutan sınıf (Provider ile ekranlara dağıtılır).
///
/// Veriler bir [VeriDeposu] üzerinden okunup yazılır. Varsayılan olarak
/// telefonun hafızası ([YerelVeriDeposu]) kullanılır; testlerde
/// [BellekVeriDeposu] verilir. Sunucu eklendiğinde yalnızca yeni bir
/// `FirebaseVeriDeposu` yazılıp buraya verilir; ekranlar değişmez.
class AppState extends ChangeNotifier {
  AppState({VeriDeposu? depo}) : _depo = depo ?? YerelVeriDeposu();

  final VeriDeposu _depo;
  final _location = LocationService();

  String userId = '';
  String userName = '';
  String userPhone = '';
  List<EmergencyContact> contacts = [];
  List<StatusMessage> sentStatuses = [];
  List<NeedRequest> needs = [];
  bool disasterMode = false;

  /// İlk açılış kurulumu (ad, telefon, acil kişiler) tamamlandı mı?
  bool onboardingDone = false;
  static const double maxRadiusKm = 25;
  double radiusKm = 10;

  GeoPoint? myLocation;
  bool locationIsReal = false;
  bool locating = false;

  // ---------------------------------------------------------------- yükleme
  Future<void> load() async {
    await _depo.hazirla();
    userId = _depo.metinOku('userId') ?? '';
    if (userId.isEmpty) {
      userId = 'u${newId()}';
      await _depo.metinYaz('userId', userId);
    }
    userName = _depo.metinOku('userName') ?? '';
    userPhone = _depo.metinOku('userPhone') ?? '';
    disasterMode = _depo.evetHayirOku('disasterMode') ?? false;
    onboardingDone = _depo.evetHayirOku('onboardingDone') ?? false;
    // En fazla 25 km: yardım uzağa değil, gerçekten yakındakilere gitsin.
    radiusKm = (_depo.sayiOku('radiusKm') ?? 10).clamp(2, maxRadiusKm);
    contacts = _depo.kisileriOku();
    sentStatuses = _depo.durumlariOku();
    needs = _depo.ihtiyaclariOku();
    final lat = _depo.sayiOku('lastLat');
    final lng = _depo.sayiOku('lastLng');
    if (lat != null && lng != null) myLocation = GeoPoint(lat, lng);
  }

  Future<void> _saveNeeds() => _depo.ihtiyaclariKaydet(needs);

  // ------------------------------------------------------------------ konum
  Future<void> refreshLocation() async {
    locating = true;
    notifyListeners();
    final r = await _location.current(lowPower: disasterMode);
    // Gerçek konum alınamadıysa ve daha önce kaydedilmiş konum varsa onu koru.
    if (r.isReal || myLocation == null) {
      myLocation = r.point;
      locationIsReal = r.isReal;
    }
    await _depo.sayiYaz('lastLat', myLocation!.lat);
    await _depo.sayiYaz('lastLng', myLocation!.lng);
    locating = false;
    if (!(_depo.evetHayirOku('demoSeeded') ?? false)) {
      await _seedDemoNeeds();
    } else if (locationIsReal && !(_depo.evetHayirOku('demoAtReal') ?? true)) {
      // Örnek veriler varsayılan konuma yerleştirilmişti; gerçek konum
      // gelince (kullanıcı henüz örneklere dokunmadıysa) çevresine taşı.
      final touched = needs
          .any((n) => n.isDemo && n.pledges.any((p) => p.donorId == userId));
      if (!touched) {
        needs.removeWhere((n) => n.isDemo);
        await _seedDemoNeeds();
      }
    }
    notifyListeners();
  }

  double? distanceTo(NeedRequest n) =>
      myLocation == null ? null : distanceKm(myLocation!, n.point);

  // ------------------------------------------------------------------ profil
  Future<void> setProfile(String name, String phone) async {
    userName = name.trim();
    userPhone = phone.trim();
    await _depo.metinYaz('userName', userName);
    await _depo.metinYaz('userPhone', userPhone);
    notifyListeners();
  }

  String get displayName => userName.isEmpty ? 'İsimsiz kullanıcı' : userName;

  Future<void> addContact(String name, String phone, String relation) async {
    contacts.add(EmergencyContact(
        id: newId(),
        name: name.trim(),
        phone: phone.trim(),
        relation: relation.trim()));
    await _depo.kisileriKaydet(contacts);
    notifyListeners();
  }

  Future<void> removeContact(String id) async {
    contacts.removeWhere((c) => c.id == id);
    await _depo.kisileriKaydet(contacts);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboardingDone = true;
    await _depo.evetHayirYaz('onboardingDone', true);
    notifyListeners();
  }

  // --------------------------------------------------------------- afet modu
  Future<void> setDisasterMode(bool on) async {
    disasterMode = on;
    await _depo.evetHayirYaz('disasterMode', on);
    notifyListeners();
  }

  // ---------------------------------------------------------- durum mesajı
  String buildStatusText(SafetyStatus s, String note, bool withLocation) {
    final b = StringBuffer('[Afet Dayanışma] ${s.messageText}');
    if (userName.isNotEmpty) b.write('\n- $userName');
    if (note.trim().isNotEmpty) b.write('\nNot: ${note.trim()}');
    if (withLocation && myLocation != null) {
      b.write('\nKonumum: ${myLocation!.mapsUrl}');
    }
    return b.toString();
  }

  Future<void> recordStatus(StatusMessage m) async {
    sentStatuses.insert(0, m);
    if (sentStatuses.length > 50) sentStatuses.removeLast();
    await _depo.durumlariKaydet(sentStatuses);
    if (m.status.isCritical && !disasterMode) await setDisasterMode(true);
    notifyListeners();
  }

  // -------------------------------------------------------------- ihtiyaçlar
  Future<void> setRadius(double km) async {
    radiusKm = km.clamp(2, maxRadiusKm);
    await _depo.sayiYaz('radiusKm', radiusKm);
    notifyListeners();
  }

  NeedRequest? needById(String id) {
    for (final n in needs) {
      if (n.id == id) return n;
    }
    return null;
  }

  /// Seçili yarıçap içindeki, başkalarına ait ihtiyaçlar (yakından uzağa).
  /// Bağış kabul edenler üstte, tamamlananlar altta listelenir.
  List<NeedRequest> get nearbyNeeds {
    final list = needs.where((n) {
      if (n.createdBy == userId) return false;
      final d = distanceTo(n);
      return d == null || d <= radiusKm;
    }).toList();
    list.sort((a, b) {
      final open = (b.acceptsDonations ? 1 : 0) - (a.acceptsDonations ? 1 : 0);
      if (open != 0) return open;
      return (distanceTo(a) ?? 0).compareTo(distanceTo(b) ?? 0);
    });
    return list;
  }

  int get openNearbyCount =>
      nearbyNeeds.where((n) => n.acceptsDonations).length;

  List<NeedRequest> get myNeeds =>
      needs.where((n) => n.createdBy == userId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// Kullanıcının bağış yaptığı ihtiyaçlar.
  List<NeedRequest> get myDonationNeeds =>
      needs.where((n) => n.pledges.any((p) => p.donorId == userId)).toList();

  /// Talep sahibinin onaylaması gereken teslimat sayısı.
  int get pendingConfirmations => myNeeds.fold(
      0,
      (s, n) =>
          s +
          n.pledges.where((p) => p.status == PledgeStatus.delivered).length);

  Future<void> addNeed({
    required String category,
    required String title,
    required int quantity,
    required String unit,
    required String description,
    required String address,
    required String contactPhone,
  }) async {
    final loc = myLocation ?? LocationService.fallback;
    needs.add(NeedRequest(
      id: newId(),
      category: category,
      title: title,
      quantity: quantity,
      unit: unit,
      description: description,
      address: address,
      lat: loc.lat,
      lng: loc.lng,
      createdBy: userId,
      contactName: displayName,
      contactPhone: contactPhone,
      createdAt: DateTime.now(),
    ));
    await _saveNeeds();
    notifyListeners();
  }

  Future<String?> _mutate(
      String needId, String? Function(NeedRequest n) f) async {
    final n = needById(needId);
    if (n == null) return 'İhtiyaç bulunamadı.';
    final err = f(n);
    if (err == null) {
      await _saveNeeds();
      notifyListeners();
    }
    return err;
  }

  Future<String?> pledge(String needId, int qty) => _mutate(
      needId,
      (n) => n.addPledge(Pledge(
            id: newId(),
            donorId: userId,
            donorName: displayName,
            donorPhone: userPhone,
            quantity: qty,
            createdAt: DateTime.now(),
          )));

  Future<String?> markDelivered(String needId, String pledgeId) =>
      _mutate(needId, (n) => n.markDelivered(pledgeId, userId));

  Future<String?> confirmDelivery(String needId, String pledgeId) =>
      _mutate(needId, (n) => n.confirmDelivery(pledgeId, userId));

  Future<String?> cancelPledge(String needId, String pledgeId) =>
      _mutate(needId, (n) => n.cancelPledge(pledgeId, userId));

  Future<String?> closeNeed(String needId) => _mutate(needId, (n) {
        if (n.createdBy != userId) return 'Yalnızca talep sahibi kapatabilir.';
        n.closed = true;
        return null;
      });

  // ------------------------------------------------------------- örnek veri
  /// Uygulamayı tek cihazda deneyebilmek için kullanıcının çevresine
  /// birkaç örnek ihtiyaç ekler (sunucu bağlanınca kaldırılabilir).
  Future<void> _seedDemoNeeds() async {
    final c = myLocation ?? LocationService.fallback;
    final now = DateTime.now();
    NeedRequest demo(String id, String cat, String title, int qty, String unit,
            double n, double e, String addr, String who, String desc,
            [List<Pledge>? pledges]) =>
        NeedRequest(
          id: 'demo_$id',
          category: cat,
          title: title,
          quantity: qty,
          unit: unit,
          lat: c.offsetKm(n, e).lat,
          lng: c.offsetKm(n, e).lng,
          address: addr,
          createdBy: 'demo_user_$id',
          contactName: who,
          contactPhone: '',
          description: desc,
          createdAt: now.subtract(Duration(hours: qty % 5 + 1)),
          isDemo: true,
          pledges: pledges,
        );

    needs.addAll([
      demo(
          '1',
          'Battaniye',
          'Battaniye',
          10,
          'adet',
          0.8,
          0.6,
          'Cumhuriyet Mah. Okul bahçesi çadır alanı',
          'Mahalle muhtarlığı',
          'Gece soğuk, çadırlarda kalan aileler için.', [
        Pledge(
            id: 'dp1',
            donorId: 'demo_d1',
            donorName: 'Ayşe K.',
            quantity: 3,
            status: PledgeStatus.confirmed,
            createdAt: now.subtract(const Duration(hours: 2))),
        Pledge(
            id: 'dp2',
            donorId: 'demo_d2',
            donorName: 'Mehmet T.',
            quantity: 2,
            createdAt: now.subtract(const Duration(minutes: 40))),
      ]),
      demo(
          '2',
          'Su',
          'İçme suyu (5 L)',
          40,
          'bidon',
          -2.1,
          1.5,
          'Spor salonu toplanma alanı',
          'Gönüllü ekip',
          'Toplanma alanında yaklaşık 60 kişi var.'),
      demo('3', 'Bebek maması / bezi', 'Bebek bezi (4 numara)', 15, 'paket',
          3.4, -2.2, 'Cami avlusu', 'Fatma Y.', '', [
        Pledge(
            id: 'dp3',
            donorId: 'demo_d3',
            donorName: 'Can B.',
            quantity: 15,
            status: PledgeStatus.delivered,
            createdAt: now.subtract(const Duration(hours: 3))),
      ]),
      demo('4', 'Powerbank / pil', 'Powerbank', 6, 'adet', -5.5, -4.0,
          'Sağlık ocağı önü', 'Sağlık ekibi', 'Telsiz ve el fenerleri için.'),
      demo('5', 'Çadır', 'Aile çadırı', 3, 'adet', 9.0, 7.5, 'Köy meydanı',
          'Köy muhtarı', 'Hasarlı evlerden çıkan 3 aile.'),
    ]);
    await _depo.evetHayirYaz('demoSeeded', true);
    await _depo.evetHayirYaz('demoAtReal', locationIsReal);
    await _saveNeeds();
  }
}
