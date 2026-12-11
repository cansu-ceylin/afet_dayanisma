import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Enkaz altında sesini duyurabilmek için yüksek frekanslı düdük sesi.
/// Ses: 3 kısa ötüş + kısa sessizlik (uluslararası yardım çağrısı), döngüde.
///
/// Ekran kilitlense de çalmaya devam eder:
///  - iOS: Info.plist'te "UIBackgroundModes: audio" + playback kategorisi
///    (sessiz moddayken de çalar).
///  - Android: stayAwake ile işlemci uykuya geçip sesi kesmez (WAKE_LOCK izni).
class WhistleService {
  WhistleService() {
    if (kDebugMode) {
      _player.onPlayerStateChanged
          .listen((s) => debugPrint('[Düdük] durum: ${s.name}'));
    }
  }

  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;

  bool get isPlaying => _playing;

  Future<void> start() async {
    await _player.setAudioContext(AudioContext(
      android: const AudioContextAndroid(
        usageType: AndroidUsageType.alarm,
        contentType: AndroidContentType.sonification,
        audioFocus: AndroidAudioFocus.gain,
        stayAwake: true,
      ),
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
      ),
    ));
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(1.0);
    await _player.play(AssetSource('sounds/whistle.wav'));
    _playing = true;
  }

  Future<void> stop() async {
    await _player.stop();
    _playing = false;
  }

  Future<void> dispose() => _player.dispose();
}
