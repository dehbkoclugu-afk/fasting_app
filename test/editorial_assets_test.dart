import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every asset referenced in lib/ exists, with its light-mode pair', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final assetPattern = RegExp(
      r"assets/(?:images|lumi_cards|mascot|icons)/[A-Za-z0-9_./-]+\.(?:webp|png|jpg)",
    );
    final referenced = <String>{
      for (final file in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart') && !f.path.contains('timer')))
        ...assetPattern
            .allMatches(file.readAsStringSync())
            .map((m) => m.group(0)!),
    };

    expect(referenced, isNotEmpty);
    for (final asset in referenced) {
      expect(File(asset).existsSync(), isTrue, reason: 'Missing asset: $asset');
      final folder = asset.substring(0, asset.lastIndexOf('/') + 1);
      expect(pubspec, contains('- $folder'), reason: 'Folder not bundled: $folder');
      if (asset.startsWith('assets/images/editorial/')) {
        final dot = asset.lastIndexOf('.');
        final light = '${asset.substring(0, dot)}-light${asset.substring(dot)}';
        expect(File(light).existsSync(), isTrue, reason: 'Missing light artwork: $light');
      }
    }
  });

  test('manual meal entry offers at least twelve visual quick meals', () {
    final quickMealAssets = Directory('assets/images/editorial/v4/quick')
        .listSync()
        .whereType<File>()
        .where(
          (file) =>
              file.path.endsWith('.webp') &&
              !file.path.endsWith('-light.webp'),
        );

    expect(quickMealAssets.length, greaterThanOrEqualTo(12));
  });
}
