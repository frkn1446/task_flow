import 'dart:io';

import 'package:flutter/services.dart';
import 'package:task_flow/core/theme/fonts.dart';

/// Loads every embedded font (and Material icons) into the test engine so
/// widget and golden tests render real glyphs instead of the Ahem boxes
/// flutter_test uses for unknown families (ROADMAP 0.2.6).
Future<void> loadEmbeddedFonts() async {
  for (final font in AppFont.values) {
    final loader = FontLoader(font.family)
      ..addFont(rootBundle.load(font.asset));
    await loader.load();
  }
  // material_ui icons use the MaterialIcons family; the font ships with the
  // Flutter SDK (FLUTTER_ROOT is set by `flutter test`).
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  if (!icons.existsSync()) return;
  final bytes = ByteData.sublistView(icons.readAsBytesSync());
  await (FontLoader('MaterialIcons')..addFont(Future.value(bytes))).load();
}
