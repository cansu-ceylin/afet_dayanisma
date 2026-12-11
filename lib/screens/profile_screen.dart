import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/status_message.dart';
import '../services/contact_launcher.dart';
import '../state/app_state.dart';
import '../widgets/contact_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final fmt = DateFormat('d MMM HH:mm', 'tr_TR');
    return Scaffold(
      appBar: AppBar(title: const Text('Kişiler')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(s.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(s.userPhone.isEmpty
                  ? 'Adını ve telefonunu ekle (mesajlarda görünür)'
                  : s.userPhone),
              trailing: const Icon(Icons.edit),
              onTap: () => _editProfile(context),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            const Expanded(
              child: Text('Acil durum kişileri',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            FilledButton.tonalIcon(
              onPressed: () => showAddContactDialog(context),
              icon: const Icon(Icons.person_add),
              label: const Text('Ekle'),
            ),
          ]),
          const SizedBox(height: 4),
          const Text(
              'Afet anında "Güvendeyim / Yaralıyım / Enkaz altındayım" mesajın bu kişilere gider.'),
          const SizedBox(height: 8),
          if (s.contacts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                  'Henüz kişi eklemedin. Ailenden en az 2 kişi eklemen önerilir.',
                  textAlign: TextAlign.center),
            ),
          for (final c in s.contacts)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                    child:
                        Text(c.name.isEmpty ? '?' : c.name[0].toUpperCase())),
                title: Text(c.name),
                subtitle: Text([c.phone, if (c.relation.isNotEmpty) c.relation]
                    .join(' • ')),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: const Icon(Icons.call),
                      onPressed: () => ContactLauncher.call(c.phone)),
                  IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => s.removeContact(c.id)),
                ]),
              ),
            ),
          const SizedBox(height: 20),
          const Text('Gönderdiğim durum mesajları',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (s.sentStatuses.isEmpty)
            const Text('Henüz durum mesajı göndermedin.'),
          for (final m in s.sentStatuses)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(m.status.icon, color: m.status.color),
              title: Text(m.status.label),
              subtitle: Text([
                fmt.format(m.sentAt),
                if (m.viaSms) 'SMS',
                if (m.viaApp) 'Uygulama içi',
                if (m.note.isNotEmpty) m.note,
              ].join(' • ')),
            ),
        ],
      ),
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final s = context.read<AppState>();
    final name = TextEditingController(text: s.userName);
    final phone = TextEditingController(text: s.userPhone);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bilgilerim'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Ad Soyad')),
          const SizedBox(height: 12),
          TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefon')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Kaydet')),
        ],
      ),
    );
    if (ok == true) await s.setProfile(name.text, phone.text);
  }
}
