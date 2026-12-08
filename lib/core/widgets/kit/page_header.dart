import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

/// The title line of a tab: the same size and the same space around it on
/// every tab, with its actions at the end.
class PageHeader extends StatelessWidget {
  const new(
    this.title, {
    this.actions = const [],
    this.gutter,
    this.titleKey,
    super.key,
  });

  final String title;
  final Key? titleKey;
  final List<Widget> actions;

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
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  key: titleKey,
                  style: tokens.typography.display,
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
