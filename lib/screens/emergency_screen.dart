import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/status_message.dart';
import '../services/battery_service.dart';
import '../services/contact_launcher.dart';
import '../services/whistle_service.dart';
import '../state/app_state.dart';
import '../utils/geo.dart';

class EmergencyScreen extends StatelessWidget {
  final VoidCallback onOpenNeeds;
  final VoidCallback onOpenContacts;
  const EmergencyScreen(
      {super.key, required this.onOpenNeeds, required this.onOpenContacts});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Afet Dayanışma'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(children: [
              const Text('Afet modu'),
              Switch(
                value: s.disasterMode,
                onChanged: (v) => context.read<AppState>().setDisasterMode(v),
              ),
            ]),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (s.disasterMode) const _DisasterModeCard(),
          if (s.disasterMode) const SizedBox(height: 16),
          const _WhistleButton(),
          const SizedBox(height: 24),
          Text('Durumunu bildir',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            s.contacts.isEmpty
                ? 'Önce "Kişiler" sekmesinden acil durum kişisi ekle.'
                : '${s.contacts.length} acil durum kişine mesaj gönderilir.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              for (final st in SafetyStatus.values)
                _StatusButton(
                  status: st,
                  onTap: () => _openSendSheet(context, st, onOpenContacts),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB71C1C),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(56)),
            onPressed: () => ContactLauncher.call('112'),
            icon: const Icon(Icons.call),
            label: const Text('112 Acil Çağrı'),
          ),
          const SizedBox(height: 16),
          _NearbyNeedsCard(onTap: onOpenNeeds),
          if (s.sentStatuses.isNotEmpty) ...[
            const SizedBox(height: 16),
            _LastStatusCard(message: s.sentStatuses.first),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- düdük
class _WhistleButton extends StatefulWidget {
  const _WhistleButton();

  @override
  State<_WhistleButton> createState() => _WhistleButtonState();
}

class _WhistleButtonState extends State<_WhistleButton> {
  final _whistle = WhistleService();
  bool _playing = false;

  Future<void> _toggle() async {
    try {
      if (_playing) {
        await _whistle.stop();
      } else {
        await _whistle.start();
      }
      setState(() => _playing = _whistle.isPlaying);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ses çalınamadı: $e')));
    }
  }

  @override
  void dispose() {
    _whistle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _playing ? const Color(0xFFFFB300) : const Color(0xFFD32F2F);
    return Column(children: [
      Semantics(
        button: true,
        label: _playing ? 'Düdüğü durdur' : 'Düdük çal',
        child: Material(
          color: color,
          shape: const CircleBorder(),
          elevation: 6,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _toggle,
            child: SizedBox(
              width: 190,
              height: 190,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_playing ? Icons.stop_rounded : Icons.campaign,
                      size: 72, color: Colors.white),
                  const SizedBox(height: 4),
                  Text(_playing ? 'DURDUR' : 'DÜDÜK ÇAL',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        _playing
            ? 'Düdük çalıyor. Ekranı kilitlesen de devam eder. Sesi sonuna kadar aç.'
            : 'Enkaz altındaysan sesini duyurmak için bas.',
        textAlign: TextAlign.center,
      ),
    ]);
  }
}

// ---------------------------------------------------------- durum butonları
class _StatusButton extends StatelessWidget {
  final SafetyStatus status;
  final VoidCallback onTap;
  const _StatusButton({required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: status.color,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(status.icon, color: Colors.white, size: 40),
                const SizedBox(height: 8),
                Text(status.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16)),
              ],
            ),
          ),
        ),
      );
}

Future<void> _openSendSheet(
    BuildContext context, SafetyStatus status, VoidCallback onOpenContacts) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) =>
        _SendStatusSheet(status: status, onOpenContacts: onOpenContacts),
  );
}

class _SendStatusSheet extends StatefulWidget {
  final SafetyStatus status;
  final VoidCallback onOpenContacts;
  const _SendStatusSheet({required this.status, required this.onOpenContacts});

  @override
  State<_SendStatusSheet> createState() => _SendStatusSheetState();
}

class _SendStatusSheetState extends State<_SendStatusSheet> {
  final _note = TextEditingController();
  bool _withLocation = true;
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send({required bool sms}) async {
    final s = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _sending = true);
    if (_withLocation) await s.refreshLocation();
    final text = s.buildStatusText(widget.status, _note.text, _withLocation);
    bool smsOpened = false;
    if (sms) {
      try {
        smsOpened = await ContactLauncher.sms(
            s.contacts.map((c) => c.phone).toList(), text);
      } catch (_) {}
    }
    await s.recordStatus(StatusMessage(
      id: newId(),
      status: widget.status,
      note: _note.text.trim(),
      lat: _withLocation ? s.myLocation?.lat : null,
      lng: _withLocation ? s.myLocation?.lng : null,
      sentAt: DateTime.now(),
      recipients: s.contacts.map((c) => c.name).toList(),
      viaSms: smsOpened,
      viaApp: true,
    ));
    nav.pop();
    messenger.showSnackBar(SnackBar(
      content: Text(sms && !smsOpened
          ? 'SMS uygulaması açılamadı. Durumun uygulama içinde paylaşıldı.'
          : sms
              ? 'SMS hazırlandı, mesaj uygulamasında "Gönder"e bas.'
              : 'Durumun uygulama içinde acil kişilerinle paylaşıldı.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final st = widget.status;
    final preview = s.buildStatusText(st, _note.text, _withLocation);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              Icon(st.icon, color: st.color, size: 32),
              const SizedBox(width: 12),
              Text(st.label,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800, color: st.color)),
            ]),
            const SizedBox(height: 16),
            if (s.contacts.isEmpty) ...[
              const Text(
                  'Henüz acil durum kişin yok. Mesajın kime gideceğini belirlemek için kişi ekle.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onOpenContacts();
                },
                icon: const Icon(Icons.person_add),
                label: const Text('Acil durum kişisi ekle'),
              ),
            ] else ...[
              Text('Alıcılar: ${s.contacts.map((c) => c.name).join(', ')}'),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Ek not (isteğe bağlı)',
                  hintText: 'Örn. 3. kattayım, bacağım sıkıştı',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _withLocation,
                onChanged: (v) => setState(() => _withLocation = v),
                title: const Text('Konumumu ekle'),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(preview),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: st.color, foregroundColor: Colors.white),
                onPressed: _sending ? null : () => _send(sms: true),
                icon: const Icon(Icons.sms),
                label: Text('SMS + uygulama içi gönder (${s.contacts.length})'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _sending ? null : () => _send(sms: false),
                icon: const Icon(Icons.wifi),
                label: const Text('Sadece uygulama içi paylaş'),
              ),
              if (st.isCritical && !s.disasterMode) ...[
                const SizedBox(height: 8),
                const Text(
                    'Bu durumda pil tasarrufu için Afet modu otomatik açılır.',
                    textAlign: TextAlign.center),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------- afet modu kartı
class _DisasterModeCard extends StatefulWidget {
  const _DisasterModeCard();

  @override
  State<_DisasterModeCard> createState() => _DisasterModeCardState();
}

class _DisasterModeCardState extends State<_DisasterModeCard> {
  final _battery = BatteryService();
  int? _level;
  bool _systemSaver = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final l = await _battery.level();
    final sv = await _battery.isSystemSaverOn();
    if (!mounted) return;
    setState(() {
      _level = l;
      _systemSaver = sv;
    });
  }

  Future<void> _openSaver() async {
    final ok = await _battery.openSystemSaverSettings();
    if (!ok && mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Düşük Güç Modu'),
          content: Text(defaultTargetPlatform == TargetPlatform.iOS
              ? 'Ayarlar > Pil > Düşük Güç Modu\'nu aç ya da Denetim Merkezi\'ndeki pil simgesine dokun.'
              : 'Ayarlar > Pil > Pil tasarrufu bölümünden aç.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tamam'))
          ],
        ),
      );
    }
    await Future.delayed(const Duration(seconds: 1));
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF3E1111),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.battery_saver, color: Colors.amber),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Afet modu açık',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
              ),
              if (_level != null)
                Text('%$_level',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900)),
            ]),
            const SizedBox(height: 6),
            const Text(
              'Siyah ekran, animasyonlar kapalı, düşük güçlü konum. '
              'Ekran parlaklığını kıs ve gereksiz uygulamaları kapat.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            if (_systemSaver)
              const Text('✓ Sistem pil tasarrufu da açık',
                  style: TextStyle(color: Colors.lightGreenAccent))
            else
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black),
                onPressed: _openSaver,
                icon: const Icon(Icons.battery_alert),
                label: const Text('Telefonun pil tasarrufunu aç'),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------- yakın ihtiyaçlar
class _NearbyNeedsCard extends StatelessWidget {
  final VoidCallback onTap;
  const _NearbyNeedsCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final count = s.openNearbyCount;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: count > 0 ? const Color(0xFFEF6C00) : Colors.grey,
          foregroundColor: Colors.white,
          child: Text('$count'),
        ),
        title: Text(count > 0
            ? 'Yakınında $count ihtiyaç bağış bekliyor'
            : 'Yakınında bekleyen ihtiyaç yok'),
        subtitle:
            Text('${s.radiusKm.round()} km çevrende • dokun ve yardım et'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _LastStatusCard extends StatelessWidget {
  final StatusMessage message;
  const _LastStatusCard({required this.message});

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(message.status.icon, color: message.status.color),
          title: Text('Son bildirimin: ${message.status.label}'),
          subtitle: Text(
              '${DateFormat('d MMM HH:mm', 'tr_TR').format(message.sentAt)} • '
              '${message.recipients.length} kişi'),
        ),
      );
}
