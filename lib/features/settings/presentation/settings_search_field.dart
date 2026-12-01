import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Search box of the settings screen: a quiet filled field with a clear
/// button, at least 44 dp tall.
class SettingsSearchField extends StatefulWidget {
  const new({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  State<SettingsSearchField> createState() => _SettingsSearchFieldState();
}

class _SettingsSearchFieldState extends State<SettingsSearchField> {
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
    final l10n = AppLocalizations.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: tokens.space.minTouch),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(tokens.radii.control),
      ),
      padding: EdgeInsets.only(left: tokens.space.sm),
      child: Row(
        children: [
          Icon(Icons.search, size: 20, color: tokens.colors.textSecondary),
          SizedBox(width: tokens.space.xs),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              style: tokens.typography.body,
              cursorColor: tokens.colors.accent,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: l10n.settingsSearchHint,
                hintStyle: tokens.typography.body.copyWith(
                  color: tokens.colors.textSecondary,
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
                : Semantics(
                    button: true,
                    label: l10n.settingsSearchClear,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _clear,
                      child: SizedBox(
                        width: tokens.space.minTouch,
                        height: tokens.space.minTouch,
                        child: Icon(
                          Icons.close,
                          size: 18,
                          color: tokens.colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
