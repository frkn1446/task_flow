import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/widgets/kit/app_button.dart';
import 'package:task_flow/core/widgets/kit/app_check.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// A check item (DECISIONS E, X5): a dashed box, the title and the two
/// answers "Yaptım" and "Gerek yok".
class ChecklistItemRow extends StatelessWidget {
  const new({
    required this.title,
    required this.onDone,
    required this.onNotNeeded,
    super.key,
  });

  final String title;
  final VoidCallback onDone;
  final VoidCallback onNotNeeded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final layout = tokens.structure.rowLayout;
    final row = Row(
      children: [
        const AppCheck(CheckState.dashed),
        SizedBox(width: tokens.space.sm),
        Expanded(child: Text(title, style: tokens.typography.body)),
        AppButton(
          label: l10n.checklistDone,
          onPressed: onDone,
          kind: ButtonKind.secondary,
          small: true,
        ),
        AppButton(
          label: l10n.checklistNotNeeded,
          onPressed: onNotNeeded,
          kind: ButtonKind.soft,
          small: true,
        ),
      ],
    );
    return switch (layout) {
      RowLayout.card => Container(
        margin: EdgeInsets.only(bottom: tokens.space.xs),
        padding: EdgeInsets.symmetric(horizontal: tokens.space.sm),
        decoration: BoxDecoration(
          color: tokens.colors.surface,
          borderRadius: BorderRadius.circular(tokens.radii.card - 4),
        ),
        child: row,
      ),
      RowLayout.hairline => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: tokens.colors.dividerRow)),
        ),
        child: row,
      ),
      RowLayout.hairlineTop => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: tokens.colors.dividerRow),
            bottom: BorderSide(color: tokens.colors.dividerRow),
          ),
        ),
        child: row,
      ),
      _ => Padding(
        padding: EdgeInsets.only(left: tokens.structure.rowIndent),
        child: row,
      ),
    };
  }
}
