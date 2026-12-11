import 'dart:math';

import 'package:flutter/material.dart';

import '../utils/geo.dart';
import 'jsona_donusturulebilir.dart';

/// Bir bağışçının bir ihtiyaç için verdiği söz (taahhüt).
///
/// Akış: [pledged] (getireceğim) -> [delivered] (teslim ettim, onay bekliyor)
///       -> [confirmed] (talep sahibi teslim aldığını onayladı)
/// Bağışçı vazgeçerse [cancelled] olur ve miktar tekrar açığa çıkar.
enum PledgeStatus { pledged, delivered, confirmed, cancelled }

extension PledgeStatusInfo on PledgeStatus {
  String get label => switch (this) {
        PledgeStatus.pledged => 'Yolda / getirecek',
        PledgeStatus.delivered => 'Teslim edildi, onay bekliyor',
        PledgeStatus.confirmed => 'Teslim alındı ✓',
        PledgeStatus.cancelled => 'İptal edildi',
      };

  Color get color => switch (this) {
        PledgeStatus.pledged => const Color(0xFFF9A825),
        PledgeStatus.delivered => const Color(0xFF1565C0),
        PledgeStatus.confirmed => const Color(0xFF2E7D32),
        PledgeStatus.cancelled => Colors.grey,
      };
}

class Pledge implements JsonaDonusturulebilir {
  final String id;
  final String donorId;
  final String donorName;
  final String donorPhone;
  final int quantity;
  PledgeStatus status;
  final DateTime createdAt;
  DateTime? deliveredAt;

  /// Söz verip belirli süre içinde teslim etmeyen bağışçının miktarı
  /// başkalarını engellemesin diye süre dolunca söz geçersiz sayılır.
  static const expireAfter = Duration(hours: 6);

  Pledge({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.quantity,
    required this.createdAt,
    this.donorPhone = '',
    this.status = PledgeStatus.pledged,
    this.deliveredAt,
  });

  bool isExpired([DateTime? now]) =>
      status == PledgeStatus.pledged &&
      (now ?? DateTime.now()).difference(createdAt) > expireAfter;

  /// Kalan miktar hesabında sayılıyor mu?
  bool isActive([DateTime? now]) =>
      status != PledgeStatus.cancelled && !isExpired(now);

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'donorId': donorId,
        'donorName': donorName,
        'donorPhone': donorPhone,
        'quantity': quantity,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'deliveredAt': deliveredAt?.toIso8601String(),
      };

  factory Pledge.fromJson(Map<String, dynamic> j) => Pledge(
        id: j['id'] as String,
        donorId: j['donorId'] as String,
        donorName: j['donorName'] as String,
        donorPhone: (j['donorPhone'] ?? '') as String,
        quantity: j['quantity'] as int,
        status: PledgeStatus.values.byName(j['status'] as String),
        createdAt: DateTime.parse(j['createdAt'] as String),
        deliveredAt: j['deliveredAt'] == null
            ? null
            : DateTime.parse(j['deliveredAt'] as String),
      );
}

enum NeedStatus { open, partiallyPledged, fullyPledged, completed, closed }

extension NeedStatusInfo on NeedStatus {
  String get label => switch (this) {
        NeedStatus.open => 'Bağış bekliyor',
        NeedStatus.partiallyPledged => 'Kısmen karşılandı',
        NeedStatus.fullyPledged => 'Tamamı yolda',
        NeedStatus.completed => 'Teslim edildi ✓',
        NeedStatus.closed => 'Kapatıldı',
      };

  Color get color => switch (this) {
        NeedStatus.open => const Color(0xFFC62828),
        NeedStatus.partiallyPledged => const Color(0xFFEF6C00),
        NeedStatus.fullyPledged => const Color(0xFF1565C0),
        NeedStatus.completed => const Color(0xFF2E7D32),
        NeedStatus.closed => Colors.grey,
      };
}

const needCategories = <String, IconData>{
  'Battaniye': Icons.bed,
  'Su': Icons.water_drop,
  'Gıda': Icons.lunch_dining,
  'Bebek maması / bezi': Icons.child_friendly,
  'Hijyen malzemesi': Icons.soap,
  'İlaç / sağlık': Icons.medication,
  'Çadır': Icons.holiday_village,
  'Giysi': Icons.checkroom,
  'Isıtıcı': Icons.local_fire_department,
  'Powerbank / pil': Icons.battery_charging_full,
  'Diğer': Icons.inventory_2,
};

class NeedRequest implements JsonaDonusturulebilir {
  final String id;
  final String category;
  final String title;
  final String description;
  final int quantity;
  final String unit;
  final double lat;
  final double lng;
  final String address;
  final String createdBy;
  final String contactName;
  final String contactPhone;
  final DateTime createdAt;
  final bool isDemo;
  final List<Pledge> pledges;
  bool closed;

  NeedRequest({
    required this.id,
    required this.category,
    required this.title,
    required this.quantity,
    required this.lat,
    required this.lng,
    required this.address,
    required this.createdBy,
    required this.contactName,
    required this.createdAt,
    this.unit = 'adet',
    this.description = '',
    this.contactPhone = '',
    this.isDemo = false,
    this.closed = false,
    List<Pledge>? pledges,
  }) : pledges = pledges ?? [];

  GeoPoint get point => GeoPoint(lat, lng);
  IconData get icon => needCategories[category] ?? Icons.inventory_2;

  int _sum(bool Function(Pledge p) test) =>
      pledges.where(test).fold(0, (s, p) => s + p.quantity);

  /// Söz verilmiş (iptal edilmemiş, süresi dolmamış) toplam miktar.
  int get committedQty => _sum((p) => p.isActive());

  /// Talep sahibinin teslim aldığını onayladığı miktar.
  int get confirmedQty => _sum((p) => p.status == PledgeStatus.confirmed);

  /// Yolda olan / onay bekleyen miktar.
  int get inTransitQty => committedQty - confirmedQty;

  /// Hâlâ kimsenin üstlenmediği miktar. Yeni bağış en fazla bu kadar olabilir.
  int get remainingQty => closed ? 0 : max(0, quantity - committedQty);

  NeedStatus get status {
    if (confirmedQty >= quantity) return NeedStatus.completed;
    if (closed) return NeedStatus.closed;
    if (committedQty >= quantity) return NeedStatus.fullyPledged;
    if (committedQty > 0) return NeedStatus.partiallyPledged;
    return NeedStatus.open;
  }

  bool get acceptsDonations => remainingQty > 0;

  Pledge? _find(String pledgeId) {
    for (final p in pledges) {
      if (p.id == pledgeId) return p;
    }
    return null;
  }

  /// Yeni bağış sözü ekler. Hata varsa açıklamasını döndürür, yoksa null.
  /// Kalan miktardan fazlasına izin verilmez -> fazladan gönderim olmaz.
  String? addPledge(Pledge pledge) {
    if (pledge.donorId == createdBy) {
      return 'Kendi talebinize bağış yapamazsınız.';
    }
    if (closed || status == NeedStatus.completed) {
      return 'Bu ihtiyaç artık bağış kabul etmiyor.';
    }
    if (pledge.quantity <= 0) return 'Lütfen geçerli bir miktar girin.';
    if (pledge.quantity > remainingQty) {
      return remainingQty == 0
          ? 'Bu ihtiyacın tamamı başka bağışçılar tarafından üstlenildi.'
          : 'Bu ihtiyaç için en fazla $remainingQty $unit gönderebilirsiniz.';
    }
    pledges.add(pledge);
    return null;
  }

  /// Bağışçı "teslim ettim" der; talep sahibinin onayı beklenir.
  String? markDelivered(String pledgeId, String userId) {
    final p = _find(pledgeId);
    if (p == null) return 'Bağış bulunamadı.';
    if (p.donorId != userId) return 'Yalnızca bağışçı teslim bildirebilir.';
    if (p.status != PledgeStatus.pledged) return 'Bu bağış zaten bildirildi.';
    p.status = PledgeStatus.delivered;
    p.deliveredAt = DateTime.now();
    return null;
  }

  /// Talep sahibi ürünleri teslim aldığını onaylar.
  String? confirmDelivery(String pledgeId, String userId) {
    final p = _find(pledgeId);
    if (p == null) return 'Bağış bulunamadı.';
    if (userId != createdBy) return 'Yalnızca talep sahibi onaylayabilir.';
    if (p.status == PledgeStatus.cancelled) {
      return 'İptal edilen bağış onaylanamaz.';
    }
    if (p.status == PledgeStatus.confirmed) return 'Zaten onaylandı.';
    p.status = PledgeStatus.confirmed;
    p.deliveredAt ??= DateTime.now();
    return null;
  }

  /// Bağışçı vazgeçer; miktar tekrar diğer kullanıcılara açılır.
  String? cancelPledge(String pledgeId, String userId) {
    final p = _find(pledgeId);
    if (p == null) return 'Bağış bulunamadı.';
    if (p.donorId != userId) return 'Yalnızca bağışçı iptal edebilir.';
    if (p.status != PledgeStatus.pledged) {
      return 'Teslim edilmiş bağış iptal edilemez.';
    }
    p.status = PledgeStatus.cancelled;
    return null;
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'title': title,
        'description': description,
        'quantity': quantity,
        'unit': unit,
        'lat': lat,
        'lng': lng,
        'address': address,
        'createdBy': createdBy,
        'contactName': contactName,
        'contactPhone': contactPhone,
        'createdAt': createdAt.toIso8601String(),
        'isDemo': isDemo,
        'closed': closed,
        'pledges': pledges.map((p) => p.toJson()).toList(),
      };

  factory NeedRequest.fromJson(Map<String, dynamic> j) => NeedRequest(
        id: j['id'] as String,
        category: j['category'] as String,
        title: j['title'] as String,
        description: (j['description'] ?? '') as String,
        quantity: j['quantity'] as int,
        unit: (j['unit'] ?? 'adet') as String,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        address: (j['address'] ?? '') as String,
        createdBy: j['createdBy'] as String,
        contactName: (j['contactName'] ?? '') as String,
        contactPhone: (j['contactPhone'] ?? '') as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        isDemo: (j['isDemo'] ?? false) as bool,
        closed: (j['closed'] ?? false) as bool,
        pledges: (j['pledges'] as List? ?? [])
            .map((e) => Pledge.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
