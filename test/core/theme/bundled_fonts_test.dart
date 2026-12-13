import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Register each local font directly, without a runtime manifest lookup.
void main() {
  test('Outfit and Plus Jakarta Sans weights are bundled', () {
    const variants = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
    final files = [
      for (final v in [...variants, 'Black']) 'Outfit-$v.ttf',
      // Plus Jakarta Sans stops at 800; the nearest weight for w900 is ExtraBold.
      for (final v in variants) 'PlusJakartaSans-$v.ttf',
      'OFL-Outfit.txt',
      'OFL-PlusJakartaSans.txt',
    ];
    final spec = File('pubspec.yaml').readAsStringSync();
    for (final f in files) {
      expect(spec, contains('assets/fonts/$f'));
      expect(File('assets/fonts/$f').existsSync(), isTrue, reason: f);
    }
    expect(spec, contains('family: Outfit'));
    expect(spec, contains('family: PlusJakartaSans'));
  });
}
