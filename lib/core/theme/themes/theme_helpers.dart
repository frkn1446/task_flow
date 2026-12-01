import 'package:material_ui/material_ui.dart';

/// Opaque colour from a `0xRRGGBB` value.
Color rgb(int value) => Color(0xFF000000 | value);

/// [value] (`0xRRGGBB`) at [opacity] (0–1), for shadows and scrims.
Color rgba(int value, double opacity) =>
    Color(0xFF000000 | value).withValues(alpha: opacity);

/// Fully transparent (no fill).
const clear = Color(0x00000000);

/// Project colour palette shared by all themes (DESIGN §6 "proje renk
/// paleti"); themes pick by index so a project keeps its colour.
final List<Color> projectPaletteLight = [
  rgb(0x3B6FF5),
  rgb(0x0F766E),
  rgb(0x7C3AED),
  rgb(0xC2410C),
  rgb(0xD946A8),
  rgb(0x4D7C0F),
  rgb(0x0E7490),
  rgb(0xB45309),
];

/// Same hues, lifted for dark backgrounds.
final List<Color> projectPaletteDark = [
  rgb(0x6B93FF),
  rgb(0x2DD4BF),
  rgb(0xA78BFA),
  rgb(0xFB923C),
  rgb(0xF472B6),
  rgb(0xA3E635),
  rgb(0x22D3EE),
  rgb(0xFBBF24),
];
