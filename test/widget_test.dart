import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fasting_app/app.dart';
import 'package:fasting_app/features/glp/screens/glp_onboarding_screen.dart';

void main() {
  testWidgets('App builds GLP-1 onboarding in EN, TR, and AR (RTL) without error', (
    WidgetTester tester,
  ) async {
    for (final entry in const [
      ('en', 'Your Private GLP-1 Companion'),
      ('tr', 'Özel GLP-1 Yol Arkadaşın'),
      ('ar', 'رفيقك الخاص لـ GLP-1'),
    ]) {
      SharedPreferences.setMockInitialValues({'locale': entry.$1});
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(entry.$1),
          child: const FastingApp(showOnboarding: true),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(GlpOnboardingScreen), findsOneWidget);
      expect(find.text(entry.$2), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
