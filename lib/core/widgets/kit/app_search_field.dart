import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';

/// A quiet filled search box with a leading magnifier and a clear button,
/// at least 44 dp tall. The text editing itself is Flutter's `TextField`
/// with every decoration switched off.
class AppSearchField extends StatefulWidget {
  const new({
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
    super.key,
  });

  final String hint;

  /// Accessibility label of the clear button.
  final String clearLabel;
  final ValueChanged<String> onChanged;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    return Container(
      constraints: BoxConstraints(minHeight: tokens.space.minTouch),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(tokens.radii.control),
      ),
      padding: EdgeInsets.only(left: tokens.space.sm),
      child: Row(
        children: [
          AppIcon(AppIcons.search, size: 20, color: colors.textSecondary),
          SizedBox(width: tokens.space.xs),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              style: tokens.typography.body,
              cursorColor: colors.accentText,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: widget.hint,
                hintStyle: tokens.typography.body.copyWith(
                  color: colors.textSecondary,
                ),
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(vertical: tokens.space.sm),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.text.isEmpty
                ? SizedBox(width: tokens.space.sm)
                : Tappable(
                    onTap: _clear,
                    semanticLabel: widget.clearLabel,
                    child: AppIcon(
                      AppIcons.close,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
