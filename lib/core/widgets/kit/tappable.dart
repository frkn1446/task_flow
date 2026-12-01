import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

/// The one tap target of the component kit: a transparent hit area of at
/// least 44 dp (DESIGN §6 rule 6) around a smaller visual, with button
/// semantics. Components use it instead of raw gesture detectors, so the
/// touch-size test (ROADMAP 0.4.6) can check every tappable at once.
class Tappable extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.selected,
    this.minSize,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Spoken label; when null the child's own text is used.
  final String? semanticLabel;
  final bool? selected;

  /// Hit area; defaults to the theme's `minTouch` (44 dp).
  final double? minSize;

  @override
  Widget build(BuildContext context) {
    final min = minSize ?? context.tokens.space.minTouch;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: semanticLabel,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: min, minHeight: min),
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );
  }
}
