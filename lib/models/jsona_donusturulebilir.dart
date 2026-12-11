/// JSON'a çevrilip kaydedilebilen nesneler için ARAYÜZ.
///
/// Modeller (NeedRequest, Pledge, EmergencyContact, StatusMessage) bu sınıfı
/// `implements` eder; yani "bende toJson() metodu var" diye söz verir.
/// VeriDeposu da sadece bu sözü bilerek her modeli kaydedebilir.
abstract class JsonaDonusturulebilir {
  Map<String, dynamic> toJson();
}
