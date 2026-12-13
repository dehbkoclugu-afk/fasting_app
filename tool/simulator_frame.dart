import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fasting_app/main.dart' as lumi;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// Simulator only. Capture the Flutter frame independently of CoreSimulator.
void main() {
  lumi.main();
  Timer(const Duration(seconds: 20), () async {
    final binding = WidgetsBinding.instance;
    final file = File('${Directory.systemTemp.path}/frame.txt');
    final tree = binding.rootElement?.toStringDeep() ?? '';
    file.writeAsStringSync(
      'state=${binding.lifecycleState} onboarding=${tree.contains("GlpOnboardingScreen")} rendered=${binding.firstFrameRasterized}',
    );
    final view = binding.renderViews.first;
    final layer = view.debugLayer as OffsetLayer;
    final image = await layer.toImage(
      Offset.zero & view.flutterView.physicalSize,
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data != null) {
      File(
        '${Directory.systemTemp.path}/frame.png',
      ).writeAsBytesSync(data.buffer.asUint8List());
    }
  });
}
