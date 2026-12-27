import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The top of the run page: close, the name of the routine, "3/6" and the ⋯
/// menu.
class RunHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.position,
    required this.onMenu,
    super.key,
  });

  final String title;
  final String? position;

  /// `null` while there is nothing to choose: the routine is closed.
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.xs,
        tokens.space.xs,
        tokens.space.pageGutter,
        tokens.space.xs,
      ),
      child: Row(
        children: [
          Tappable(
            onTap: context.closeScreen,
            semanticLabel: l10n.runClose,
            child: AppIcon(AppIcons.close, color: tokens.colors.text),
          ),
          Expanded(
            child: Text(
              title,
              style: tokens.typography.heading,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (position != null) ...[
            SizedBox(width: tokens.space.xs),
            Text(position!, style: tokens.typography.meta),
          ],
          if (onMenu != null) ...[
            SizedBox(width: tokens.space.xs),
            AppIconButton(
              icon: AppIcons.more,
              onPressed: onMenu,
              semanticLabel: l10n.runMenu,
              size: 40,
              style: IconButtonStyle.soft,
            ),
          ],
        ],
      ),
    );
  }
}
