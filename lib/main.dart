import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'app.dart';
import 'features/glp/screens/glp_onboarding_screen.dart';
import 'core/config/build_config.dart';
import 'features/meals/providers/food_scan_provider.dart';
import 'services/analytics_service.dart';
import 'services/notification_service.dart';
import 'services/background_service.dart';
import 'services/revenue_cat_service.dart';
import 'services/admob_service.dart';
import 'services/widget_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in const [
      ('Outfit', 'assets/fonts/OFL-Outfit.txt'),
      ('Plus Jakarta Sans', 'assets/fonts/OFL-PlusJakartaSans.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        family,
      ], await rootBundle.loadString(file));
    }
  });

  // Android can destroy MainActivity while the system camera is open. Recover
  // the photo before building the router so the user returns to the analysis
  // screen instead of silently landing on the home tab.
  Uint8List? recoveredFoodImage;
  String? recoveredFoodImageMimeType;
  if (Platform.isAndroid && BuildConfig.isFoodScanEnabled) {
    try {
      final lostData = await ImagePicker().retrieveLostData();
      final files = lostData.files;
      final file =
          lostData.file ??
          (files != null && files.isNotEmpty ? files.first : null);
      if (file != null) {
        final bytes = await readFoodPhoto(file);
        recoveredFoodImage = bytes;
        recoveredFoodImageMimeType = detectImageMimeType(
          bytes,
          reportedMimeType: file.mimeType,
          path: file.path,
        );
      } else if (lostData.exception != null) {
        debugPrint('Could not recover camera photo: ${lostData.exception}');
      }
    } catch (e) {
      debugPrint('Lost camera photo recovery failed: $e');
    }
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // Read the small amount of state required to choose the first route. Optional
  // SDKs are deliberately started only after the first frame: a broken ads,
  // notifications, billing or widget plugin must never strand the app on its
  // native splash screen.
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 2),
    );
  } catch (error) {
    debugPrint('Startup preferences unavailable: $error');
  }
  NotificationService().setLocale(
    prefs?.getString('locale') ??
        WidgetsBinding.instance.platformDispatcher.locale.toLanguageTag(),
  );
  final onboardingCompleted =
      (prefs?.getBool('onboardingCompleted') ?? false) &&
      (prefs?.getBool('glp_disclaimer_accepted') ?? false);

  await Future.wait([
    _initializeCrashReporting(),
    if (Platform.isIOS && !onboardingCompleted)
      GlpOnboardingScreen.prepareArtwork().catchError((Object error) {
        debugPrint('Welcome art unavailable: $error');
      }),
  ]);

  runApp(
    ProviderScope(
      child: FastingApp(
        showOnboarding: !onboardingCompleted,
        recoveredFoodImage: recoveredFoodImage,
        recoveredFoodImageMimeType: recoveredFoodImageMimeType,
      ),
    ),
  );

  unawaited(_initializeOptionalServices());
}

Future<void> _initializeCrashReporting() async {
  if (BuildConfig.sentryDsn.isEmpty) return;
  try {
    await SentryFlutter.init((options) {
      options.dsn = BuildConfig.sentryDsn;
      options.sendDefaultPii = false;
      // Printed messages can quote user input; keep them on the device.
      options.enablePrintBreadcrumbs = false;
      options.tracesSampleRate = 0;
    }).timeout(const Duration(seconds: 2));
  } catch (error) {
    debugPrint('Crash reporting unavailable: $error');
  }
}

Future<void> _initializeOptionalServices() async {
  await _runOptional('analytics', AnalyticsService().initialize);
  await _runOptional(
    'orientation lock',
    () => SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
  );
  await _runOptional('notifications', NotificationService().initialize);
  // Clear legacy v1.x fasting timer state/notifications after the GLP-1
  // upgrade. Runs once, for every upgrader: a finished fast can still have an
  // eating-window or streak notification scheduled.
  await _runOptional('legacy fasting cleanup', () async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('legacy_fasting_cleaned') == true) return;
    if (prefs.getBool('fasting_active') == true) {
      await prefs.setBool('fasting_active', false);
      await BackgroundService().stopFastingTimer();
    }
    await NotificationService().cancelFastingNotifications();
    await NotificationService().cancelLegacyStreakNotification();
    await prefs.setBool('legacy_fasting_cleaned', true);
  });
  await _runOptional('purchases', RevenueCatService().initialize);

  // Ask for tracking only when this build can show ads; a prompt for
  // tracking the app never does is an App Review rejection.
  if (Platform.isIOS && AdmobService.hasAdUnits) {
    await Future.delayed(const Duration(milliseconds: 200));
    await _runOptional(
      'tracking authorization',
      AppTrackingTransparency.requestTrackingAuthorization,
    );
  }

  await _runOptional('ads', AdmobService().initialize);
  await _runOptional('home widget', WidgetService().initialize);
}

Future<void> _runOptional(
  String name,
  Future<dynamic> Function() initialize,
) async {
  try {
    await initialize().timeout(const Duration(seconds: 12));
  } catch (error) {
    debugPrint('Optional $name initialization failed: $error');
  }
}
