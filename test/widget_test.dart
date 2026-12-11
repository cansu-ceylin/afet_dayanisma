import 'package:afet_dayanisma/models/need_request.dart';
import 'package:afet_dayanisma/utils/geo.dart';
import 'package:flutter_test/flutter_test.dart';

NeedRequest _need({int qty = 10}) => NeedRequest(
      id: 'n1',
      category: 'Battaniye',
      title: 'Battaniye',
      quantity: qty,
      lat: 39.9,
      lng: 32.8,
      address: 'Test',
      createdBy: 'owner',
      contactName: 'Muhtar',
      createdAt: DateTime.now(),
    );

Pledge _p(String id, String donor, int q, {DateTime? at}) => Pledge(
    id: id,
    donorId: donor,
    donorName: donor,
    quantity: q,
    createdAt: at ?? DateTime.now());

void main() {
  group('İhtiyaç eşleştirme', () {
    test('10 battaniye ihtiyacına fazladan bağış yapılamaz', () {
      final n = _need();
      expect(n.addPledge(_p('a', 'ali', 6)), isNull);
      expect(n.remainingQty, 4);
      expect(n.addPledge(_p('b', 'ayse', 5)), isNotNull); // 5 > 4 reddedilir
      expect(n.addPledge(_p('c', 'ayse', 4)), isNull);
      expect(n.remainingQty, 0);
      expect(n.status, NeedStatus.fullyPledged);
      expect(n.addPledge(_p('d', 'can', 1)), isNotNull);
    });

    test('iptal edilen bağış miktarı tekrar açılır', () {
      final n = _need();
      n.addPledge(_p('a', 'ali', 10));
      expect(n.cancelPledge('a', 'ali'), isNull);
      expect(n.remainingQty, 10);
      expect(n.status, NeedStatus.open);
    });

    test('süresi dolan söz başkasını engellemez', () {
      final n = _need();
      n.addPledge(_p('a', 'ali', 10,
          at: DateTime.now().subtract(const Duration(hours: 7))));
      expect(n.remainingQty, 10);
    });

    test('6 saat dolmadan söz geçerli kalır', () {
      final n = _need();
      n.addPledge(_p('a', 'ali', 10,
          at: DateTime.now().subtract(const Duration(hours: 5))));
      expect(n.remainingQty, 0);
    });

    test('teslim akışı: söz -> teslim ettim -> talep sahibi onayı', () {
      final n = _need(qty: 3);
      n.addPledge(_p('a', 'ali', 3));
      expect(n.confirmDelivery('a', 'ali'), isNotNull); // bağışçı onaylayamaz
      expect(n.markDelivered('a', 'ali'), isNull);
      expect(n.status, NeedStatus.fullyPledged);
      expect(
          n.cancelPledge('a', 'ali'), isNotNull); // teslimden sonra iptal yok
      expect(n.confirmDelivery('a', 'owner'), isNull);
      expect(n.status, NeedStatus.completed);
      expect(n.confirmedQty, 3);
    });

    test('kişi kendi talebine bağış yapamaz', () {
      final n = _need();
      expect(n.addPledge(_p('a', 'owner', 1)), isNotNull);
    });

    test('JSON kaydet/yükle', () {
      final n = _need();
      n.addPledge(_p('a', 'ali', 2));
      final copy = NeedRequest.fromJson(n.toJson());
      expect(copy.committedQty, 2);
      expect(copy.remainingQty, 8);
    });
  });

  test('mesafe hesabı (Ankara - İstanbul ~350 km)', () {
    final d = distanceKm(
        const GeoPoint(39.9208, 32.8541), const GeoPoint(41.0082, 28.9784));
    expect(d, closeTo(350, 15));
  });
}
