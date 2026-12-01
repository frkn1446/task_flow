import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Asks for confirmation; resolves to `true` only when the user confirms
/// (dismissing the dialog counts as "no"). Set [destructive] for deletions:
/// the confirm button turns red.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => _ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel ?? l10n.actionConfirm,
      cancelLabel: cancelLabel ?? l10n.actionCancel,
      destructive: destructive,
    ),
  );
  return result ?? false;
}

class _ConfirmDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

  final String title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final confirmColor = destructive
        ? tokens.colors.danger
        : tokens.colors.accent;
    return Dialog(
      backgroundColor: tokens.colors.surface,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      insetPadding: EdgeInsets.all(tokens.space.xl),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radii.sheet),
        side: BorderSide(color: tokens.colors.divider),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: EdgeInsets.all(tokens.space.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: tokens.typography.heading),
              if (message != null) ...[
                SizedBox(height: tokens.space.xs),
                Text(message!, style: tokens.typography.body),
              ],
              SizedBox(height: tokens.space.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _DialogButton(
                    label: cancelLabel,
                    color: tokens.colors.textSecondary,
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                  SizedBox(width: tokens.space.xs),
                  _DialogButton(
                    label: confirmLabel,
                    color: confirmColor,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const new({required this.label, required this.color, required this.onTap});

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: tokens.space.minTouch,
            minWidth: tokens.space.minTouch,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.space.sm),
            child: Center(
              child: Text(
                label,
                style: tokens.typography.bodyStrong.copyWith(color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
