import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/need_request.dart';
import '../services/contact_launcher.dart';
import '../state/app_state.dart';
import '../utils/geo.dart';
import '../widgets/need_widgets.dart';

class NeedDetailScreen extends StatelessWidget {
  final String needId;
  const NeedDetailScreen({super.key, required this.needId});

  static final _time = DateFormat('d MMM HH:mm', 'tr_TR');

  void _toast(BuildContext context, String? err, String ok) =>
      _toastWith(ScaffoldMessenger.of(context), err, ok);

  void _toastWith(ScaffoldMessengerState m, String? err, String ok) =>
      m.showSnackBar(SnackBar(content: Text(err ?? ok)));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final n = s.needById(needId);
    if (n == null) {
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text('Bulunamadı')));
    }
    final messenger = ScaffoldMessenger.of(context);
    void toast(String? err, String ok) => _toastWith(messenger, err, ok);
    final isMine = n.createdBy == s.userId;
    final st = n.status;
    final d = s.distanceTo(n);
    final visiblePledges =
        n.pledges.where((p) => p.status != PledgeStatus.cancelled).toList();

    return Scaffold(
      appBar: AppBar(title: Text(n.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: st.color.withValues(alpha: 0.15),
              foregroundColor: st.color,
              child: Icon(n.icon, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${n.quantity} ${n.unit} ${n.title}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    StatusChip(label: st.label, color: st.color),
                  ]),
            ),
          ]),
          const SizedBox(height: 20),
          NeedProgressBar(need: n, height: 18),
          const SizedBox(height: 8),
          NeedLegend(need: n),
          const SizedBox(height: 20),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.place),
                title: Text(n.address),
                subtitle: Text(d == null
                    ? 'Haritada gör'
                    : '${formatKm(d)} uzakta • haritada gör'),
                trailing: const Icon(Icons.map),
                onTap: () => ContactLauncher.openUrl(n.point.mapsUrl),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(n.contactName),
                subtitle: Text('Talep: ${_time.format(n.createdAt)}'),
                trailing: n.contactPhone.isEmpty || isMine
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.call),
                        onPressed: () => ContactLauncher.call(n.contactPhone)),
              ),
              if (n.description.isNotEmpty)
                ListTile(
                    leading: const Icon(Icons.notes),
                    title: Text(n.description)),
            ]),
          ),
          const SizedBox(height: 20),

          // ----- Bağış butonu (başkasının talebi)
          if (!isMine && n.acceptsDonations)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(58)),
              onPressed: () => _pledgeDialog(context, n),
              icon: const Icon(Icons.volunteer_activism),
              label:
                  Text('Ben getiririm (en fazla ${n.remainingQty} ${n.unit})'),
            ),
          if (!isMine && !n.acceptsDonations && st != NeedStatus.completed)
            const _InfoBox(
                icon: Icons.check_circle,
                text: 'Bu ihtiyacın tamamı gönüllüler tarafından üstlenildi. '
                    'Fazla ürün göndermemek için yakındaki diğer ihtiyaçlara bakabilirsin.'),
          if (st == NeedStatus.completed)
            const _InfoBox(
                icon: Icons.verified,
                text:
                    'Tüm ürünler teslim edildi ve talep sahibi tarafından onaylandı. Teşekkürler!'),

          // ----- Talep sahibi işlemleri
          if (isMine && st != NeedStatus.completed && !n.closed) ...[
            const _InfoBox(
                icon: Icons.info_outline,
                text:
                    'Ürünler eline ulaştığında aşağıdan "Teslim aldım" ile onayla. '
                    'Böylece herkes ihtiyacın karşılandığını görür.'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final ok = await _confirm(context, 'Talebi kapat',
                    'Artık bu ürüne ihtiyacın yok mu? Yeni bağış alınmayacak.');
                if (ok) toast(await s.closeNeed(n.id), 'Talep kapatıldı.');
              },
              icon: const Icon(Icons.block),
              label: const Text('İhtiyacım kalmadı, talebi kapat'),
            ),
          ],

          const SizedBox(height: 24),
          Text('Bağışlar (${visiblePledges.length})',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (visiblePledges.isEmpty)
            const Text('Henüz kimse bağış sözü vermedi.'),
          for (final p in visiblePledges)
            _PledgeTile(
              need: n,
              pledge: p,
              isNeedOwner: isMine,
              isDonor: p.donorId == s.userId,
              onDelivered: () async => toast(await s.markDelivered(n.id, p.id),
                  'Teslim bildirildi. Talep sahibinin onayı bekleniyor.'),
              onConfirm: () async => toast(
                  await s.confirmDelivery(n.id, p.id), 'Teslimat onaylandı ✓'),
              onCancel: () async {
                final ok = await _confirm(context, 'Bağıştan vazgeç',
                    'Bu miktar tekrar diğer gönüllülere açılacak.');
                if (ok) {
                  toast(
                      await s.cancelPledge(n.id, p.id), 'Bağış iptal edildi.');
                }
              },
            ),
        ],
      ),
    );
  }

  Future<bool> _confirm(
          BuildContext context, String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Vazgeç')),
            FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Evet')),
          ],
        ),
      ) ??
      false;

  Future<void> _pledgeDialog(BuildContext context, NeedRequest n) async {
    final s = context.read<AppState>();
    final max = n.remainingQty;
    int qty = max;
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: const Text('Kaç tane getireceksin?'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              IconButton.filledTonal(
                  onPressed: qty > 1 ? () => set(() => qty--) : null,
                  icon: const Icon(Icons.remove)),
              SizedBox(
                width: 90,
                child: Text('$qty',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 36, fontWeight: FontWeight.w900)),
              ),
              IconButton.filledTonal(
                  onPressed: qty < max ? () => set(() => qty++) : null,
                  icon: const Icon(Icons.add)),
            ]),
            Text(n.unit),
            const SizedBox(height: 12),
            Text('Eksik miktar: $max ${n.unit}. Daha fazlası gönderilemez.',
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              '${Pledge.expireAfter.inHours} saat içinde teslim etmezsen söz '
              'otomatik düşer ve başka gönüllüye açılır.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Vazgeç')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, qty),
                child: const Text('Söz veriyorum')),
          ],
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    final err = await s.pledge(n.id, result);
    if (!context.mounted) return;
    _toast(context, err,
        'Teşekkürler! $result ${n.unit} ${n.title} için söz verdin. Teslim edince "Teslim ettim"e bas.');
  }
}

class _PledgeTile extends StatelessWidget {
  final NeedRequest need;
  final Pledge pledge;
  final bool isNeedOwner;
  final bool isDonor;
  final VoidCallback onDelivered;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const _PledgeTile({
    required this.need,
    required this.pledge,
    required this.isNeedOwner,
    required this.isDonor,
    required this.onDelivered,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final p = pledge;
    final expired = p.isExpired();
    final color = expired ? Colors.grey : p.status.color;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(
                  '${isDonor ? 'Sen' : p.donorName} • ${p.quantity} ${need.unit}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            StatusChip(
                label: expired ? 'Süresi doldu' : p.status.label, color: color),
          ]),
          if (isDonor && p.status == PledgeStatus.pledged && !expired) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                    onPressed: onDelivered,
                    icon: const Icon(Icons.local_shipping),
                    label: const Text('Teslim ettim')),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: onCancel, child: const Text('Vazgeç')),
            ]),
          ],
          if (isNeedOwner &&
              (p.status == PledgeStatus.delivered ||
                  (p.status == PledgeStatus.pledged && !expired))) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white),
              onPressed: onConfirm,
              icon: const Icon(Icons.check),
              label: Text('Teslim aldım (${p.quantity} ${need.unit})'),
            ),
          ],
        ]),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoBox({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Icon(icon),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ]),
      );
}
