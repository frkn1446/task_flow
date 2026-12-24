import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// A line that opens another page: its name and an arrow.
class LinkRow extends StatelessWidget {
  const new({
    required this.label,
    required this.onTap,
    this.icon,
    this.count,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final AppIconData? icon;

  /// A quiet number in front of the arrow.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tappable(
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: tokens.space.minTouch,
          minWidth: double.infinity,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: tokens.space.sm),
          child: Row(
            children: [
              if (icon != null) ...[
                AppIcon(icon!, size: 20, color: tokens.colors.textSecondary),
                SizedBox(width: tokens.space.sm),
              ],
              Expanded(child: Text(label, style: tokens.typography.bodyStrong)),
              if (count != null) ...[
                Text(count!, style: tokens.typography.meta),
                SizedBox(width: tokens.space.xs),
              ],
              AppIcon(
                AppIcons.chevronRight,
                size: 18,
                color: tokens.colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
