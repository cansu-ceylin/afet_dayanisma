import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  final state = AppState();
  await state.load();
  runApp(ChangeNotifierProvider.value(value: state, child: const AfetApp()));
}

class AfetApp extends StatelessWidget {
  const AfetApp({super.key});

  @override
  Widget build(BuildContext context) {
    final disaster = context.select<AppState, bool>((s) => s.disasterMode);
    final onboarded = context.select<AppState, bool>((s) => s.onboardingDone);
    return MaterialApp(
      title: 'Afet Dayanışma',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.normal(),
      darkTheme: AppTheme.disaster(),
      // Afet modunda tam siyah tema: OLED ekranlarda pil tasarrufu sağlar.
      themeMode: disaster ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        // Afet modunda tüm animasyonları kapat.
        data: MediaQuery.of(context).copyWith(disableAnimations: disaster),
        child: child!,
      ),
      // İlk açılışta kurulum, sonra ana ekran.
      home: onboarded ? const MainShell() : const OnboardingScreen(),
    );
  }
}
