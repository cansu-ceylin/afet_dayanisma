import 'package:flutter/material.dart';
import 'jsona_donusturulebilir.dart';

/// Afet anında kullanıcının bildirebileceği durumlar.
enum SafetyStatus { safe, injured, trapped, needHelp }

extension SafetyStatusInfo on SafetyStatus {
  String get label => switch (this) {
        SafetyStatus.safe => 'Güvendeyim',
        SafetyStatus.injured => 'Yaralıyım',
        SafetyStatus.trapped => 'Enkaz altındayım',
        SafetyStatus.needHelp => 'Yardıma ihtiyacım var',
      };

  String get messageText => switch (this) {
        SafetyStatus.safe => 'GÜVENDEYİM. Bir sorunum yok, merak etmeyin.',
        SafetyStatus.injured =>
          'YARALIYIM! Tıbbi yardıma ihtiyacım var. Lütfen 112\'ye haber verin.',
        SafetyStatus.trapped =>
          'ENKAZ ALTINDAYIM! Lütfen AFAD / 112\'ye konumumu bildirin.',
        SafetyStatus.needHelp =>
          'YARDIMA İHTİYACIM VAR. Lütfen benimle iletişime geçin.',
      };

  Color get color => switch (this) {
        SafetyStatus.safe => const Color(0xFF2E7D32),
        SafetyStatus.injured => const Color(0xFFEF6C00),
        SafetyStatus.trapped => const Color(0xFFC62828),
        SafetyStatus.needHelp => const Color(0xFF6A1B9A),
      };

  IconData get icon => switch (this) {
        SafetyStatus.safe => Icons.verified_user,
        SafetyStatus.injured => Icons.personal_injury,
        SafetyStatus.trapped => Icons.foundation,
        SafetyStatus.needHelp => Icons.front_hand,
      };

  /// Kritik durumlarda afet modu otomatik açılır.
  bool get isCritical =>
      this == SafetyStatus.trapped || this == SafetyStatus.injured;
}

class StatusMessage implements JsonaDonusturulebilir {
  final String id;
  final SafetyStatus status;
  final String note;
  final double? lat;
  final double? lng;
  final DateTime sentAt;
  final List<String> recipients;
  final bool viaSms;
  final bool viaApp;

  const StatusMessage({
    required this.id,
    required this.status,
    required this.note,
    required this.sentAt,
    required this.recipients,
    this.lat,
    this.lng,
    this.viaSms = false,
    this.viaApp = false,
  });

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status.name,
        'note': note,
        'lat': lat,
        'lng': lng,
        'sentAt': sentAt.toIso8601String(),
        'recipients': recipients,
        'viaSms': viaSms,
        'viaApp': viaApp,
      };

  factory StatusMessage.fromJson(Map<String, dynamic> j) => StatusMessage(
        id: j['id'] as String,
        status: SafetyStatus.values.byName(j['status'] as String),
        note: (j['note'] ?? '') as String,
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        sentAt: DateTime.parse(j['sentAt'] as String),
        recipients: List<String>.from(j['recipients'] as List),
        viaSms: (j['viaSms'] ?? false) as bool,
        viaApp: (j['viaApp'] ?? false) as bool,
      );
}
