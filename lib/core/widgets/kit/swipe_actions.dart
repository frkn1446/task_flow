import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';

/// What a swipe in one direction does.
final class SwipeSide {
  const new({required this.label, required this.onSwipe, this.icon});

  final String label;
  final VoidCallback onSwipe;
  final AppIconData? icon;
}

/// Swipe actions of a list row. The row stays put: the list moves it when
/// the data changes. A side that is `null` does not move.
class SwipeActions extends StatelessWidget {
  const new({
    required this.id,
    required this.child,
    this.right,
    this.left,
    super.key,
  });

  /// Tells the rows of a list apart.
  final String id;

  /// Swiped to the right.
  final SwipeSide? right;

  /// Swiped to the left.
  final SwipeSide? left;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final direction = switch ((right != null, left != null)) {
      (true, true) => DismissDirection.horizontal,
      (true, false) => DismissDirection.startToEnd,
      (false, true) => DismissDirection.endToStart,
      _ => DismissDirection.none,
    };
    if (direction == DismissDirection.none) return child;
    return Dismissible(
      key: ValueKey('swipe:$id'),
      direction: direction,
      background: _Background(
        side: right,
        alignment: Alignment.centerLeft,
        color: colors.accent,
      ),
      secondaryBackground: _Background(
        side: left,
        alignment: Alignment.centerRight,
        color: colors.textSecondary,
      ),
      confirmDismiss: (direction) async {
        (direction == DismissDirection.startToEnd ? right : left)?.onSwipe();
        return false;
      },
      child: child,
    );
  }
}

class _Background extends StatelessWidget {
  const new({required this.side, required this.alignment, required this.color});

  final SwipeSide? side;
  final Alignment alignment;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: tokens.space.md),
      color: color.withValues(alpha: 0.14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (side?.icon case final icon?) ...[
            AppIcon(icon, size: 18, color: color),
            SizedBox(width: tokens.space.xs),
          ],
          Text(
            side?.label ?? '',
            style: tokens.typography.bodyStrong.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
