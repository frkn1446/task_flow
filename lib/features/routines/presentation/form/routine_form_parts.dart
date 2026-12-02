import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';

/// A tappable form row: a caption above a quiet box that shows [value]
/// (a date, a project). An optional [onClear] adds a small clear chip.
class FieldRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
    this.clearLabel,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  /// Text of the clear chip; shown only with [onClear].
  final String? clearLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: tokens.space.xxs),
          child: Text(label, style: tokens.typography.caption),
        ),
        Row(
          children: [
            Expanded(
              child: Tappable(
                onTap: onTap,
                semanticLabel: '$label: $value',
                minSize: 1,
                child: Container(
                  constraints: BoxConstraints(minHeight: tokens.space.minTouch),
                  padding: EdgeInsets.symmetric(horizontal: tokens.space.sm),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: tokens.colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(tokens.radii.control),
                  ),
                  child: Text(value, style: tokens.typography.body),
                ),
              ),
            ),
            if (onClear != null && clearLabel != null) ...[
              SizedBox(width: tokens.space.xs),
              AppChip(clearLabel!, onTap: onClear),
            ],
          ],
        ),
      ],
    );
  }
}

/// A label with an [AppSwitch] at the end.
class SwitchRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.space.minTouch),
      child: Row(
        children: [
          Expanded(child: Text(label, style: tokens.typography.body)),
          SizedBox(width: tokens.space.sm),
          AppSwitch(value: value, onChanged: onChanged, semanticLabel: label),
        ],
      ),
    );
  }
}
