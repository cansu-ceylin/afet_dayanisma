import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/need_request.dart';
import '../state/app_state.dart';

class CreateNeedScreen extends StatefulWidget {
  const CreateNeedScreen({super.key});

  @override
  State<CreateNeedScreen> createState() => _CreateNeedScreenState();
}

class _CreateNeedScreenState extends State<CreateNeedScreen> {
  final _form = GlobalKey<FormState>();
  String _category = needCategories.keys.first;
  String _unit = 'adet';
  final _title = TextEditingController(text: needCategories.keys.first);
  final _qty = TextEditingController();
  final _desc = TextEditingController();
  final _address = TextEditingController();
  late final TextEditingController _phone;
  bool _saving = false;

  static const units = [
    'adet',
    'paket',
    'koli',
    'bidon',
    'litre',
    'kg',
    'kişilik'
  ];

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController(text: context.read<AppState>().userPhone);
  }

  @override
  void dispose() {
    for (final c in [_title, _qty, _desc, _address, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final s = context.read<AppState>();
    await s.refreshLocation();
    await s.addNeed(
      category: _category,
      title: _title.text.trim(),
      quantity: int.parse(_qty.text),
      unit: _unit,
      description: _desc.text.trim(),
      address: _address.text.trim(),
      contactPhone: _phone.text.trim(),
    );
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'İhtiyaç yayınlandı. ${s.radiusKm.round()} km çevredeki gönüllüler görebilir.')));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('İhtiyaç bildir')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Ne gerekiyor?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final e in needCategories.entries)
                ChoiceChip(
                  avatar: Icon(e.value, size: 18),
                  label: Text(e.key),
                  selected: _category == e.key,
                  onSelected: (_) => setState(() {
                    _category = e.key;
                    _title.text = e.key == 'Diğer' ? '' : e.key;
                  }),
                ),
            ]),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                  labelText: 'Ürün adı', hintText: 'Örn. Battaniye, 5 L su'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ürün adını yaz' : null,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _qty,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Miktar'),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n <= 0) return 'Geçerli sayı gir';
                    if (n > 10000) return 'Çok yüksek';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _unit,
                  decoration: const InputDecoration(labelText: 'Birim'),
                  items: [
                    for (final u in units)
                      DropdownMenuItem(value: u, child: Text(u))
                  ],
                  onChanged: (v) => setState(() => _unit = v!),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(
                  labelText: 'Teslim adresi / yer tarifi',
                  hintText: 'Örn. Okul bahçesindeki çadır alanı'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Teslim yerini yaz' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'İletişim telefonu (isteğe bağlı)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Açıklama (isteğe bağlı)',
                  hintText: 'Örn. Çocuklar için, gece teslim edilebilir'),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on),
              title: Text(s.locationIsReal
                  ? 'Konumun ihtiyaca eklenecek'
                  : 'Konum alınamadı - adres tarifini net yaz'),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.campaign),
              label: const Text('Yakındaki gönüllülere bildir'),
            ),
          ],
        ),
      ),
    );
  }
}
