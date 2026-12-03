import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// A streak shorter than this shows no badge.
const minStreakShown = 2;

/// The streak of a routine as a small neutral chip (red is only for
/// errors and overdue); hidden while it is short
/// (ROADMAP 1.5.8).
class StreakBadge extends ConsumerWidget {
  const new({required this.routineId, super.key});

  final String routineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(routineStreakProvider(routineId));
    if (streak == null || streak.current < minStreakShown) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return AppChip(
      streak.weekly
          ? l10n.streakWeeks(streak.current)
          : l10n.streakDays(streak.current),
    );
  }
}
