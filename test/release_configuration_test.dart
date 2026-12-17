import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('production release configuration', () {
    test('Android release declares network and notification permissions', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();

      expect(manifest, contains('android.permission.INTERNET'));
      expect(manifest, contains('android.permission.POST_NOTIFICATIONS'));
    });

    test('pull requests do not trigger duplicate push and PR builds', () {
      final workflow = File(
        '.github/workflows/android-build.yml',
      ).readAsStringSync();

      expect(workflow, contains("branches: ['main']"));
      expect(workflow, isNot(contains("branches: ['**']")));
    });

    test('signing material and release secrets stay ignored', () {
      final gitignore = File('.gitignore').readAsStringSync();

      expect(gitignore, contains('/android/key.properties'));
      expect(gitignore, contains('*.jks'));
      expect(gitignore, contains('*.keystore'));
      expect(gitignore, contains('/release.json'));
    });

    test('iOS Info.plist removes test AdMob ID and preserves Meta attribution', () {
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, isNot(contains('GADApplicationIdentifier')));
      expect(plist, isNot(contains('3940256099942544')));
      expect(plist, contains('FacebookAppID'));
      expect(plist, contains('FacebookClientToken'));
    });

    test('iOS PrivacyInfo.xcprivacy exists and is bundled in Xcode project', () {
      final manifest = File('ios/Runner/PrivacyInfo.xcprivacy');
      expect(manifest.existsSync(), isTrue);
      final contents = manifest.readAsStringSync();
      expect(contents, contains('NSPrivacyAccessedAPICategoryUserDefaults'));
      expect(contents, contains('NSPrivacyAccessedAPICategoryFileTimestamp'));

      final pbxproj = File(
        'ios/Runner.xcodeproj/project.pbxproj',
      ).readAsStringSync();
      expect(pbxproj, contains('PrivacyInfo.xcprivacy in Resources'));
    });

    test('Play Store short descriptions stay within 80-character limit', () {
      final files = Directory('store_metadata')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('app_store_') && f.path.endsWith('.txt'))
          .toList();
      expect(files, isNotEmpty);
      for (final file in files) {
        final lines = file.readAsLinesSync();
        expect(lines.length, greaterThan(7), reason: file.path);
        final shortDesc = lines[7];
        expect(
          shortDesc.length,
          lessThanOrEqualTo(80),
          reason: '${file.path} short description exceeds 80 chars: "$shortDesc"',
        );
      }
    });

    test('privacy policy discloses PostHog and root index exists', () {
      expect(File('index.html').existsSync(), isTrue);
      for (final path in const [
        'privacy/index.html',
        'legal_site/privacy/index.html',
      ]) {
        final html = File(path).readAsStringSync();
        expect(html, contains('PostHog'), reason: path);
        expect(html, contains('eu.i.posthog.com'), reason: path);
      }
    });
  });
}
