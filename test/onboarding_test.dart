import 'package:afet_dayanisma/screens/onboarding_screen.dart';
import 'package:afet_dayanisma/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('İlk açılış kurulumu: hoş geldin -> ad -> acil kişiler',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    expect(state.onboardingDone, isFalse);

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: state,
      child: const MaterialApp(home: OnboardingScreen()),
    ));

    expect(find.text('Afet Dayanışma'), findsOneWidget);
    await tester.tap(find.text('Başlayalım'));
    await tester.pumpAndSettle();

    expect(find.text('Seni tanıyalım'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Elif');
    await tester.tap(find.text('Devam'));
    await tester.pumpAndSettle();

    expect(state.userName, 'Elif');
    expect(find.text('Acil durum kişilerin'), findsOneWidget);
    // Kişi eklenmeden de geçilebilir ama bu açıkça belirtilir.
    expect(find.text('Şimdilik atla, sonra eklerim'), findsOneWidget);

    await tester.tap(find.text('Şimdilik atla, sonra eklerim'));
    await tester.pumpAndSettle();
    expect(state.onboardingDone, isTrue);
  });
}
