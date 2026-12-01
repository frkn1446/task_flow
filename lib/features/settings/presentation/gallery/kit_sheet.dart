import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Every component of the kit with sample data, in the ambient theme: the
/// content of the component gallery, of the per-theme golden images and of
/// the overview images (ROADMAP 0.4.5). Pure display; nothing is stored.
class KitSheet extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final gap = SizedBox(height: tokens.space.sectionGap);
    void noop() {}

    Widget section(String title, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [SectionHeader(title), ...children, gap],
    );

    String d(int minutes) => formatMinutes(Minutes(minutes));

    return ColoredBox(
      color: tokens.colors.background,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: tokens.space.pageGutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: tokens.space.md),
            Text(l10n.galleryTitle, style: tokens.typography.display),
            gap,
            const BudgetMeter(
              routineMinutes: 100,
              taskMinutes: 180,
              availableMinutes: 360,
            ),
            gap,
            TimerCard(
              title: l10n.gallerySampleTask1,
              caption: l10n.gallerySampleRunning(l10n.gallerySampleProject1),
              remaining: '18:42',
              running: true,
              taskId: 'TEZ-12',
              onToggle: noop,
            ),
            gap,
            section(l10n.gallerySectionTasks, [
              TaskRow(
                title: l10n.gallerySampleRoutine,
                state: TaskRowState.done,
                duration: d(20),
                timeLabel: '07:30',
                rangeLabel: '07:30 – 07:50',
                capsuleMinutes: 20,
                tonalIndex: 1,
                onToggle: noop,
              ),
              TaskRow(
                title: l10n.gallerySampleTask1,
                state: TaskRowState.running,
                duration: d(25),
                priority: TaskPriority.high,
                taskId: 'TEZ-12',
                timeLabel: '10:15',
                rangeLabel: '10:15 – 10:40',
                capsuleMinutes: 25,
                onToggle: noop,
                onStart: noop,
              ),
              TaskRow(
                title: l10n.gallerySampleTask2,
                duration: d(45),
                priority: TaskPriority.medium,
                taskId: 'GLD-31',
                timeLabel: '10:40',
                rangeLabel: '10:40 – 11:25',
                capsuleMinutes: 45,
                tonalIndex: 2,
                onToggle: noop,
                onStart: noop,
              ),
              TaskRow(
                title: l10n.gallerySampleChecklist,
                state: TaskRowState.skipped,
                taskId: 'RTN-1',
                timeLabel: '11:30',
                capsuleMinutes: 10,
                onToggle: noop,
              ),
              TaskRow(
                title: l10n.gallerySampleTask3,
                state: TaskRowState.queued,
                taskId: 'TEZ-13',
              ),
              TaskRow(
                title: l10n.gallerySampleTask4,
                state: TaskRowState.waiting,
                duration: d(45),
                priority: TaskPriority.low,
                taskId: 'GLD-32',
                timeLabel: '13:00',
                capsuleMinutes: 45,
                tonalIndex: 3,
                onToggle: noop,
              ),
            ]),
            section(l10n.gallerySectionProjects, [
              ProjectHeader(
                name: l10n.gallerySampleProject1,
                meta: l10n.gallerySampleProjectMeta,
                tags: [ProjectTag(d(45), 0), const ProjectTag('3 / 10', 2)],
                progress: 0.3,
                onTap: noop,
              ),
              ProjectHeader(
                name: l10n.gallerySampleProject2,
                colorIndex: 3,
                meta: '%62',
                progress: 0.62,
                collapsed: true,
                onTap: noop,
              ),
            ]),
            section(l10n.gallerySectionChecks, [
              ChecklistItemRow(
                title: l10n.gallerySampleChecklist,
                onDone: noop,
                onNotNeeded: noop,
              ),
            ]),
            section(l10n.gallerySectionButtons, [
              Wrap(
                spacing: tokens.space.xs,
                runSpacing: tokens.space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppButton(
                    label: l10n.nowWhatLabel,
                    onPressed: noop,
                    icon: AppIcons.sparkle,
                  ),
                  AppButton(
                    label: l10n.checklistDone,
                    onPressed: noop,
                    kind: ButtonKind.secondary,
                  ),
                  AppButton(
                    label: l10n.checklistNotNeeded,
                    onPressed: noop,
                    kind: ButtonKind.soft,
                  ),
                  AppButton(
                    label: l10n.actionCancel,
                    onPressed: noop,
                    kind: ButtonKind.danger,
                  ),
                  AppIconButton(
                    icon: AppIcons.play,
                    onPressed: noop,
                    semanticLabel: l10n.actionStart,
                    style: IconButtonStyle.outline,
                    size: 32,
                  ),
                  AppSwitch(
                    value: true,
                    onChanged: (_) {},
                    semanticLabel: l10n.settingsOn,
                  ),
                  AppSwitch(
                    value: false,
                    onChanged: (_) {},
                    semanticLabel: l10n.settingsOff,
                  ),
                ],
              ),
              SizedBox(height: tokens.space.xs),
              Wrap(
                spacing: tokens.space.xs,
                runSpacing: tokens.space.xs,
                children: [
                  AppChip(l10n.priorityMedium),
                  AppChip(l10n.priorityHigh, tonalIndex: 3),
                  AppChip(d(45), tonalIndex: 0),
                  AppChip(l10n.taskStatusWaiting, tonalIndex: 1),
                  AppChip(l10n.taskStatusSkipped, tonalIndex: 2),
                  AppChip(l10n.settingsOn, accent: true),
                  for (final state in CheckState.values) AppCheck(state),
                ],
              ),
            ]),
            section(l10n.gallerySectionForm, const [_FormSamples()]),
            section(l10n.gallerySectionIcons, [
              Wrap(
                spacing: tokens.space.md,
                runSpacing: tokens.space.sm,
                children: [
                  for (final icon in AppIcons.all) AppIcon(icon, size: 22),
                ],
              ),
            ]),
            section(l10n.gallerySectionEmpty, [
              SizedBox(
                height: 170,
                child: EmptyState(message: l10n.placeholderComingSoon),
              ),
            ]),
            section(l10n.gallerySectionNavigation, [
              Align(
                alignment: Alignment.centerRight,
                child: AddFab(onPressed: noop, label: l10n.addButtonLabel),
              ),
              SizedBox(height: tokens.space.sm),
            ]),
            const _TabBarSample(),
            SizedBox(height: tokens.space.lg),
          ],
        ),
      ),
    );
  }
}

class _TabBarSample extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: AppTabBar(
        items: [
          AppTabItem(icon: AppIcons.today, label: l10n.tabToday),
          AppTabItem(icon: AppIcons.calendar, label: l10n.tabCalendar),
          AppTabItem(icon: AppIcons.projects, label: l10n.tabProjects),
          AppTabItem(icon: AppIcons.stats, label: l10n.tabStats),
          AppTabItem(icon: AppIcons.settings, label: l10n.tabSettings),
        ],
        selectedIndex: 0,
        onSelected: (_) {},
      ),
    );
  }
}

/// Sample form fields: a text box, a single-choice row and the colour row.
class _FormSamples extends StatefulWidget {
  const new();

  @override
  State<_FormSamples> createState() => _FormSamplesState();
}

class _FormSamplesState extends State<_FormSamples> {
  final _controller = TextEditingController(text: 'Tez');
  int _color = 2;
  _SampleKind _kind = _SampleKind.sequential;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final gap = SizedBox(height: tokens.space.sm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(controller: _controller, label: l10n.projectNameLabel),
        gap,
        ChoiceRow<_SampleKind>(
          label: l10n.projectTypeLabel,
          choices: [
            Choice(_SampleKind.sequential, l10n.projectTypeSequential),
            Choice(_SampleKind.parallel, l10n.projectTypeParallel),
            Choice(_SampleKind.pool, l10n.projectTypePool),
          ],
          selected: _kind,
          onChanged: (kind) => setState(() => _kind = kind),
        ),
        gap,
        ColorSwatchRow(
          label: l10n.projectColorLabel,
          selected: _color,
          colorLabel: l10n.projectColorOption,
          onChanged: (index) => setState(() => _color = index),
        ),
      ],
    );
  }
}

/// Sample choices for the gallery (the real type enum lives in the projects
/// feature, which the kit must not depend on).
enum _SampleKind { sequential, parallel, pool }
