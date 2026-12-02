import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/routines/domain/routine_pause.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The pauses that still matter (they end today or later), each with a way
/// to end it (ROADMAP 1.5.7).
class PauseStrip extends ConsumerWidget {
  const new({super.key});

  Future<void> _end(WidgetRef ref, RoutinePause pause) async {
    try {
      await ref.read(routinePauseRepositoryProvider).delete(pause.id);
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'routines',
            'Ending pause ${pause.id} failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  static String _span(AppLocalizations l10n, RoutinePause pause) =>
      l10n.routinePauseSpan(
        l10n.shortDate(pause.startDate),
        l10n.shortDate(pause.endDate),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final routines = ref.watch(routinesProvider).value ?? const [];
    final pauses = [
      for (final pause
          in ref.watch(routinePausesProvider).value ?? const <RoutinePause>[])
        if (!pause.endDate.isBefore(today)) pause,
    ];
    if (pauses.isEmpty) return const SizedBox.shrink();
    String scope(RoutinePause pause) => pause.isForAll
        ? l10n.routinePauseScopeAll
        : routines.where((r) => r.id == pause.routineId).firstOrNull?.title ??
              l10n.routinePauseScopeOne;

    return Padding(
      padding: EdgeInsets.only(top: tokens.space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final pause in pauses)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space.xxs),
              child: Row(
                children: [
                  AppIcon(
                    AppIcons.pause,
                    size: 14,
                    color: tokens.colors.textSecondary,
                  ),
                  SizedBox(width: tokens.space.xs),
                  Expanded(
                    child: Text(
                      '${scope(pause)} · ${_span(l10n, pause)}',
                      style: tokens.typography.meta,
                    ),
                  ),
                  AppChip(
                    l10n.routinePauseEndAction,
                    onTap: () => unawaited(_end(ref, pause)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
