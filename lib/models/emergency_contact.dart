import 'jsona_donusturulebilir.dart';

class EmergencyContact implements JsonaDonusturulebilir {
  final String id;
  final String name;
  final String phone;
  final String relation;

  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.relation = '',
  });

  @override
  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'phone': phone, 'relation': relation};

  factory EmergencyContact.fromJson(Map<String, dynamic> j) => EmergencyContact(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        relation: (j['relation'] ?? '') as String,
      );
}
