import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// google_fonts uses a bundled `Family-Variant.ttf` before fetching it over
/// the network, so every weight the theme uses must ship in assets/fonts/.
void main() {
  test('Outfit and Plus Jakarta Sans weights are bundled', () {
    const variants = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
    final files = [
      for (final v in [...variants, 'Black']) 'Outfit-$v.ttf',
      // Plus Jakarta Sans stops at 800; google_fonts maps w900 to ExtraBold.
      for (final v in variants) 'PlusJakartaSans-$v.ttf',
      'OFL-Outfit.txt',
      'OFL-PlusJakartaSans.txt',
    ];
    for (final f in files) {
      expect(File('assets/fonts/$f').existsSync(), isTrue, reason: f);
    }
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('- assets/fonts/'),
    );
  });
}
