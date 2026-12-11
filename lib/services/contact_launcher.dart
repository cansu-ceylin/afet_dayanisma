import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// SMS, arama ve bağlantı açma işlemleri.
///
/// Not: Güvenlik nedeniyle iOS ve modern Android, uygulamaların kullanıcıya
/// sormadan arka planda SMS göndermesine izin vermez. Bu yüzden mesaj hazır
/// şekilde SMS uygulamasında açılır, kullanıcı tek dokunuşla "Gönder"e basar.
class ContactLauncher {
  static String _clean(String phone) =>
      phone.replaceAll(RegExp(r'[^0-9+]'), '');

  static Future<bool> sms(List<String> phones, String body) async {
    final to = phones.map(_clean).where((p) => p.isNotEmpty).join(',');
    final encoded = Uri.encodeComponent(body);
    final uri = defaultTargetPlatform == TargetPlatform.iOS
        ? Uri.parse('sms:/open?addresses=$to&body=$encoded')
        : Uri.parse('sms:$to?body=$encoded');
    return launchUrl(uri);
  }

  static Future<bool> call(String phone) =>
      launchUrl(Uri(scheme: 'tel', path: _clean(phone)));

  static Future<bool> openUrl(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}
