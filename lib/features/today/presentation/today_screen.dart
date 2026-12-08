import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/platform/device_class.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/planning/presentation/notification_permission.dart';
import 'package:task_flow/features/planning/presentation/plan_screen.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/routine_entries_provider.dart';
import 'package:task_flow/features/timer/presentation/active_timer_card.dart';
import 'package:task_flow/features/today/domain/today_data.dart';
import 'package:task_flow/features/today/presentation/budget_strip.dart';
import 'package:task_flow/features/today/presentation/timeline_providers.dart';
import 'package:task_flow/features/today/presentation/timeline_view.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/features/today/presentation/today_sections.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the "Dünden kalanlar" screen.
const carryoverLocation = '/carryover';

/// The `visible_on` bit of the device this screen runs on.
int deviceVisibleBit(BuildContext context) => detectDeviceClass(
  shortestSideDp: MediaQuery.sizeOf(context).shortestSide,
  isDesktopPlatform: const {
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.macOS,
  }.contains(defaultTargetPlatform),
).visibleOnBit;

/// The Bugün tab (DESIGN §3.1, ROADMAP 1.7): the top strip, a banner for
/// tasks left over from earlier days, then the sections of the day in
/// ENGINES §4 order — routines by part of the day, checks, projects, Inbox,
/// done today and "Vakit kalırsa". Empty sections are not drawn.
class TodayScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  /// Opens the carry-over screen by itself, once per day, when tasks are
  /// left over (DESIGN §3.2).
  void _maybeOpenCarryover(LogicalDate today, bool pending) {
    if (!pending) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(carryoverShownProvider.notifier).markOpened(today)) {
        unawaited(context.push(carryoverLocation));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    ref.watch(dayCloseProvider);
    final today = ref.watch(todayProvider);
    final data = ref.watch(todayDataProvider(deviceVisibleBit(context)));
    final entries = {
      for (final e in ref.watch(routineEntriesProvider)) e.routine.id: e,
    };
    final carry = ref.watch(carryOverTasksProvider);
    final resolved =
        ref.watch(dayPlanProvider(today)).value?.carryoverResolved ?? false;
    final pending = carry.isNotEmpty && !resolved;
    _maybeOpenCarryover(today, pending);

    final timeline = ref.watch(todayTimelineSelectedProvider).value ?? false;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TodayHeader(date: today),
        BudgetStrip(deviceBit: deviceVisibleBit(context)),
      ],
    );
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ViewSwitch(timeline: timeline),
        const TodayPermissionBanner(),
        if (pending)
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.space.pageGutter,
              0,
              tokens.space.pageGutter,
              tokens.space.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: l10n.todayCarryoverBanner(carry.length),
                kind: ButtonKind.soft,
                small: true,
                onPressed: () => unawaited(context.push(carryoverLocation)),
              ),
            ),
          ),
      ],
    );

    // On a tablet the list stays beside the timeline, under a shared top.
    final sideBySide =
        timeline &&
        !data.isEmpty &&
        MediaQuery.sizeOf(context).width >= tabletShortestSideDp;
    if (sideBySide) {
      return SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Big text can make the top taller than the screen allows
            // (ROADMAP 4.7.2): it then scrolls by itself.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [header, const ActiveTimerCard(), controls],
                ),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: CustomScrollView(
                      slivers: [_sections(context, l10n, data, entries)],
                    ),
                  ),
                  Container(width: 1, color: tokens.colors.divider),
                  Expanded(
                    child: TimelineView(deviceBit: deviceVisibleBit(context)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // The page scrolls as one; only a running timer stays on top.
    final top = [
      SliverToBoxAdapter(child: header),
      PinnedHeaderSliver(
        child: ColoredBox(
          color: tokens.colors.background,
          child: const ActiveTimerCard(),
        ),
      ),
      SliverToBoxAdapter(child: controls),
    ];
    return SafeArea(
      bottom: false,
      child: timeline && !data.isEmpty
          ? TimelineView(deviceBit: deviceVisibleBit(context), leading: top)
          : CustomScrollView(
              key: const ValueKey('today-list'),
              slivers: [
                ...top,
                if (data.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyState(
                      title: l10n.todayEmptyTitle,
                      message: l10n.todayEmptyMessage,
                    ),
                  )
                else
                  _sections(context, l10n, data, entries),
              ],
            ),
    );
  }

  /// The sections of the day as one sliver.
  Widget _sections(
    BuildContext context,
    AppLocalizations l10n,
    TodayData data,
    Map<String, RoutineEntry> entries,
  ) {
    final tokens = context.tokens;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        fabClearance(tokens),
      ),
      sliver: SliverList.list(
        children: [
          ...todayRoutineWidgets(l10n, data, entries),
          ...todayCheckWidgets(l10n, data, entries),
          // Belge and Gece let each project head its own section, as in
          // their references.
          if (data.view.projects.isNotEmpty &&
              (tokens.structure.headerLayout == HeaderLayout.dot ||
                  tokens.structure.headerLayout == HeaderLayout.card))
            SectionHeader(
              l10n.todaySectionProjects,
              count: '${data.view.projects.length}',
            ),
          TodayProjects(data: data),
          ...todayInboxWidgets(l10n, data),
          ...todayDoneWidgets(l10n, data, entries),
          TodayIfTimeAllows(data: data),
        ],
      ),
    );
  }
}

/// The Liste | Zaman çizelgesi switch, remembered (ROADMAP 2.5.2).
class _ViewSwitch extends ConsumerWidget {
  const new({required this.timeline});

  final bool timeline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    void choose({required bool value}) => unawaited(
      ref
          .read(uiStateStoreProvider)
          .set(todayViewKey, value ? 'timeline' : 'list'),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.xs,
      ),
      child: Wrap(
        spacing: tokens.space.xs,
        children: [
          AppChip(
            l10n.todayViewList,
            accent: !timeline,
            onTap: () => choose(value: false),
          ),
          AppChip(
            l10n.todayViewTimeline,
            accent: timeline,
            onTap: () => choose(value: true),
          ),
          AppChip(
            l10n.planMenu,
            onTap: () => unawaited(context.push(planLocation)),
          ),
        ],
      ),
    );
  }
}
