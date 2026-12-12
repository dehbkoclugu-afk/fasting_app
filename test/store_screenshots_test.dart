import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fasting_app/core/constants/glp_medications.dart';
import 'package:fasting_app/core/router/app_router.dart';
import 'package:fasting_app/core/theme/app_theme.dart';
import 'package:fasting_app/core/theme/app_typography.dart';
import 'package:fasting_app/core/theme/app_colors.dart';
import 'package:fasting_app/data/database/app_database.dart';
import 'package:fasting_app/features/glp/providers/glp_provider.dart';
import 'package:fasting_app/features/glp/widgets/log_symptom_sheet.dart';
import 'package:fasting_app/features/meals/providers/meal_provider.dart';
import 'package:fasting_app/features/paywall/providers/subscription_provider.dart';
import 'package:fasting_app/features/profile/providers/settings_provider.dart';
import 'package:fasting_app/features/timer/providers/water_provider.dart';
import 'package:fasting_app/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> seed(AppDatabase db, AppLocalizations strings) async {
  final now = DateTime.now();
  await db.transaction(() async {
    for (var age = 41; age >= 0; age--) {
      final day = DateTime(now.year, now.month, now.day - age);
      final week = (41 - age) ~/ 7;
      if (age % 7 == 2) {
        await db.insertInjection(
          GlpInjectionsCompanion(
            injectedAt: Value(day.add(const Duration(hours: 9))),
            site: Value(InjectionSite.subcutaneousSites[week].key),
            medicationId: const Value('tirzepatide'),
            brandLabel: const Value('Tirzepatide'),
            doseMg: const Value(5),
          ),
        );
      }
      if (age % 3 == 0) {
        await db.insertMetric(
          BodyMetricsCompanion(
            date: Value(day),
            weight: Value(82.1 + age * .045 + math.sin(age) * .14),
          ),
        );
      }
      await db.insertSymptomLog(
        SymptomLogsCompanion(
          loggedAt: Value(day),
          foodNoise: Value(1 + age % 3),
          appetite: Value(2 + age % 2),
          nausea: Value(age % 4 == 1 ? 1 : 0),
        ),
      );
      for (final (index, name) in [
        strings.recipe_yogurtBowl,
        strings.recipe_avocadoToast,
        if (age > 0) strings.recipe_oatSmoothie,
      ].indexed) {
        await db.insertMeal(
          MealsCompanion.insert(
            name: name,
            calories: 345 + 55 * index,
            protein: 23.0 + index * 4 + age % 3,
            carbs: 40.0 + index,
            fat: 10.0 + index,
            fiber: Value(5.0 + index),
            mealType: ['breakfast', 'lunch', 'snack'][index],
            dateTime_: day.add(Duration(hours: 8 + index * 4)),
          ),
        );
      }
      for (var glass = 0; glass < 5 + age % 3; glass++) {
        await db.insertWater(
          WaterIntakeCompanion(
            amountMl: const Value(250),
            date: Value(day.add(Duration(hours: 7 + glass * 2))),
          ),
        );
      }
    }
  });
}

Future<void> loadAssets() async {
  final assets = Directory('build/unit_test_assets');
  final fonts = Directory('assets/fonts')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.ttf'))
      .map((f) => 'assets/fonts/${f.uri.pathSegments.last}')
      .toList();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMessageHandler('flutter/assets', (message) async {
        final key = utf8.decode(message!.buffer.asUint8List());
        if (key == 'AssetManifest.json') {
          return ByteData.sublistView(
            utf8.encode(
              jsonEncode({
                for (final f in fonts) f: [f],
              }),
            ),
          );
        }
        final file = File('${assets.path}/$key');
        return file.existsSync()
            ? ByteData.sublistView(file.readAsBytesSync())
            : null;
      });
  final manifest =
      jsonDecode(File('${assets.path}/FontManifest.json').readAsStringSync())
          as List;
  for (final entry in manifest) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in entry['fonts']) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

// flutter_tester disables system font discovery. Supply the host's real
// script fallback explicitly while retaining Lumi's primary font families.
final loadedFallbacks = <String>{};
String fallbackFor(Locale locale) => switch (locale.languageCode) {
  'zh' => 'msyh.ttc',
  'ja' => 'YuGothM.ttc',
  'ko' => 'malgun.ttf',
  'hi' => 'Nirmala.ttc',
  'th' => 'LeelawUI.ttf',
  _ => 'segoeui.ttf',
};

Future<void> loadFallback(Locale locale) async {
  final name = fallbackFor(locale);
  if (!loadedFallbacks.add(name)) return;
  final folder =
      Platform.environment['LUMI_FALLBACK_FONTS_DIR'] ??
      '${Platform.environment["WINDIR"]}/Fonts';
  final font = File('$folder/$name');
  await ui.loadFontFromList(font.readAsBytesSync(), fontFamily: name);
}

ThemeData captureTheme(ThemeData theme, Locale locale) {
  final families = [fallbackFor(locale)];
  TextStyle? fallback(TextStyle? style) =>
      style?.copyWith(fontFamilyFallback: families);
  ButtonStyle? button(ButtonStyle? style) => style?.copyWith(
    textStyle: WidgetStateProperty.resolveWith(
      (states) => fallback(style.textStyle?.resolve(states)),
    ),
  );
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamilyFallback: families),
    primaryTextTheme: theme.primaryTextTheme.apply(
      fontFamilyFallback: families,
    ),
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: fallback(theme.appBarTheme.titleTextStyle),
    ),
    inputDecorationTheme: theme.inputDecorationTheme.copyWith(
      labelStyle: fallback(theme.inputDecorationTheme.labelStyle),
      hintStyle: fallback(theme.inputDecorationTheme.hintStyle),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: button(theme.filledButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button(theme.outlinedButtonTheme.style),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button(theme.elevatedButtonTheme.style),
    ),
    textButtonTheme: TextButtonThemeData(
      style: button(theme.textButtonTheme.style),
    ),
  );
}

Future<void> writePng(ui.Image image, File file) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

Future<void> frame(
  ui.Image screen,
  String headline,
  Locale locale,
  bool dark,
  File file,
) async {
  final width = screen.width.toDouble();
  final height = screen.height.toDouble();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawColor(
    dark ? AppColors.darkCard : AppColors.lightBg,
    BlendMode.src,
  );
  const factor = .78;
  final device = Rect.fromLTWH(
    width * (1 - factor) / 2,
    height * .19,
    width * factor,
    height * factor,
  );
  final outline = RRect.fromRectAndRadius(
    device,
    Radius.circular(width * .032),
  );
  canvas.drawRRect(
    outline.inflate(width * .005),
    Paint()
      ..color = dark ? AppColors.darkTextSecondary : AppColors.lightTextPrimary,
  );
  canvas.save();
  canvas.clipRRect(outline, doAntiAlias: true);
  canvas.drawImageRect(
    screen,
    Rect.fromLTWH(0, 0, width, height),
    device,
    Paint()..filterQuality = FilterQuality.high,
  );
  canvas.restore();
  final rtl = ['ar', 'he'].contains(locale.languageCode);
  final title = TextPainter(
    text: TextSpan(
      text: headline,
      style: AppTypography.displayStyle(
        fontSize: width * .066,
        height: 1.07,
        fontWeight: FontWeight.w700,
        color: dark ? AppColors.darkTextPrimary : AppColors.primaryDark,
      ).copyWith(fontFamilyFallback: [fallbackFor(locale)]),
    ),
    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
    textAlign: TextAlign.center,
    locale: locale,
  )..layout(maxWidth: width * .90);
  title.paint(
    canvas,
    Offset((width - title.width) / 2, (device.top - title.height) / 2),
  );
  title.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(screen.width, screen.height);
  try {
    await writePng(image, file);
  } finally {
    image.dispose();
    picture.dispose();
  }
}

void main() {
  final output = Platform.environment['LUMI_STORE_SCREENSHOTS_DIR'];
  if (output == null || output.isEmpty) {
    test(
      'Store screenshot capture is opt-in',
      () {},
      skip: 'Set LUMI_STORE_SCREENSHOTS_DIR to capture.',
    );
    return;
  }
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await loadAssets();
  });
  final filter = Platform.environment['LUMI_SCREENSHOT_LOCALES']?.split(',');
  const first = ['en', 'tr', 'de', 'es', 'fr', 'pt_BR', 'it', 'ja'];
  final locales = {
    for (final l in AppLocalizations.supportedLocales) l.toString(): l,
  };
  for (final tag in {...first, ...locales.keys}) {
    if (filter != null && !filter.contains(tag)) continue;
    for (final platform in ['ios', 'android']) {
      for (final mode in ThemeMode.values.where((m) => m != ThemeMode.system)) {
        testWidgets(
          '$platform $tag ${mode.name}',
          (tester) async {
            final ios = platform == 'ios';
            debugDefaultTargetPlatformOverride = ios
                ? TargetPlatform.iOS
                : TargetPlatform.android;
            final ratio = ios ? 3.0 : 2.25;
            tester.view.devicePixelRatio = ratio;
            tester.view.physicalSize = ios
                ? const Size(1320, 2868)
                : const Size(1080, 1920);
            final locale = locales[tag]!;
            await tester.runAsync(() => loadFallback(locale));
            final strings = await AppLocalizations.delegate.load(locale);
            SharedPreferences.setMockInitialValues({
              'glp_medication_id': 'tirzepatide',
              'glp_medication_label': 'Tirzepatide',
              'glp_current_dose_mg': 5.0,
              'notificationsEnabled': false,
            });
            final db = AppDatabase.forTesting(NativeDatabase.memory());
            final router = AppRouter.router(showOnboarding: false);
            final boundary = GlobalKey();
            try {
              await tester.runAsync(() => seed(db, strings));

              final providers = ProviderContainer(
                overrides: [
                  databaseProvider.overrideWithValue(db),
                  subscriptionProvider.overrideWith(
                    (_) => SubscriptionNotifier(
                      initialState: const SubscriptionState(isPremium: true),
                    ),
                  ),
                ],
              );
              addTearDown(providers.dispose);
              await tester.runAsync(() async {
                await providers.read(settingsProvider.notifier).ready;
                await providers.read(glpProvider.notifier).loadAll();
                await providers.read(mealProvider.notifier).loadToday();
                await providers.read(waterProvider.notifier).loadToday();
              });
              await tester.pumpWidget(
                UncontrolledProviderScope(
                  container: providers,
                  child: RepaintBoundary(
                    key: boundary,
                    child: MaterialApp.router(
                      routerConfig: router,
                      locale: locale,
                      supportedLocales: AppLocalizations.supportedLocales,
                      localizationsDelegates:
                          AppLocalizations.localizationsDelegates,
                      theme: captureTheme(AppTheme.light, locale),
                      darkTheme: captureTheme(AppTheme.dark, locale),
                      themeMode: mode,
                      debugShowCheckedModeBanner: false,
                    ),
                  ),
                ),
              );
              await tester.pump();
              for (final (name, path) in [
                ('01_today', '/today'),
                ('02_shots', '/shots'),
                ('03_progress', '/progress'),
                ('04_meals', '/meals'),
                ('05_check_in', '/today'),
                ('06_water', '/water-tracker'),
              ]) {
                if (name == '06_water') {
                  Navigator.of(
                    tester.element(find.byType(LogSymptomSheet)),
                  ).pop();
                  await tester.pump();
                  await tester.pump(const Duration(milliseconds: 500));
                  expect(find.byType(LogSymptomSheet), findsNothing);
                }
                router.go(path);
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 500));
                await tester.pump(const Duration(milliseconds: 500));
                if (name == '05_check_in') {
                  final action = find.text(strings.glp_checkInBtn).first;
                  await tester.ensureVisible(action);
                  await tester.tap(action);
                  await tester.pump();
                  await tester.pump(const Duration(milliseconds: 500));
                  expect(find.byType(LogSymptomSheet), findsOneWidget);
                }
                // Image decoding completes on the engine thread, outside fake time.
                for (
                  var attempt = 0;
                  attempt < 80 &&
                      PaintingBinding.instance.imageCache.pendingImageCount > 0;
                  attempt++
                ) {
                  await tester.runAsync(
                    () =>
                        Future<void>.delayed(const Duration(milliseconds: 25)),
                  );
                  await tester.pump();
                }
                expect(
                  PaintingBinding.instance.imageCache.pendingImageCount,
                  0,
                );
                await tester.pump(const Duration(milliseconds: 500));
                final render =
                    boundary.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary;
                await tester.runAsync(() async {
                  final image = await render.toImage(pixelRatio: ratio);
                  try {
                    final dark = mode == ThemeMode.dark;
                    final file = File(
                      '$output/raw/$platform/$tag/${mode.name}/$name.png',
                    );
                    await writePng(image, file);
                    final headline = [
                      strings.glp_dailyEssentialsTitle,
                      strings.glp_siteRotationTitle,
                      strings.glp_estLevelCurveTitle,
                      strings.meals_todayMeals,
                      strings.glp_symptomCheckInTitle,
                      strings.water_tracker,
                    ][int.parse(name.substring(0, 2)) - 1];
                    await frame(
                      image,
                      headline,
                      locale,
                      dark,
                      File(
                        '$output/$platform/$tag/${dark ? "dark/" : ""}$name.png',
                      ),
                    );
                  } finally {
                    image.dispose();
                  }
                });
              }
            } finally {
              await tester.pumpWidget(const SizedBox());
              router.dispose();
              await tester.runAsync(db.close);
              tester.view.reset();
              debugDefaultTargetPlatformOverride = null;
            }
          },
          timeout: const Timeout(Duration(minutes: 4)),
        );
      }
    }
  }
}
