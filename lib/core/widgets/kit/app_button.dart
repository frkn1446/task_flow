import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_colors.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// The kinds of button; each theme defines their colours (Belge's primary
/// is an outline, Akış's is the ink colour, ...).
enum ButtonKind {
  /// The main action ("Şimdi ne yapsam?").
  primary,

  /// An affirmative secondary action ("Yaptım").
  secondary,

  /// A quiet action ("Gerek yok").
  soft,

  /// A destructive action.
  danger,
}

/// A text button in the theme's shape and height. [small] gives the compact
/// size used inside rows; the hit area is still at least 44 dp.
class AppButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.kind = ButtonKind.primary,
    this.small = false,
    this.icon,
    this.expand = false,
    this.stretch = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final bool small;
  final AppIconData? icon;

  /// Fill the available width.
  final bool expand;

  /// Fill the height the parent gives (next to a text field).
  final bool stretch;

  ButtonColors _colors(ThemeTokens tokens) => switch (kind) {
    ButtonKind.primary => tokens.colors.primaryButton,
    ButtonKind.secondary => tokens.colors.secondaryButton,
    ButtonKind.soft => tokens.colors.softButton,
    ButtonKind.danger => ButtonColors(
      fill: tokens.colors.danger,
      foreground: tokens.colors.onDanger,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = _colors(tokens);
    final height = small
        ? tokens.structure.buttonSmallHeight
        : tokens.structure.buttonHeight;
    final radius = (small ? tokens.radii.chip : tokens.radii.button)
        .clamp(0, height / 2)
        .toDouble();
    final enabled = onPressed != null;
    final fontSize = small ? 12.0 : (height >= 44 ? 15.0 : 13.0);
    final textStyle = tokens.typography.bodyStrong.copyWith(
      fontSize: fontSize,
      color: colors.foreground,
    );
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          AppIcon(icon!, size: fontSize + 2, color: colors.foreground),
          SizedBox(width: tokens.space.xxs + 2),
        ],
        Flexible(
          child: Text(
            label,
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
    final visual = Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        padding: EdgeInsets.symmetric(
          horizontal: small ? tokens.space.sm : tokens.space.md - 2,
        ),
        decoration: BoxDecoration(
          color: colors.fill,
          borderRadius: BorderRadius.circular(radius),
          border: colors.border == null
              ? null
              : Border.all(
                  color: colors.border!,
                  width: tokens.borders.hairline,
                ),
        ),
        // Centred, but only as wide as its content unless it expands: a
        // Container with an alignment would fill any bounded width (a Wrap).
        child: Center(widthFactor: expand ? null : 1, child: content),
      ),
    );
    return Tappable(
      onTap: onPressed,
      semanticLabel: label,
      stretch: stretch,
      child: expand ? SizedBox(width: double.infinity, child: visual) : visual,
    );
  }
}

/// How an [AppIconButton] is filled.
enum IconButtonStyle {
  /// The timer button colours of the theme.
  timer,

  /// Outline only (play button of a row).
  outline,

  /// Quiet fill.
  soft,
}

/// A round (or softly square, per theme) button holding one icon.
class AppIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.size = 40,
    this.style = IconButtonStyle.timer,
    this.filledIcon = false,
    super.key,
  });

  final AppIconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final double size;
  final IconButtonStyle style;

  /// Pause and play glyphs are solid shapes; line icons use the stroke.
  final bool filledIcon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final (fill, foreground, border) = switch (style) {
      IconButtonStyle.timer => (
        colors.timerButton,
        colors.onTimerButton,
        colors.timerBorder == null ? null : colors.controlBorder,
      ),
      IconButtonStyle.outline => (
        colors.surface,
        colors.text,
        colors.controlBorder,
      ),
      IconButtonStyle.soft => (colors.surfaceMuted, colors.text, null),
    };
    final radius = tokens.radii.chip.clamp(0, size / 2).toDouble();
    return Tappable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
          border: border == null
              ? null
              : Border.all(color: border, width: tokens.borders.hairline),
        ),
        child: AppIcon(icon, size: size * 0.42, color: foreground),
      ),
    );
  }
}
