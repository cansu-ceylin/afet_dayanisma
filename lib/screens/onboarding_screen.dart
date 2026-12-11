import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/contact_dialog.dart';

/// İlk açılış kurulumu: afet olmadan ÖNCE hazırlık.
/// 1) Hoş geldin  2) Ad ve telefon  3) Acil durum kişileri
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  int _page = 0;

  static const _pageCount = 3;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _name.text = s.userName;
    _phone.text = s.userPhone;
  }

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    if (_page == 1) {
      await context.read<AppState>().setProfile(_name.text, _phone.text);
    }
    if (_page < _pageCount - 1) {
      setState(() => _page++);
      _pages.animateToPage(_page,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    } else {
      if (mounted) await context.read<AppState>().completeOnboarding();
    }
  }

  void _back() {
    setState(() => _page--);
    _pages.animateToPage(_page,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final isLast = _page == _pageCount - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          // Üstte ilerleme noktaları
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pageCount; i++)
                  Container(
                    width: i == _page ? 28 : 10,
                    height: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color:
                          i <= _page ? scheme.primary : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              // Sayfalar yalnızca butonlarla değişir (ad kaydedilsin diye).
              physics: const NeverScrollableScrollPhysics(),
              children: [
                const _WelcomePage(),
                _ProfilePage(name: _name, phone: _phone),
                _ContactsPage(state: s),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(children: [
              FilledButton(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56)),
                onPressed: _next,
                child: Text(_page == 0
                    ? 'Başlayalım'
                    : isLast
                        ? (s.contacts.isEmpty
                            ? 'Şimdilik atla, sonra eklerim'
                            : 'Kurulumu bitir')
                        : 'Devam'),
              ),
              if (_page > 0)
                TextButton(onPressed: _back, child: const Text('Geri')),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------- 1. Hoş geldin
class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  Widget _row(IconData icon, Color color, String title, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color,
            foregroundColor: Colors.white,
            child: Icon(icon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(text),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      children: [
        const Icon(Icons.volunteer_activism,
            size: 72, color: Color(0xFFD32F2F)),
        const SizedBox(height: 12),
        const Text('Afet Dayanışma',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text('Afet anında ve sonrasında birbirimize destek olalım.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
        const SizedBox(height: 32),
        _row(Icons.campaign, const Color(0xFFC62828), 'Afet anında',
            'Düdükle sesini duyur, yakınlarına "Güvendeyim / Enkaz altındayım" mesajı gönder.'),
        _row(
            Icons.volunteer_activism,
            const Color(0xFFEF6C00),
            'Afet sonrasında',
            'Yakınındaki ihtiyaçları gör; fazla ya da eksik göndermeden yardım et.'),
        _row(Icons.medical_services, const Color(0xFF2E7D32), 'Her zaman',
            'İnternetsiz ilk yardım rehberi ve resmi kurum duyuruları.'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(children: [
            Icon(Icons.timer_outlined),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                  'Hazırlık 1 dakika sürer. Afet olmadan önce yapmak hayat kurtarır.'),
            ),
          ]),
        ),
      ],
    );
  }
}

// ------------------------------------------------------- 2. Seni tanıyalım
class _ProfilePage extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController phone;
  const _ProfilePage({required this.name, required this.phone});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      children: [
        const Icon(Icons.badge_outlined, size: 56),
        const SizedBox(height: 12),
        const Text('Seni tanıyalım',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text(
            'Acil durum mesajlarında yakınların kimden geldiğini bilsin.',
            textAlign: TextAlign.center),
        const SizedBox(height: 28),
        TextField(
          controller: name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
              labelText: 'Ad Soyad', prefixIcon: Icon(Icons.person)),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
              labelText: 'Telefon (isteğe bağlı)',
              hintText: '05xx xxx xx xx',
              prefixIcon: Icon(Icons.phone)),
        ),
        const SizedBox(height: 16),
        const Row(children: [
          Icon(Icons.lock_outline, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text('Bu bilgiler yalnızca telefonunda saklanır.',
                style: TextStyle(fontSize: 13)),
          ),
        ]),
      ],
    );
  }
}

// ----------------------------------------------------- 3. Acil durum kişileri
class _ContactsPage extends StatelessWidget {
  final AppState state;
  const _ContactsPage({required this.state});

  @override
  Widget build(BuildContext context) {
    final contacts = state.contacts;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      children: [
        const Icon(Icons.family_restroom, size: 56),
        const SizedBox(height: 12),
        const Text('Acil durum kişilerin',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text(
            'Afet anında tek dokunuşla "Güvendeyim" ya da "Enkaz altındayım" '
            'mesajın konumunla birlikte bu kişilere gider. '
            'En az 2 kişi eklemeni öneririz.',
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        for (final c in contacts)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                  child: Text(c.name.isEmpty ? '?' : c.name[0].toUpperCase())),
              title: Text(c.name),
              subtitle: Text(
                  [c.phone, if (c.relation.isNotEmpty) c.relation].join(' • ')),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => state.removeContact(c.id),
              ),
            ),
          ),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          style:
              OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => showAddContactDialog(context),
          icon: const Icon(Icons.person_add),
          label: Text(contacts.isEmpty ? 'Kişi ekle' : 'Bir kişi daha ekle'),
        ),
        if (contacts.length == 1) ...[
          const SizedBox(height: 10),
          const Text(
              'Bir kişiye ulaşılamazsa diye ikinci bir kişi eklemen iyi olur.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13)),
        ],
      ],
    );
  }
}
