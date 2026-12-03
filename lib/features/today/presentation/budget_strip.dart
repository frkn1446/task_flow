import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the budget detail page.
const budgetLocation = '/budget';

/// The day budget on the Today screen (ROADMAP 2.1.4): the themed meter,
/// the time and work left, and the warnings; it opens the detail page.
class BudgetStrip extends ConsumerWidget {
  const new({required this.deviceBit, super.key});

  final int deviceBit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(dayBudgetProvider(deviceBit));
    final r = budget.result;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    String d(int minutes) => formatMinutes(Minutes(minutes < 0 ? 0 : minutes));
    final warning = r.overPlanned
        ? l10n.budgetOverPlanned(d(r.planned - r.available))
        : (r.mayNotFinish ? l10n.budgetMayNotFinish : null);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.xs,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(context.push(budgetLocation)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BudgetMeter(
              routineMinutes: r.routines,
              taskMinutes: r.jobs,
              availableMinutes: r.available,
            ),
            Text(
              l10n.budgetRemaining(d(r.remainingTime), d(r.remainingWork)),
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
    );
  }
}
