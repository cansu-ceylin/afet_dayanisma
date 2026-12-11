import 'package:flutter/foundation.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:battery_plus/battery_plus.dart';

/// Pil bilgisi ve sistem pil tasarrufu ayarı.
///
/// Not: Android ve iOS, bir uygulamanın sistemin pil tasarruf modunu kendi
/// başına açmasına izin vermez. Bu yüzden uygulama:
///  1) Kendi içinde "Afet modu"na geçer (siyah ekran, animasyon yok,
///     düşük doğruluklu konum, otomatik yenileme kapalı),
///  2) Kullanıcıyı tek dokunuşla sistemin pil tasarrufu ekranına götürür.
class BatteryService {
  final Battery _battery = Battery();

  Future<int?> level() async {
    try {
      return await _battery.batteryLevel;
    } catch (_) {
      return null;
    }
  }

  Future<bool> isSystemSaverOn() async {
    try {
      return await _battery.isInBatterySaveMode;
    } catch (_) {
      return false;
    }
  }

  /// Android'de pil tasarrufu ayarını açar. iOS'ta false döner (talimat gösterilir).
  Future<bool> openSystemSaverSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      await const AndroidIntent(
        action: 'android.settings.BATTERY_SAVER_SETTINGS',
      ).launch();
      return true;
    } catch (_) {
      try {
        await const AndroidIntent(
          action: 'android.intent.action.POWER_USAGE_SUMMARY',
        ).launch();
        return true;
      } catch (_) {
        return false;
      }
    }
  }
}
