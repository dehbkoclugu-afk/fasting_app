import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fasting_app/core/theme/app_theme.dart';
import 'package:fasting_app/data/database/app_database.dart';
import 'package:fasting_app/features/glp/screens/glp_onboarding_screen.dart';
import 'package:fasting_app/features/glp/screens/glp_profile_screen.dart';
import 'package:fasting_app/features/glp/screens/glp_progress_screen.dart';
import 'package:fasting_app/features/glp/screens/glp_shots_screen.dart';
import 'package:fasting_app/features/glp/screens/glp_today_screen.dart';
import 'package:fasting_app/features/glp/widgets/glp_companion_card.dart';
import 'package:fasting_app/features/glp/widgets/log_shot_sheet.dart';
import 'package:fasting_app/features/glp/widgets/log_symptom_sheet.dart';
import 'package:fasting_app/features/meals/screens/meals_screen.dart';
import 'package:fasting_app/features/paywall/providers/subscription_provider.dart';
import 'package:fasting_app/features/timer/providers/water_provider.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestSubscription extends SubscriptionNotifier {
  _TestSubscription({bool premium = false})
    : super(initialState: SubscriptionState(isPremium: premium));
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (ByteData? message) async {
          final key = utf8.decode(message!.buffer.asUint8List());
          // Serve the bundled fonts so google_fonts finds them offline,
          // as the release app does.
          final fonts = [
            for (final f in Directory('assets/fonts').listSync())
              if (f.path.endsWith('.ttf'))
                'assets/fonts/${f.uri.pathSegments.last}',
          ];
          if (key == 'AssetManifest.json') {
            return ByteData.sublistView(utf8.encode(jsonEncode({
              for (final f in fonts) f: [f],
            })));
          }
          if (fonts.contains(key)) {
            return ByteData.sublistView(File(key).readAsBytesSync());
          }
          return null;
        });
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'onboardingCompleted': true,
      'glp_disclaimer_accepted': true,
      'glp_medication_id': 'tirzepatide',
      'glp_medication_label': 'Tirzepatide',
      'glp_current_dose_mg': 5.0,
      'notificationsEnabled': false,
    });
  });

  Widget wrap(
    AppDatabase db,
    Widget screen, {
    Locale locale = const Locale('en'),
    Key? scopeKey,
  }) {
    return ProviderScope(
      key: scopeKey,
      overrides: [
        databaseProvider.overrideWithValue(db),
        subscriptionProvider.overrideWith((_) => _TestSubscription()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: screen,
      ),
    );
  }

  testWidgets(
    'All 4 core GLP-1 screens render cleanly on 360px (empty & populated, EN/TR/DE/AR)',
    (tester) async {
      tester.view.physicalSize = const Size(360 * 2, 740 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());

      final now = DateTime.now();

      for (final populated in const [false, true]) {
        if (populated) {
          await db.insertInjection(
            GlpInjectionsCompanion(
              medicationId: const Value('tirzepatide'),
              brandLabel: const Value('Tirzepatide'),
              doseMg: const Value(5.0),
              site: const Value('abdomen_left'),
              injectedAt: Value(now.subtract(const Duration(days: 2))),
              notes: const Value('Smooth injection'),
            ),
          );
          await db.insertSymptomLog(
            SymptomLogsCompanion(
              loggedAt: Value(now),
              nausea: const Value(1),
              fatigue: const Value(2),
              constipation: const Value(0),
              reflux: const Value(1),
              headache: const Value(0),
              foodNoise: const Value(2),
              appetite: const Value(2),
              notes: const Value('Mild nausea after lunch'),
            ),
          );
          await db.insertMetric(
            BodyMetricsCompanion(
              weight: const Value(88.5),
              date: Value(now.subtract(const Duration(days: 14))),
            ),
          );
          await db.insertMetric(
            BodyMetricsCompanion(
              weight: const Value(85.2),
              date: Value(now),
            ),
          );
        }

        for (final locale in const [
          Locale('en'),
          Locale('tr'),
          Locale('de'),
          Locale('ar'),
        ]) {
          for (final screen in const [
            GlpTodayScreen(),
            GlpShotsScreen(),
            MealsScreen(),
            GlpProgressScreen(),
            GlpProfileScreen(),
          ]) {
            await tester.pumpWidget(
              wrap(
                db,
                screen,
                locale: locale,
                scopeKey: ValueKey('${populated}_${locale}_$screen'),
              ),
            );
            await tester.pump(const Duration(milliseconds: 250));
            final err = tester.takeException();
            expect(
              err,
              isNull,
              reason:
                  'Exception rendering $screen (populated=$populated) in $locale: $err',
            );
          }
        }
      }
    },
  );

  for (final severe in const [true, false]) {
    testWidgets('LogSymptomSheet safety prompt on save (severe: $severe)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());

      await tester.pumpWidget(
        wrap(
          db,
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showModalBottomSheet<bool>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const LogSymptomSheet(),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(LogSymptomSheet)),
      )!;
      final level = severe ? l10n.glp_sevSevere : l10n.glp_sevModerate;
      final nausea = find.ancestor(
        of: find.text(l10n.glp_symptomNausea),
        matching: find.byType(Row),
      ).first;
      final option = find.descendant(of: nausea, matching: find.text(level));
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pump();

      await tester.tap(find.text(l10n.common_save));
      // Drift completes outside fake time. Wait for the visible result of save.
      for (var attempt = 0; attempt < 100; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();
        if (severe
            ? find.text(l10n.glp_redFlagTitle).evaluate().isNotEmpty
            : find.byType(LogSymptomSheet).evaluate().isEmpty) {
          break;
        }
      }

      expect(find.text(l10n.glp_redFlagTitle), severe ? findsOneWidget : findsNothing);
      if (severe) {
        expect(find.byType(LogSymptomSheet), findsOneWidget);
        await tester.tap(find.text(l10n.common_ok));
        await tester.pumpAndSettle();
      }
      expect(find.byType(LogSymptomSheet), findsNothing);
      final logs = await tester.runAsync(db.getAllSymptomLogs);
      expect(logs!.single.nausea, severe ? 3 : 2);
    });
  }

  testWidgets('LogShotSheet & LogSymptomSheet render cleanly on 360px (EN/DE/AR)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360 * 2, 740 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(() async => db.close());

    for (final locale in const [Locale('en'), Locale('de'), Locale('ar')]) {
      for (final sheet in const [LogShotSheet(), LogSymptomSheet()]) {
        await tester.pumpWidget(
          wrap(
            db,
            Scaffold(body: sheet),
            locale: locale,
            scopeKey: ValueKey('${locale}_$sheet'),
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));
        final err = tester.takeException();
        expect(
          err,
          isNull,
          reason: 'Exception rendering $sheet in $locale: $err',
        );
      }
    }
  });

  testWidgets('GlpOnboardingScreen steps 1 through 5 require disclaimer acceptance', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360 * 2, 740 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(() async => db.close());

    await tester.pumpWidget(wrap(db, const GlpOnboardingScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    // Step 1 -> 2 -> 3 -> 4 -> 5
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byType(FilledButton));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull, reason: 'Failed at step ${i + 2}');
    }

    // On Step 5, start button must be disabled until disclaimer is accepted.
    final startButtonBefore = tester.widget<FilledButton>(
      find.byType(FilledButton),
    );
    expect(startButtonBefore.onPressed, isNull);

    // Scroll to and accept disclaimer checkbox.
    final checkbox = find.byType(CheckboxListTile);
    await tester.ensureVisible(checkbox);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(checkbox);
    await tester.pump();

    final startButtonAfter = tester.widget<FilledButton>(
      find.byType(FilledButton),
    );
    expect(startButtonAfter.onPressed, isNotNull);
  });

  test('GlpCompanionMood resolves all 6 states and every Lumi card WebP exists', () {
    for (final mood in GlpCompanionMood.values) {
      expect(
        File(mood.assetPath).existsSync(),
        isTrue,
        reason: 'Missing mascot asset: ${mood.assetPath}',
      );
    }
    for (final card in const [
      'assets/lumi_cards/card_dose.webp',
      'assets/lumi_cards/card_dose-light.webp',
      'assets/lumi_cards/card_levels.webp',
      'assets/lumi_cards/card_levels-light.webp',
      'assets/lumi_cards/card_protein.webp',
      'assets/lumi_cards/card_protein-light.webp',
      'assets/lumi_cards/card_fiber.webp',
      'assets/lumi_cards/card_fiber-light.webp',
      'assets/lumi_cards/card_water.webp',
      'assets/lumi_cards/card_water-light.webp',
      'assets/lumi_cards/card_weight.webp',
      'assets/lumi_cards/card_weight-light.webp',
      'assets/lumi_cards/card_doctor.webp',
      'assets/lumi_cards/card_doctor-light.webp',
      'assets/lumi_cards/card_privacy.webp',
      'assets/lumi_cards/card_privacy-light.webp',
      'assets/lumi_cards/card_lumi_happy.webp',
      'assets/lumi_cards/card_lumi_happy-light.webp',
      'assets/lumi_cards/card_lumi_celebrate.webp',
      'assets/lumi_cards/card_lumi_celebrate-light.webp',
      'assets/lumi_cards/card_lumi_hungry.webp',
      'assets/lumi_cards/card_lumi_hungry-light.webp',
      'assets/lumi_cards/card_lumi_resting.webp',
      'assets/lumi_cards/card_lumi_resting-light.webp',
      'assets/lumi_cards/card_lumi_shot_day.webp',
      'assets/lumi_cards/card_lumi_shot_day-light.webp',
      'assets/lumi_cards/sprite_dose.webp',
      'assets/lumi_cards/sprite_levels.webp',
      'assets/lumi_cards/sprite_protein.webp',
      'assets/lumi_cards/sprite_fiber.webp',
      'assets/lumi_cards/sprite_water.webp',
      'assets/lumi_cards/sprite_weight.webp',
      'assets/lumi_cards/sprite_doctor.webp',
      'assets/lumi_cards/sprite_privacy.webp',
    ]) {
      expect(File(card).existsSync(), isTrue, reason: 'Missing Lumi card: $card');
    }

    expect(
      GlpCompanionMood.resolve(
        hasLoggedShot: false,
        isShotDue: false,
        waterProgress: 1,
        proteinProgress: 1,
      ),
      GlpCompanionMood.shotDay,
    );
    expect(
      GlpCompanionMood.resolve(
        hasLoggedShot: true,
        isShotDue: false,
        waterProgress: 0.9,
        proteinProgress: 0.9,
        todaySymptom: SymptomLog(
          id: 1,
          loggedAt: DateTime.now(),
          nausea: 2,
          fatigue: 0,
          constipation: 0,
          reflux: 0,
          headache: 0,
          foodNoise: 1,
          appetite: 1,
          notes: '',
          createdAt: DateTime.now(),
        ),
      ),
      GlpCompanionMood.resting,
    );
    expect(
      GlpCompanionMood.resolve(
        hasLoggedShot: true,
        isShotDue: false,
        waterProgress: 0.85,
        proteinProgress: 0.85,
      ),
      GlpCompanionMood.celebrate,
    );
    expect(
      GlpCompanionMood.resolve(
        hasLoggedShot: true,
        isShotDue: false,
        waterProgress: 0.2,
        proteinProgress: 0.8,
      ),
      GlpCompanionMood.thirsty,
    );
    expect(
      GlpCompanionMood.resolve(
        hasLoggedShot: true,
        isShotDue: false,
        waterProgress: 0.6,
        proteinProgress: 0.2,
      ),
      GlpCompanionMood.hungry,
    );
    expect(
      GlpCompanionMood.resolve(
        hasLoggedShot: true,
        isShotDue: false,
        waterProgress: 0.6,
        proteinProgress: 0.6,
      ),
      GlpCompanionMood.happy,
    );
  });
}
