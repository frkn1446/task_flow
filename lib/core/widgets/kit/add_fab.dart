import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// The floating "+" (quick add): size, corner radius, colours and shadow
/// follow the theme (a rounded square in Sade, a circle in Akış, ...).
class AddFab extends StatelessWidget {
  const new({required this.onPressed, required this.label, super.key});

  final VoidCallback? onPressed;

  /// Accessibility label ("Ekle").
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final size = tokens.structure.fabSize;
    return Tappable(
      onTap: onPressed,
      semanticLabel: label,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.fab,
          borderRadius: BorderRadius.circular(tokens.radii.fab),
          border: colors.fabBorder == null
              ? null
              : Border.all(
                  color: colors.fabBorder!,
                  width: tokens.borders.hairline,
                ),
          boxShadow: tokens.fabShadow,
        ),
        child: AppIcon(
          AppIcons.add,
          size: 22,
          color: colors.onFab,
          stroke: 2.4,
        ),
      ),
    );
  }
}
