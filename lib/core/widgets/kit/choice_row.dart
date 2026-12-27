import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/kit/app_chip.dart';

/// One option of a [ChoiceRow].
class Choice<T> {
  const new(this.value, this.label);

  final T value;
  final String label;
}

/// A single-choice selector: a wrapped row of chips, the selected one in the
/// accent colour (ROADMAP 1.1 forms: type, status, pick mode).
class ChoiceRow<T> extends StatelessWidget {
  const new({
    required this.label,
    required this.choices,
    required this.selected,
    required this.onChanged,
    this.showLabel = true,
    super.key,
  });

  /// Caption above the chips.
  final String label;
  final List<Choice<T>> choices;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Off when the box around it already carries the same title; screen
  /// readers still hear [label].
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      container: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showLabel) ...[
            Text(label, style: tokens.typography.caption),
            SizedBox(height: tokens.space.xxs),
          ],
          Wrap(
            spacing: tokens.space.xs,
            children: [
              for (final choice in choices)
                AppChip(
                  choice.label,
                  accent: choice.value == selected,
                  onTap: () => onChanged(choice.value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
