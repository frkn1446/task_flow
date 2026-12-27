import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

/// A labelled, quiet filled text box (at least 44 dp tall) for forms. The
/// editing itself is Flutter's `TextField` with every decoration switched
/// off; the label sits above, an optional [errorText] below in the danger
/// colour.
class AppTextField extends StatelessWidget {
  const new({
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofocus = false,
    this.focusNode,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;

  /// 1 = single line; more lines grow the box up to this many. Enter starts
  /// a new line then, unless [keyboardType] says otherwise.
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autofocus;

  /// Lets the owner see when the field is left.
  final FocusNode? focusNode;

  /// A widget (button) beside the input box, stretched to the box height.
  final Widget? trailing;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  Widget _withTrailing(ThemeTokens tokens, Widget box) {
    if (trailing == null) return box;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: box),
          SizedBox(width: tokens.space.xs),
          trailing!,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xxs),
            child: Text(label, style: tokens.typography.caption),
          ),
        _withTrailing(
          tokens,
          Container(
            constraints: BoxConstraints(minHeight: tokens.space.minTouch),
            padding: EdgeInsets.symmetric(horizontal: tokens.space.sm),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(tokens.radii.control),
              border: hasError
                  ? Border.all(
                      color: colors.danger,
                      width: tokens.borders.hairline,
                    )
                  : null,
            ),
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              focusNode: focusNode,
              minLines: 1,
              maxLines: maxLines,
              keyboardType:
                  keyboardType ??
                  (maxLines > 1 ? TextInputType.multiline : null),
              textInputAction: textInputAction,
              textCapitalization: textCapitalization,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: tokens.typography.body,
              cursorColor: colors.accentText,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: hint,
                hintStyle: tokens.typography.body.copyWith(
                  color: colors.textSecondary,
                ),
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(vertical: tokens.space.sm),
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: EdgeInsets.only(top: tokens.space.xxs),
            child: Text(
              errorText!,
              style: tokens.typography.caption.copyWith(color: colors.danger),
            ),
          ),
      ],
    );
  }
}
