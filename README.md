# Afet Dayanışma

Afet anında ve sonrasında insanların birbirine yardım etmesini sağlayan Flutter uygulaması.

## Özellikler

| Sekme | Ne yapar? |
|---|---|
| **Acil** | Düdük sesi (3 kısa ötüş, döngüde) · "Güvendeyim / Yaralıyım / Enkaz altındayım / Yardıma ihtiyacım var" mesajını konumla birlikte acil kişilere SMS ve uygulama içi gönderme · 112 butonu · Afet modu |
| **İhtiyaçlar** | Yakındaki ihtiyaçları mesafeye göre listeler (2–25 km) · İhtiyaç bildirme · Bağış sözü → teslim → onay takibi |
| **İlk Yardım** | 13 konu, **internetsiz** çalışır, arama özelliği var |
| **Duyurular** | AFAD resmi deprem servisi (son 7 gün, internetsizken son kayıt) · AFAD, AKUT, Kızılay, Kandilli bağlantıları |
| **Kişiler** | Kullanıcı bilgisi, acil durum kişileri, gönderilen durum geçmişi |

### Fazla/eksik gönderimi önleyen kurallar (`lib/models/need_request.dart`)
- Bir ihtiyaca **en fazla eksik kalan miktar kadar** bağış sözü verilebilir. 10 battaniye isteniyorsa ve 7'si üstlenildiyse, yeni gelen kişi en fazla 3 seçebilir.
- Tamamı üstlenilen ihtiyaç "Tamamı yolda" olur ve bağış butonu kaybolur. Böylece kimse fazladan göndermez.
- Bağışçı vazgeçerse ya da **6 saat** içinde teslim etmezse söz düşer ve miktar tekrar diğer gönüllülere açılır. Böylece ihtiyaç eksik kalmaz.
- Teslim iki aşamalıdır: bağışçı **"Teslim ettim"** der, talep sahibi **"Teslim aldım"** ile onaylar. Onaylanan miktar yeşil çubukta görünür. Hepsi onaylanınca durum **"Teslim edildi ✓"** olur.

### Afet modu
Telefonun sistem pil tasarrufu modunu bir uygulamanın kendi başına açması Android ve iOS'ta yasaktır. Bu yüzden uygulama:
1. Kendi içinde tam siyah temaya geçer (OLED ekranlarda pil tasarrufu sağlar), animasyonları kapatır ve düşük güçlü konum kullanır.
2. Pil yüzdesini gösterir ve tek dokunuşla sistemin pil tasarrufu ekranını açar (Android). iOS'ta ise talimat gösterir.
3. "Yaralıyım" ya da "Enkaz altındayım" gönderildiğinde afet modu **otomatik açılır**.

### SMS
Güvenlik nedeniyle telefonlar, uygulamaların kullanıcıya sormadan arka planda SMS göndermesine izin vermez. Bu yüzden mesaj; alıcılar, metin ve konum linki hazır şekilde SMS uygulamasında açılır. Kullanıcının yalnızca "Gönder"e basması yeterlidir.

## Çalıştırma

```bash
flutter pub get
flutter run
```
Android için Android Studio'yu (SDK ile birlikte), iOS için Xcode'u kurman gerekir. `flutter doctor` komutu neyin eksik olduğunu gösterir.

Testler (bağış kuralları ve mesafe hesabı):
```bash
flutter test
```

## Klasör yapısı
```
lib/
  main.dart              Uygulama girişi, tema, Türkçe dil
  theme.dart             Normal tema + afet modu (siyah) tema
  state/app_state.dart   Tüm veriler (Provider / ChangeNotifier)
  models/                NeedRequest + Pledge (bağış kuralları), StatusMessage, EmergencyContact
  services/              Konum, SMS/arama, düdük, pil, AFAD
  data/first_aid_data.dart  Çevrimdışı ilk yardım içeriği
  data/veri_deposu.dart     abstract VeriDeposu + YerelVeriDeposu / BellekVeriDeposu (kalıtım)
  screens/               5 sekme + ihtiyaç detay/oluşturma ekranları
  widgets/               İhtiyaç kartı ve ilerleme çubuğu
assets/sounds/whistle.wav   Düdük sesi
```

## Bilinen sınırlar ve sonraki adım: sunucu
Şu an tüm veriler **cihazda** (SharedPreferences) tutuluyor ve uygulamayı tek cihazda deneyebilmek için çevrene 5 **örnek ihtiyaç** ekleniyor. Bunlar "Örnek veri" etiketiyle gösterilir.

Gerçek kullanımda ihtiyaçların, bağışların ve uygulama içi mesajların tüm kullanıcılar arasında paylaşılması gerekir. Bunun için önerilen yol **Firebase**:
1. `flutterfire configure` komutuyla projeyi Firebase'e bağla.
2. `cloud_firestore` ekle. `VeriDeposu` sınıfından türeyen bir `FirebaseVeriDeposu` yaz ve `AppState(depo: FirebaseVeriDeposu())` olarak ver. Bağış eklerken **transaction** kullan; böylece iki kişi aynı anda son 3 battaniyeyi alamaz.
3. `firebase_messaging` ile yakındaki kullanıcılara push bildirim gönder (örneğin konuma göre geohash ile).
4. `firebase_auth` (telefon numarası ile giriş) ekle. Böylece acil kişiler uygulama içinden birbirinin durumunu görebilir.

Ekranlar `AppState` üzerinden çalıştığı için bu değişiklikte arayüz kodunun değişmesi gerekmez.

> İlk yardım rehberi bilgilendirme amaçlıdır; profesyonel tıbbi yardımın yerini tutmaz.
