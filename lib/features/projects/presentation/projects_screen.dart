import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/platform/device_class.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/inbox/presentation/inbox_providers.dart';
import 'package:task_flow/features/inbox/presentation/inbox_view.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/domain/project_groups.dart';
import 'package:task_flow/features/projects/presentation/detail/project_detail_screen.dart';
import 'package:task_flow/features/projects/presentation/project_card.dart';
import 'package:task_flow/features/projects/presentation/project_create_sheet.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/projects/presentation/project_stats_provider.dart';
import 'package:task_flow/features/routines/presentation/list/routines_view.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the edit page of project [id].
String projectEditLocation(String id) => '/projects/$id/edit';

/// The views of the Projeler tab (DESIGN §3.8).
enum _Section { projects, routines, inbox }

/// The Projeler tab (DESIGN §3.8): a switch between Projeler, Rutinler and
/// Inbox;
/// projects in status groups (Aktif, Beklemede, Bir gün, Vakit kalırsa
/// pools, a collapsed Arşiv), a way to create one, and a reorder mode with
/// drag handles.
class ProjectsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  /// The project open in the right pane (two-pane layout).
  String? _selected;

  _Section _section = _Section.projects;
  bool _reordering = false;
  bool _archiveOpen = false;

  Future<void> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error('projects', what, error: error, stackTrace: stack);
    }
  }

  /// [target] is the index the item has after the move.
  Future<void> _reorder(List<Project> items, int oldIndex, int target) {
    if (target == oldIndex) return Future.value();
    final moved = items[oldIndex];
    final rest = [...items]..removeAt(oldIndex);
    return _guard(
      'Reordering project ${moved.id} failed',
      () => ref
          .read(projectRepositoryProvider)
          .move(
            moved.id,
            afterId: target > 0 ? rest[target - 1].id : null,
            beforeId: target < rest.length ? rest[target].id : null,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final projects = ref.watch(projectsProvider).value;
    final today = ref.watch(todayProvider);
    final inboxCount = ref.watch(inboxOpenCountProvider);
    final inbox = _section == _Section.inbox;
    final routines = _section == _Section.routines;
    final onProjects = _section == _Section.projects;
    // From 840 dp the list and the open project sit side by side.
    final wide = MediaQuery.sizeOf(context).width >= twoPaneWidthDp;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.space.pageGutter,
              tokens.space.xl,
              tokens.space.pageGutter,
              tokens.space.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tabProjects,
                    style: tokens.typography.display,
                  ),
                ),
                if (onProjects && projects != null && projects.length > 1) ...[
                  AppButton(
                    label: _reordering
                        ? l10n.projectsSortDone
                        : l10n.projectsSort,
                    kind: ButtonKind.soft,
                    small: true,
                    onPressed: () => setState(() => _reordering = !_reordering),
                  ),
                  SizedBox(width: tokens.space.xs),
                ],
                if (onProjects)
                  AppButton(
                    label: l10n.projectsNew,
                    small: true,
                    icon: AppIcons.add,
                    onPressed: () => showProjectCreateSheet(context),
                  ),
              ],
            ),
          ),
          Padding(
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
                  l10n.tabProjects,
                  accent: onProjects,
                  onTap: () => setState(() => _section = _Section.projects),
                ),
                AppChip(
                  l10n.tabRoutines,
                  accent: routines,
                  onTap: () => setState(() => _section = _Section.routines),
                ),
                AppChip(
                  inboxCount == 0
                      ? l10n.inboxTitle
                      : l10n.inboxChip(inboxCount),
                  accent: inbox,
                  onTap: () => setState(() => _section = _Section.inbox),
                ),
              ],
            ),
          ),
          Expanded(
            child: inbox
                ? const InboxView()
                : routines
                ? const RoutinesView()
                : projects == null
                ? const SizedBox.shrink()
                : projects.isEmpty
                ? EmptyState(
                    title: l10n.projectsEmptyTitle,
                    message: l10n.projectsEmptyMessage,
                    action: AppButton(
                      label: l10n.projectsNew,
                      icon: AppIcons.add,
                      onPressed: () => showProjectCreateSheet(context),
                    ),
                  )
                : onProjects && wide
                ? Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildGroups(
                          context,
                          groupProjects(projects),
                          today,
                          wide: true,
                        ),
                      ),
                      Container(width: 1, color: tokens.colors.divider),
                      Expanded(
                        flex: 3,
                        child: _selected == null
                            ? const SizedBox.shrink()
                            : ProjectDetailScreen(
                                key: ValueKey('pane-$_selected'),
                                projectId: _selected!,
                                embedded: true,
                              ),
                      ),
                    ],
                  )
                : _buildGroups(context, groupProjects(projects), today),
          ),
        ],
      ),
    );
  }

  Widget _buildGroups(
    BuildContext context,
    Map<ProjectGroup, List<Project>> groups,
    LogicalDate today, {
    bool wide = false,
  }) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(projectRepositoryProvider);
    final stats = ref.watch(projectStatsMapProvider);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        fabClearance(tokens),
      ),
      children: [
        for (final MapEntry(key: group, value: items) in groups.entries) ...[
          if (group == ProjectGroup.archived)
            SectionHeader(
              l10n.groupTitle(group),
              count: '${items.length}',
              trailing: Tappable(
                onTap: () => setState(() => _archiveOpen = !_archiveOpen),
                semanticLabel: _archiveOpen
                    ? l10n.projectCollapse
                    : l10n.projectExpand,
                child: AppIcon(
                  _archiveOpen ? AppIcons.chevronDown : AppIcons.chevronRight,
                  size: 16,
                  color: tokens.colors.textSecondary,
                ),
              ),
            )
          else
            SectionHeader(l10n.groupTitle(group), count: '${items.length}'),
          if (group != ProjectGroup.archived)
            if (_reordering)
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: (from, to) => _reorder(items, from, to),
                children: [
                  for (final (i, project) in items.indexed)
                    KeyedSubtree(
                      key: ValueKey(project.id),
                      child: ProjectCard(
                        project: project,
                        today: today,
                        reorderIndex: i,
                        stats: stats[project.id],
                        onOpen: () =>
                            context.push(projectEditLocation(project.id)),
                      ),
                    ),
                ],
              )
            else
              for (final project in items)
                ProjectCard(
                  key: ValueKey(project.id),
                  project: project,
                  today: today,
                  stats: stats[project.id],
                  selected: wide && _selected == project.id,
                  onOpen: () => wide
                      ? setState(() => _selected = project.id)
                      : context.push(projectLocation(project.id)),
                  onEdit: () => context.push(projectEditLocation(project.id)),
                )
          else if (_archiveOpen)
            for (final project in items)
              ProjectCard(
                key: ValueKey(project.id),
                project: project,
                today: today,
                onOpen: () => context.push(projectEditLocation(project.id)),
                onRestore: () => _guard(
                  'Restoring project ${project.id} failed',
                  () => repo.unarchive(project.id),
                ),
              ),
          SizedBox(height: tokens.space.sectionGap),
        ],
      ],
    );
  }
}
