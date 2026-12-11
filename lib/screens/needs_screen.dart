import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/need_request.dart';
import '../state/app_state.dart';
import '../widgets/need_widgets.dart';
import 'create_need_screen.dart';
import 'need_detail_screen.dart';

class NeedsScreen extends StatelessWidget {
  const NeedsScreen({super.key});

  static const radii = [2.0, 5.0, 10.0, 25.0];

  void _open(BuildContext context, NeedRequest n) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => NeedDetailScreen(needId: n.id)));

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('İhtiyaçlar'),
          actions: [
            IconButton(
              tooltip: 'Konumu yenile',
              onPressed: s.locating ? null : () => s.refreshLocation(),
              icon: s.locating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
            ),
          ],
          bottom: TabBar(tabs: [
            const Tab(text: 'Yakınımda'),
            Tab(
              child: Badge(
                isLabelVisible: s.pendingConfirmations > 0,
                label: Text('${s.pendingConfirmations}'),
                child: const Text('Taleplerim'),
              ),
            ),
            const Tab(text: 'Bağışlarım'),
          ]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const CreateNeedScreen())),
          icon: const Icon(Icons.add),
          label: const Text('İhtiyaç bildir'),
        ),
        body: TabBarView(children: [
          _list(
            context,
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!s.locationIsReal && !s.locating)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                        '⚠ Konum alınamadı, mesafeler yaklaşık. Konum iznini aç.',
                        style: TextStyle(color: Color(0xFFEF6C00))),
                  ),
                const Text('Mesafe:'),
                const SizedBox(height: 4),
                Wrap(spacing: 8, children: [
                  for (final r in radii)
                    ChoiceChip(
                      label: Text('${r.round()} km'),
                      selected: s.radiusKm == r,
                      onSelected: (_) => s.setRadius(r),
                    ),
                ]),
                const SizedBox(height: 8),
                const Text(
                  'Yalnızca eksik kalan miktar kadar bağış yapılabilir; böylece '
                  'hiçbir yere fazla ya da eksik ürün gitmez.',
                  style: TextStyle(fontSize: 13),
                ),
              ],
            ),
            items: s.nearbyNeeds,
            empty: 'Bu mesafede bildirilmiş ihtiyaç yok.',
          ),
          _list(context,
              items: s.myNeeds,
              empty:
                  'Henüz ihtiyaç bildirmedin.\nİhtiyacın varsa "İhtiyaç bildir" butonuna bas.'),
          _list(context,
              items: s.myDonationNeeds,
              empty:
                  'Henüz bağış yapmadın.\n"Yakınımda" sekmesinden yardım edebilirsin.'),
        ]),
      ),
    );
  }

  Widget _list(BuildContext context,
      {Widget? header,
      required List<NeedRequest> items,
      required String empty}) {
    final s = context.read<AppState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        if (header != null) ...[header, const SizedBox(height: 12)],
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 48),
            child: Text(empty, textAlign: TextAlign.center),
          ),
        for (final n in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NeedCard(
              need: n,
              distance: s.distanceTo(n),
              onTap: () => _open(context, n),
            ),
          ),
      ],
    );
  }
}
