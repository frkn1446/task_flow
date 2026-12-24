import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The title line of a tab or of a page opened from one: the same size and
/// the same space around it everywhere, with its actions at the end.
class PageHeader extends StatelessWidget {
  const new(
    this.title, {
    this.actions = const [],
    this.gutter,
    this.titleKey,
    this.onBack,
    super.key,
  });

  final String title;
  final Key? titleKey;
  final List<Widget> actions;

  /// A page that is not a tab leads back with an arrow before the title.
  final VoidCallback? onBack;

  /// Side padding; the theme's page margin unless the parent already has one.
  final double? gutter;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final side = gutter ?? tokens.space.pageGutter;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        tokens.space.md,
        side,
        tokens.space.sm,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.space.minTouch),
        child: Row(
          children: [
            if (onBack != null)
              Tappable(
                onTap: onBack,
                semanticLabel: AppLocalizations.of(context).runClose,
                child: Padding(
                  padding: EdgeInsets.only(right: tokens.space.sm),
                  child: AppIcon(
                    AppIcons.chevronLeft,
                    color: tokens.colors.text,
                  ),
                ),
              ),
            Expanded(
              child: Semantics(
                header: true,
                // One word beside buttons: with large text it gets smaller
                // rather than broken in the middle.
                child: onBack == null
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          title,
                          key: titleKey,
                          style: tokens.typography.display,
                        ),
                      )
                    : Text(
                        title,
                        key: titleKey,
                        style: tokens.typography.heading,
                      ),
              ),
            ),
            for (final action in actions) ...[
              SizedBox(width: tokens.space.xs),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
