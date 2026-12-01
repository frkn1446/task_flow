import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// A row of the theme project-palette colours; the selected one carries a
/// check. [selected] and the callback use palette indexes, so a project keeps
/// its colour when the theme changes (DATA_MODEL `projects.color`).
class ColorSwatchRow extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onChanged,
    required this.colorLabel,
    super.key,
  });

  /// Caption above the swatches.
  final String label;
  final int? selected;
  final ValueChanged<int> onChanged;

  /// Spoken name of swatch number `index + 1` ("Renk 3").
  final String Function(int number) colorLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = tokens.projectPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: tokens.typography.caption),
        SizedBox(height: tokens.space.xxs),
        Wrap(
          children: [
            for (var i = 0; i < palette.length; i++)
              Tappable(
                onTap: () => onChanged(i),
                semanticLabel: colorLabel(i + 1),
                selected: i == selected,
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette[i],
                    shape: BoxShape.circle,
                  ),
                  child: i == selected
                      ? AppIcon(
                          AppIcons.check,
                          size: 16,
                          color: tokens.colors.background,
                          stroke: 2.6,
                        )
                      : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
