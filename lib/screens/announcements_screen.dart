import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/afad_service.dart';
import '../services/contact_launcher.dart';

/// Yanlış bilgiyi azaltmak için yalnızca resmi kaynaklardan gelen veri gösterilir.
class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final _afad = AfadService();
  EarthquakeFeed? _feed;
  String? _error;
  bool _loading = false;
  double _minMag = 3.0;

  static final _fmt = DateFormat('d MMM HH:mm', 'tr_TR');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final f = await _afad.fetch(minMagnitude: _minMag);
      if (mounted) setState(() => _feed = f);
    } catch (e) {
      if (mounted) {
        setState(() => _error =
            'Veri alınamadı. İnternet bağlantını kontrol edip tekrar dene.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _magColor(double m) => m >= 5
      ? const Color(0xFFB71C1C)
      : m >= 4
          ? const Color(0xFFEF6C00)
          : const Color(0xFF546E7A);

  @override
  Widget build(BuildContext context) {
    final feed = _feed;
    return Scaffold(
      appBar: AppBar(title: const Text('Resmi Duyurular')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(children: [
                Icon(Icons.verified, color: Color(0xFF1565C0)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sosyal medyadaki doğrulanmamış haberlere değil, resmi kurumların '
                    'açıklamalarına güven. Bu bölüm yalnızca resmi kaynakları gösterir.',
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            const Text('Resmi kaynaklar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: officialSources.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final src = officialSources[i];
                  return SizedBox(
                    width: 170,
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => ContactLauncher.openUrl(src.url),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Text(src.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16)),
                                const Spacer(),
                                const Icon(Icons.open_in_new, size: 16),
                              ]),
                              const SizedBox(height: 4),
                              Text(src.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              const Expanded(
                child: Text('Son depremler (AFAD)',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              DropdownButton<double>(
                value: _minMag,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 2.5, child: Text('2.5+')),
                  DropdownMenuItem(value: 3.0, child: Text('3.0+')),
                  DropdownMenuItem(value: 4.0, child: Text('4.0+')),
                  DropdownMenuItem(value: 5.0, child: Text('5.0+')),
                ],
                onChanged: (v) {
                  setState(() => _minMag = v!);
                  _load();
                },
              ),
            ]),
            if (feed != null)
              Text(
                feed.fromCache
                    ? '⚠ Çevrimdışı: ${feed.updatedAt == null ? '' : _fmt.format(feed.updatedAt!)} tarihli kayıt gösteriliyor'
                    : 'Son 7 gün • Güncellendi: ${_fmt.format(feed.updatedAt!)}',
                style: TextStyle(
                    fontSize: 12,
                    color: feed.fromCache ? const Color(0xFFEF6C00) : null),
              ),
            const SizedBox(height: 8),
            if (_loading && feed == null)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_error != null && feed == null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  const Icon(Icons.wifi_off, size: 40),
                  const SizedBox(height: 8),
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  OutlinedButton(
                      onPressed: _load, child: const Text('Tekrar dene')),
                ]),
              ),
            if (feed != null && feed.items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Bu büyüklükte deprem kaydı yok.',
                    textAlign: TextAlign.center),
              ),
            if (feed != null)
              for (final q in feed.items)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _magColor(q.magnitude),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(q.magnitude.toStringAsFixed(1),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900)),
                    ),
                    title: Text(q.location,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                        '${_fmt.format(q.date)} • Derinlik ${q.depth.toStringAsFixed(1)} km'),
                    onTap: () => ContactLauncher.openUrl(
                        'https://maps.google.com/?q=${q.lat},${q.lng}'),
                  ),
                ),
            const SizedBox(height: 8),
            const Text('Kaynak: T.C. İçişleri Bakanlığı AFAD Deprem Dairesi',
                style: TextStyle(fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
