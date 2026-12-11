import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

/// Acil durum kişisi ekleme penceresi.
/// Hem "Kişiler" sekmesinde hem ilk açılış kurulumunda kullanılır.
Future<void> showAddContactDialog(BuildContext context) async {
  final s = context.read<AppState>();
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final relation = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Acil durum kişisi'),
      content: Form(
        key: form,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Ad'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Ad gerekli' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
                labelText: 'Telefon', hintText: '05xx xxx xx xx'),
            validator: (v) =>
                (v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 10
                    ? 'Geçerli numara gir'
                    : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: relation,
            decoration: const InputDecoration(
                labelText: 'Yakınlık (isteğe bağlı)',
                hintText: 'Anne, kardeş...'),
          ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Vazgeç')),
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(ctx, true);
          },
          child: const Text('Ekle'),
        ),
      ],
    ),
  );
  if (ok == true) await s.addContact(name.text, phone.text, relation.text);
}
