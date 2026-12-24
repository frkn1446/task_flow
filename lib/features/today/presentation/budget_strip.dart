import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/budget_text.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the day's time page.
const budgetLocation = '/budget';

/// The one time line of Bugün (DNT-34 C5): what is left and when it ends,
/// what it is made of, and a warning when it no longer fits. Opens the page
/// with the items.
class BudgetStrip extends ConsumerWidget {
  const new({required this.deviceBit, super.key});

  final int deviceBit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(dayBudgetProvider(deviceBit));
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final headline = l10n.budgetHeadline(
      budget.result,
      hasItems: budget.lines.isNotEmpty,
      clock12: context.clock12,
    );
    if (headline == null) return const SizedBox.shrink();
    final detail = l10n.budgetDetail(budget.result);
    final warning = l10n.budgetWarning(budget.result);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.sm,
      ),
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => unawaited(context.push(budgetLocation)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  key: const ValueKey('budget-line'),
                  style: tokens.typography.bodyStrong,
                ),
                if (detail != null)
                  Text(
                    detail,
                    key: const ValueKey('budget-detail'),
                    style: tokens.typography.meta,
                  ),
                if (warning != null)
                  Text(
                    warning,
                    key: const ValueKey('budget-warning'),
                    style: tokens.typography.meta.copyWith(
                      color: tokens.colors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
