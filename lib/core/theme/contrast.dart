import 'package:material_ui/material_ui.dart';

/// WCAG contrast thresholds (DNT-11).
abstract final class Contrast {
  /// Normal text.
  static const text = 4.5;

  /// Large text (≥ 24 px, or ≥ 19 px bold) and information-carrying
  /// non-text elements.
  static const large = 3.0;
}

/// WCAG contrast ratio of two opaque colours (1.0 – 21.0).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Moves [color]'s HSL lightness the least possible amount (hue and
/// saturation stay) until its contrast with every colour in [against] is at
/// least [ratio]. [darken] picks the direction. Returns [color] unchanged
/// when it already passes.
Color ensureContrast(
  Color color,
  Iterable<Color> against, {
  required bool darken,
  double ratio = Contrast.text,
}) {
  final targets = against.toList();
  bool passes(Color c) => targets.every((t) => contrastRatio(c, t) >= ratio);
  if (passes(color)) return color;

  final hsl = HSLColor.fromColor(color);
  Color at(double lightness) =>
      hsl.withLightness(lightness.clamp(0.0, 1.0)).toColor();

  // The result is the passing colour nearest to [color]: bisect between the
  // original lightness (fails) and the extreme (black / white).
  var good = darken ? 0.0 : 1.0;
  var bad = hsl.lightness;
  for (var i = 0; i < 40; i++) {
    final mid = (good + bad) / 2;
    if (passes(at(mid))) {
      good = mid;
    } else {
      bad = mid;
    }
  }
  var result = at(good);
  // Rounding to 8-bit channels can land a hair under the threshold.
  var guard = 0;
  while (!passes(result) && guard++ < 200) {
    good += darken ? -0.001 : 0.001;
    result = at(good);
  }
  return result;
}

/// The accent colours derived from one reference accent (DNT-11).
class AccentSet {
  const new({
    required this.accent,
    required this.strong,
    required this.text,
    required this.onAccent,
    required this.onStrong,
  });

  /// Derives the set for [accent] on [background]. Light themes put white
  /// text on accent surfaces, dark themes put [ink] (the dark page colour).
  ///
  /// * `accent` — the approved reference colour: fills, bars, rings, icons.
  /// * `strong` — same hue, just far enough from white (light) or from
  ///   [ink] (dark) for 4.5:1 text: filled buttons and chips.
  /// * `text` — `strong` pushed further when needed so accent-coloured text
  ///   also reaches 4.5:1 on [background] and [surface].
  factory derive({
    required Color accent,
    required Color background,
    required Color surface,
    required Color ink,
  }) {
    final dark = background.computeLuminance() < 0.5;
    const white = Color(0xFFFFFFFF);
    final onAccent = dark ? ink : white;
    final strong = ensureContrast(accent, [onAccent], darken: !dark);
    final text = ensureContrast(strong, [background, surface], darken: !dark);
    return AccentSet(
      accent: accent,
      strong: strong,
      text: text,
      onAccent: onAccent,
      onStrong: onAccent,
    );
  }

  final Color accent;
  final Color strong;
  final Color text;
  final Color onAccent;
  final Color onStrong;
}
