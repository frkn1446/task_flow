import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/locked_days/locked_days.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the locked days screen.
const lockedDaysLocation = '/locked-days';

/// Reduced-day choices in minutes.
const lockedPartialChoices = [60, 120, 180, 240, 360];

/// Locked days (DESIGN §3.12, ROADMAP 2.2.2): the list and a sheet to lock
/// a range of whole or reduced days, up to 7 days back.
class LockedDaysScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final today = ref.read(todayProvider);
    final start = await showAppDatePicker(
      context,
      today: today,
      initial: today,
      allowClear: false,
    );
    final from = start?.date;
    if (from == null || !context.mounted) return;
    final end = await showAppDatePicker(
      context,
      today: today,
      initial: from,
      allowClear: false,
    );
    final to = end?.date;
    if (to == null || !context.mounted) return;
    final kind = await showAppBottomSheet<int>(
      context,
      title: l10n.lockedAdd,
      builder: (sheet) {
        final tokens = sheet.tokens;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.space.pageGutter,
            0,
            tokens.space.pageGutter,
            tokens.space.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppButton(
                label: l10n.lockedFull,
                expand: true,
                onPressed: () => Navigator.of(sheet).pop(0),
              ),
              SizedBox(height: tokens.space.sm),
              Text(l10n.lockedMinutesPrompt, style: tokens.typography.meta),
              SizedBox(height: tokens.space.xs),
              Wrap(
                spacing: tokens.space.xs,
                runSpacing: tokens.space.xs,
                children: [
                  for (final m in lockedPartialChoices)
                    AppChip(
                      formatMinutes(Minutes(m)),
                      onTap: () => Navigator.of(sheet).pop(m),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (kind == null) return;
    if (!isValidLockRange(from, to, today)) {
      unawaited(ref.read(undoSnackbarServiceProvider).show(l10n.lockedTooOld));
      return;
    }
    await ref
        .read(lockedDayRepositoryProvider)
        .add(
          start: from,
          end: to,
          full: kind == 0,
          availableMin: kind == 0 ? null : kind,
          today: today,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(lockedDaysProvider).value ?? const [];
    String day(LogicalDate d) => todayDateText(l10n, d);
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.space.xs,
                tokens.space.xs,
                tokens.space.pageGutter,
                tokens.space.xs,
              ),
              child: Row(
                children: [
                  Tappable(
                    onTap: context.closeScreen,
                    semanticLabel: l10n.runClose,
                    child: AppIcon(AppIcons.close, color: tokens.colors.text),
                  ),
                  Expanded(
                    child: Text(
                      l10n.lockedTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                  AppButton(
                    label: l10n.lockedAdd,
                    small: true,
                    kind: ButtonKind.soft,
                    onPressed: () => unawaited(_add(context, ref, l10n)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? EmptyState(
                      title: l10n.lockedEmpty,
                      message: l10n.lockedEmptyMessage,
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        tokens.space.pageGutter,
                        0,
                        tokens.space.pageGutter,
                        tokens.space.xxl,
                      ),
                      children: [
                        for (final l in items)
                          Padding(
                            key: ValueKey(l.id),
                            padding: EdgeInsets.symmetric(
                              vertical: tokens.space.xs,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.lockedRange(day(l.start), day(l.end)),
                                  style: tokens.typography.bodyStrong,
                                ),
                                Text(
                                  l.full
                                      ? l10n.lockedFull
                                      : l10n.lockedPartialMinutes(
                                          formatMinutes(
                                            Minutes(l.availableMin ?? 0),
                                          ),
                                        ),
                                  style: tokens.typography.meta,
                                ),
                                SizedBox(height: tokens.space.xxs),
                                AppButton(
                                  label: l10n.lockedRemove,
                                  small: true,
                                  kind: ButtonKind.soft,
                                  onPressed: () => unawaited(
                                    ref
                                        .read(lockedDayRepositoryProvider)
                                        .remove(l.id),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
