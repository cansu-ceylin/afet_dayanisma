import 'package:afet_dayanisma/data/veri_deposu.dart';
import 'package:afet_dayanisma/models/emergency_contact.dart';
import 'package:afet_dayanisma/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('VeriDeposu (soyut sınıf + kalıtım)', () {
    test('iki alt sınıf da aynı ortak (miras) metotlarla çalışır', () async {
      SharedPreferences.setMockInitialValues({});
      // Çok biçimlilik: değişkenin tipi VeriDeposu, nesneler farklı alt sınıf.
      final List<VeriDeposu> depolar = [BellekVeriDeposu(), YerelVeriDeposu()];
      for (final depo in depolar) {
        await depo.hazirla();
        await depo.kisileriKaydet([
          const EmergencyContact(id: '1', name: 'Anne', phone: '05550000000'),
        ]);
        expect(depo.kisileriOku().single.name, 'Anne',
            reason: depo.runtimeType.toString());
      }
    });

    test('bozuk kayıt uygulamayı çökertmez, boş liste döner', () async {
      final depo = BellekVeriDeposu();
      await depo.metinYaz('needs', 'bu bir json değil');
      expect(depo.ihtiyaclariOku(), isEmpty);
    });

    test('eski sürümün kayıtları yeni yapıyla aynen okunur', () async {
      // Telefondaki mevcut verilerin anahtar ve biçimi değişmedi.
      SharedPreferences.setMockInitialValues({
        'userName': 'Elif',
        'contacts': '[{"id":"1","name":"Anne","phone":"0555","relation":""}]',
        'radiusKm': 5.0,
        'onboardingDone': true,
      });
      final s = AppState();
      await s.load();
      expect(s.userName, 'Elif');
      expect(s.contacts.single.name, 'Anne');
      expect(s.radiusKm, 5.0);
      expect(s.onboardingDone, isTrue);
    });
  });

  test('AppState verileri depoya yazar, yeniden açılınca geri okur', () async {
    final depo = BellekVeriDeposu();

    final ilk = AppState(depo: depo);
    await ilk.load();
    await ilk.setProfile('Elif', '0555');
    await ilk.addContact('Anne', '05550000000', 'Anne');
    await ilk.addNeed(
      category: 'Battaniye',
      title: 'Battaniye',
      quantity: 10,
      unit: 'adet',
      description: '',
      address: 'Okul bahçesi',
      contactPhone: '',
    );

    // Uygulama kapatılıp açılmış gibi: aynı depoyla yeni bir AppState.
    final ikinci = AppState(depo: depo);
    await ikinci.load();
    expect(ikinci.userId, ilk.userId);
    expect(ikinci.userName, 'Elif');
    expect(ikinci.contacts.single.phone, '05550000000');
    expect(ikinci.myNeeds.single.quantity, 10);
  });
}
