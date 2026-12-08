import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/engines/search/search.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/search/presentation/search_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the search screen.
const searchLocation = '/search';

/// Search (DESIGN §3.13, ROADMAP 1.9.3–1.9.4): a text field over tasks,
/// projects, routines and notes, and quick filters for tasks (status,
/// duration, context, priority, deadline).
class SearchScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

/// Durations offered by the "≤ X dk" filter.
const searchMinutesChoices = [15, 30, 60];

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _text = '';
  SearchFilters _filters = const SearchFilters();

  void _toggleStatus(SearchStatus status) {
    final next = {..._filters.statuses};
    if (!next.add(status)) next.remove(status);
    setState(() => _filters = _filters.copyWith(statuses: next));
  }

  void _togglePriority(Set<int> group) {
    final on = group.every(_filters.priorities.contains);
    final next = {..._filters.priorities};
    if (on) {
      next.removeAll(group);
    } else {
      next.addAll(group);
    }
    setState(() => _filters = _filters.copyWith(priorities: next));
  }

  String _location(SearchItem item) => switch (item.kind) {
    SearchKind.task || SearchKind.checklistItem => '/task/${item.id}',
    SearchKind.project => '/projects/${item.id}',
    SearchKind.routine => '/routines/${item.id}',
  };

  String _kind(AppLocalizations l10n, SearchKind kind) => switch (kind) {
    SearchKind.task => l10n.searchKindTask,
    SearchKind.project => l10n.searchKindProject,
    SearchKind.routine => l10n.searchKindRoutine,
    SearchKind.checklistItem => l10n.searchKindChecklistItem,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final hits = ref.watch(searchHitsProvider(_text, _filters));
    final quiet = _text.trim().isEmpty && _filters.isEmpty;
    final f = _filters;

    Widget chip(String label, {required bool on, required VoidCallback tap}) =>
        AppChip(label, accent: on, onTap: tap);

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
                      l10n.searchTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.space.pageGutter,
              ),
              child: AppSearchField(
                hint: l10n.searchHint,
                clearLabel: l10n.settingsSearchClear,
                onChanged: (value) => setState(() => _text = value),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.space.pageGutter,
                tokens.space.xs,
                tokens.space.pageGutter,
                tokens.space.xs,
              ),
              child: Wrap(
                spacing: tokens.space.xs,
                runSpacing: tokens.space.xs,
                children: [
                  chip(
                    l10n.searchFilterStatusOpen,
                    on: f.statuses.contains(SearchStatus.open),
                    tap: () => _toggleStatus(SearchStatus.open),
                  ),
                  chip(
                    l10n.searchFilterStatusDone,
                    on: f.statuses.contains(SearchStatus.done),
                    tap: () => _toggleStatus(SearchStatus.done),
                  ),
                  chip(
                    l10n.searchFilterStatusWaiting,
                    on: f.statuses.contains(SearchStatus.waiting),
                    tap: () => _toggleStatus(SearchStatus.waiting),
                  ),
                  for (final minutes in searchMinutesChoices)
                    chip(
                      l10n.searchFilterMaxMinutes(minutes),
                      on: f.maxMinutes == minutes,
                      tap: () => setState(
                        () => _filters = f.maxMinutes == minutes
                            ? f.copyWith(clearMaxMinutes: true)
                            : f.copyWith(maxMinutes: minutes),
                      ),
                    ),
                  for (final (bit, label) in [
                    (TaskContext.phone.bit, l10n.contextPhone),
                    (TaskContext.computer.bit, l10n.contextComputer),
                    (TaskContext.home.bit, l10n.contextHome),
                    (TaskContext.outside.bit, l10n.contextOutside),
                  ])
                    chip(
                      label,
                      on: f.contextBit == bit,
                      tap: () => setState(
                        () => _filters = f.contextBit == bit
                            ? f.copyWith(clearContext: true)
                            : f.copyWith(contextBit: bit),
                      ),
                    ),
                  for (final (group, label) in [
                    (const {1}, l10n.priorityHigh),
                    (const {2}, l10n.priorityMedium),
                    (const {3, 4}, l10n.priorityLow),
                  ])
                    chip(
                      label,
                      on: group.every(f.priorities.contains),
                      tap: () => _togglePriority(group),
                    ),
                  for (final (due, label) in [
                    (DueFilter.overdue, l10n.searchFilterDueOverdue),
                    (DueFilter.today, l10n.searchFilterDueToday),
                    (DueFilter.next7days, l10n.searchFilterDueWeek),
                    (DueFilter.none, l10n.searchFilterDueNone),
                  ])
                    chip(
                      label,
                      on: f.due == due,
                      tap: () => setState(
                        () => _filters = f.due == due
                            ? f.copyWith(clearDue: true)
                            : f.copyWith(due: due),
                      ),
                    ),
                  if (!f.isEmpty)
                    AppButton(
                      label: l10n.searchFilterClear,
                      small: true,
                      kind: ButtonKind.soft,
                      onPressed: () =>
                          setState(() => _filters = const SearchFilters()),
                    ),
                ],
              ),
            ),
            Expanded(
              child: quiet
                  ? EmptyState(
                      title: l10n.searchEmptyTitle,
                      message: l10n.searchEmptyMessage,
                    )
                  : hits.isEmpty
                  ? EmptyState(title: l10n.searchNoResults)
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        tokens.space.pageGutter,
                        0,
                        tokens.space.pageGutter,
                        tokens.space.xxl,
                      ),
                      children: [
                        Padding(
                          padding: EdgeInsets.only(bottom: tokens.space.xs),
                          child: Text(
                            l10n.searchResultCount(hits.length),
                            style: tokens.typography.meta,
                          ),
                        ),
                        for (final hit in hits)
                          Tappable(
                            key: ValueKey(
                              '${hit.item.kind.name}:${hit.item.id}:'
                              '${hit.item.title}',
                            ),
                            onTap: () =>
                                unawaited(context.push(_location(hit.item))),
                            semanticLabel: hit.item.title,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: tokens.space.xs,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hit.item.title,
                                      style: tokens.typography.bodyStrong,
                                    ),
                                    Text(
                                      [
                                        _kind(l10n, hit.item.kind),
                                        ?hit.item.parent,
                                      ].join(' · '),
                                      style: tokens.typography.meta,
                                    ),
                                  ],
                                ),
                              ),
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
