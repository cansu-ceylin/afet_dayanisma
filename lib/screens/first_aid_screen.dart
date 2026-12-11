import 'package:flutter/material.dart';

import '../data/first_aid_data.dart';
import '../services/contact_launcher.dart';

class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.toLowerCase();
    final topics = firstAidTopics
        .where((t) =>
            q.isEmpty ||
            t.title.toLowerCase().contains(q) ||
            t.summary.toLowerCase().contains(q) ||
            t.steps.any((s) => s.toLowerCase().contains(q)))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('İlk Yardım Rehberi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF2E7D32).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(children: [
              Icon(Icons.wifi_off, color: Color(0xFF2E7D32)),
              SizedBox(width: 10),
              Expanded(
                  child: Text('Bu rehber internet olmadan da çalışır.',
                      style: TextStyle(fontWeight: FontWeight.w700))),
            ]),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Ara: kanama, yanık, kırık...',
            ),
          ),
          const SizedBox(height: 12),
          for (final t in topics)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: CircleAvatar(
                    backgroundColor: t.color,
                    foregroundColor: Colors.white,
                    child: Icon(t.icon),
                  ),
                  title: Text(t.title,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(t.summary),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => _TopicScreen(topic: t))),
                ),
              ),
            ),
          if (topics.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Sonuç bulunamadı.', textAlign: TextAlign.center),
            ),
          const SizedBox(height: 8),
          const Text(
            'Bu rehber bilgilendirme amaçlıdır, profesyonel tıbbi yardımın yerini tutmaz. '
            'Mümkünse her zaman 112\'yi ara.',
            style: TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _TopicScreen extends StatelessWidget {
  final FirstAidTopic topic;
  const _TopicScreen({required this.topic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 0; i < topic.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: topic.color,
                  foregroundColor: Colors.white,
                  child: Text('${i + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(topic.steps[i],
                      style: const TextStyle(fontSize: 18, height: 1.35)),
                ),
              ]),
            ),
          if (topic.donts.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFC62828).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC62828)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('YAPMA!',
                        style: TextStyle(
                            color: Color(0xFFC62828),
                            fontWeight: FontWeight.w900,
                            fontSize: 18)),
                    const SizedBox(height: 6),
                    for (final d in topic.donts)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child:
                            Text('✕  $d', style: const TextStyle(fontSize: 16)),
                      ),
                  ]),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB71C1C),
                foregroundColor: Colors.white),
            onPressed: () => ContactLauncher.call('112'),
            icon: const Icon(Icons.call),
            label: const Text('112\'yi ara'),
          ),
        ],
      ),
    );
  }
}
