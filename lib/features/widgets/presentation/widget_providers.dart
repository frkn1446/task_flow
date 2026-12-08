import 'dart:io' show Platform;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/day_boundary/day_boundary.dart';
import 'package:task_flow/core/engines/day_status/day_status.dart';
import 'package:task_flow/core/engines/pace/pace.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/suggest/presentation/suggest_providers.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'widget_providers.g.dart';

/// The widgets are kept in step on Android only.
@riverpod
bool widgetSyncEnabled(Ref ref) => Platform.isAndroid;

@riverpod
WidgetPort widgetPort(Ref ref) =>
    Platform.isAndroid ? const ChannelWidgetPort() : const NoopWidgetPort();

/// Most open tasks the Bugün widget lists.
const widgetTodayLimit = 8;

/// What the home screen widgets show now (ROADMAP 4.4.1–4.4.7).
@riverpod
WidgetSnapshot widgetSnapshot(Ref ref) {
  final l10n = lookupAppLocalizations(appLocale);
  final colors = ref.watch(lightTokensProvider).colors;
  const bit = 1;
  final data = ref.watch(todayDataProvider(bit));
  final budget = ref.watch(dayBudgetProvider(bit)).result;
  final free = ref.watch(suggestDefaultMinutesProvider(bit));
  final top = ref
      .watch(suggestionsProvider(bit, free, null))
      .ranked
      .firstOrNull
      ?.candidate;

  final items = <({String id, String title})>[];
  void add(String id) {
    final t = data.tasks[id];
    if (t != null && items.length < widgetTodayLimit) {
      items.add((id: id, title: t.title));
    }
  }

  for (final b in data.view.projects) {
    b.taskIds.forEach(add);
  }
  data.view.inbox.forEach(add);

  var paceText = l10n.widgetPaceNone;
  for (final b in data.view.projects) {
    final p = data.projects[b.projectId];
    final pace = p == null ? null : ref.watch(projectPaceProvider(p));
    if (p != null && pace != null && pace.status != PaceStatus.done) {
      final unit = p.targetUnit ?? '';
      final quota = amountText(pace.todayQuota.toDouble());
      final done = amountText(pace.todayDone);
      paceText = pace.quotaMet
          ? l10n.paceTodayMet(done, unit)
          : '${p.name}: ${l10n.paceToday(quota, unit, done)}';
      break;
    }
  }

  final routines = ref.watch(routineProgressProvider);
  final dayStart = ref.watch(settingProvider(AppSettings.dayStart));
  final dayEnd = dayRange(
    ref.watch(todayProvider),
    dayStartMinutes: dayStart,
  ).end;
  return WidgetSnapshot(
    background: colors.background.toARGB32(),
    foreground: colors.text.toARGB32(),
    accent: colors.accentStrong.toARGB32(),
    suggestTitle: l10n.screenSuggestTitle,
    suggestText: top == null
        ? l10n.widgetSuggestNone
        : l10n.widgetSuggestLine(
            top.title,
            formatMinutes(Minutes(top.durationMin)),
          ),
    budgetTitle: l10n.widgetBudgetTitle,
    budgetText: l10n.planBudgetLine(
      formatMinutes(Minutes(budget.planned)),
      formatMinutes(Minutes(budget.available)),
    ),
    budgetFraction: budget.available <= 0
        ? 0
        : (budget.planned / budget.available).clamp(0, 1).toDouble(),
    todayTitle: l10n.widgetTodayTitle,
    todayItems: items,
    paceTitle: l10n.widgetPaceTitle,
    paceText: paceText,
    routinesTitle: l10n.widgetRoutinesTitle,
    routinesText: l10n.widgetRoutinesText(
      '${routines.done}',
      '${routines.total}',
    ),
    emptyText: l10n.widgetEmpty,
    status: dayStatus(view: data.view, budget: budget).storageName,
    dayEndsAt: dayEnd.millisecondsSinceEpoch,
  );
}
