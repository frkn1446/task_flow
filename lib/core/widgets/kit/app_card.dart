import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// A surface that groups one thing (DESIGN §6): rounded to the theme's card
/// radius, lifted by the theme's card shadow, or outlined where the theme
/// has none. [stripe] marks the left edge, e.g. with a project colour.
class AppCard extends StatelessWidget {
  const new({
    required this.child,
    this.stripe,
    this.selected = false,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.padding,
    this.margin,
    super.key,
  });

  final Widget child;
  final Color? stripe;

  /// Outlined with the accent (the open item of a two-pane layout).
  final bool selected;

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Spoken name of a tappable card.
  final String? semanticLabel;

  /// Defaults to the density's card padding on all sides.
  final EdgeInsetsGeometry? padding;

  /// Defaults to `xs` below.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final radius = BorderRadius.circular(tokens.radii.card);
    Widget content = Padding(
      padding: padding ?? EdgeInsets.all(tokens.space.cardPadding),
      child: child,
    );
    if (stripe != null) {
      content = Stack(
        children: [
          Padding(padding: const EdgeInsets.only(left: 4), child: content),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4,
            child: ColoredBox(color: stripe!),
          ),
        ],
      );
    }
    final card = Container(
      width: double.infinity,
      margin: margin ?? EdgeInsets.only(bottom: tokens.space.xs),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: radius,
        boxShadow: tokens.cardShadow,
      ),
      // Drawn over the content so the stripe cannot cover the outline.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: selected
            ? Border.all(color: colors.accentStrong, width: 1.5)
            : tokens.cardShadow.isEmpty
            ? Border.all(color: colors.divider, width: tokens.borders.hairline)
            : null,
      ),
      child: ClipRRect(borderRadius: radius, child: content),
    );
    if (onTap == null && onLongPress == null) return card;
    return Tappable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      minSize: 1,
      selected: selected,
      child: card,
    );
  }
}
