import 'package:flutter/material.dart';

import '../models/need_request.dart';
import '../utils/geo.dart';

/// Teslim alınan (yeşil) / yolda (mavi) / açık (gri) miktarı gösteren çubuk.
class NeedProgressBar extends StatelessWidget {
  final NeedRequest need;
  final double height;
  const NeedProgressBar({super.key, required this.need, this.height = 12});

  @override
  Widget build(BuildContext context) {
    final total = need.quantity;
    final done = need.confirmedQty.clamp(0, total);
    final transit = need.inTransitQty.clamp(0, total - done);
    final rest = total - done - transit;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Row(children: [
          if (done > 0)
            Expanded(
                flex: done, child: Container(color: const Color(0xFF2E7D32))),
          if (transit > 0)
            Expanded(
                flex: transit,
                child: Container(color: const Color(0xFF1E88E5))),
          if (rest > 0)
            Expanded(
                flex: rest,
                child: Container(
                    color: Theme.of(context).colorScheme.outlineVariant)),
        ]),
      ),
    );
  }
}

class NeedLegend extends StatelessWidget {
  final NeedRequest need;
  const NeedLegend({super.key, required this.need});

  Widget _item(Color c, String t) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(t, style: const TextStyle(fontSize: 13)),
      ]);

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 12, runSpacing: 4, children: [
        _item(const Color(0xFF2E7D32), 'Teslim: ${need.confirmedQty}'),
        _item(const Color(0xFF1E88E5), 'Yolda: ${need.inTransitQty}'),
        _item(Theme.of(context).colorScheme.outline,
            'Eksik: ${need.remainingQty}'),
      ]);
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}

class NeedCard extends StatelessWidget {
  final NeedRequest need;
  final double? distance;
  final VoidCallback onTap;
  const NeedCard(
      {super.key, required this.need, required this.onTap, this.distance});

  @override
  Widget build(BuildContext context) {
    final st = need.status;
    final dim = !need.acceptsDonations;
    return Opacity(
      opacity: dim && st != NeedStatus.fullyPledged ? 0.65 : 1,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  CircleAvatar(
                    backgroundColor: st.color.withValues(alpha: 0.15),
                    foregroundColor: st.color,
                    child: Icon(need.icon),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${need.quantity} ${need.unit} ${need.title}',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800)),
                        Text(
                          [
                            if (distance != null) formatKm(distance!),
                            need.address,
                          ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                NeedProgressBar(need: need),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: Text(
                      need.acceptsDonations
                          ? '${need.remainingQty} ${need.unit} daha gerekiyor'
                          : st == NeedStatus.completed
                              ? 'Tamamı teslim edildi'
                              : 'Yeni bağışa gerek yok',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: need.acceptsDonations ? st.color : null),
                    ),
                  ),
                  StatusChip(label: st.label, color: st.color),
                ]),
                if (need.isDemo)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('Örnek veri',
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
