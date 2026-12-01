import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// A small label: neutral, accent, or one of the theme's four soft colour
/// families ([tonalIndex]). Corner shape follows the theme (pill, or the
/// soft rectangle of Belge).
class AppChip extends StatelessWidget {
  const new(
    this.label, {
    this.tonalIndex,
    this.accent = false,
    this.onTap,
    super.key,
  });

  final String label;

  /// 0–3: use that soft colour family.
  final int? tonalIndex;

  /// Accent fill instead of neutral.
  final bool accent;

  /// Makes the chip tappable (hit area 44 dp).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final tone = tonalIndex == null
        ? null
        : colors.tonals[tonalIndex! % colors.tonals.length];
    final fill = accent
        ? colors.accentStrong
        : (tone?.background ?? colors.surfaceMuted);
    final foreground = accent
        ? colors.onAccentStrong
        : (tone?.text ?? colors.text);
    final chip = Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.radii.chip >= 100
            ? tokens.space.sm
            : tokens.space.xs - 2,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(tokens.radii.chip),
      ),
      child: Text(
        label,
        style: tokens.typography.caption.copyWith(color: foreground),
      ),
    );
    if (onTap == null) return chip;
    return Tappable(
      onTap: onTap,
      semanticLabel: label,
      selected: accent,
      child: chip,
    );
  }
}
