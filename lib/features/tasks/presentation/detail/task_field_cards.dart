import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/format/linkify.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachments_section.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The optional fields of a task, each added through a chip of "Alan ekle"
/// and shown as a card once it has a value (DESIGN §3.9).
enum TaskField {
  duration,
  notes,
  checklist,
  priority,
  deadline,
  planned,
  tags,
  energy,
  context,
  appearance,
  url,
  attachments,
  devices,
  target;

  String title(AppLocalizations l10n) => switch (this) {
    duration => l10n.fieldDuration,
    notes => l10n.fieldNotes,
    checklist => l10n.fieldChecklist,
    priority => l10n.fieldPriority,
    deadline => l10n.fieldDeadline,
    planned => l10n.fieldPlanned,
    tags => l10n.fieldTags,
    energy => l10n.fieldEnergy,
    context => l10n.fieldContext,
    appearance => l10n.fieldAppearance,
    url => l10n.fieldUrl,
    attachments => l10n.fieldAttachments,
    devices => l10n.fieldDevices,
    target => l10n.fieldTarget,
  };
}

/// A titled card around one field, with a button that clears it.
class FieldCard extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.onClear,
    super.key,
  });

  final String title;
  final Widget child;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: EdgeInsets.only(bottom: tokens.space.sm),
      padding: EdgeInsets.all(tokens.space.sm),
      decoration: BoxDecoration(
        border: Border.all(color: tokens.colors.divider),
        borderRadius: BorderRadius.circular(tokens.radii.card - 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: tokens.typography.caption)),
              if (onClear != null)
                Tappable(
                  onTap: onClear,
                  semanticLabel: l10n.fieldClear(title),
                  minSize: 32,
                  child: AppIcon(
                    AppIcons.close,
                    size: 14,
                    color: tokens.colors.textSecondary,
                  ),
                ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}

/// A value that opens a picker when tapped (duration, dates).
class PickedValueCard extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onPick,
    required this.onClear,
    super.key,
  });

  final String title;
  final String value;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return FieldCard(
      title: title,
      onClear: onClear,
      child: Tappable(
        onTap: onPick,
        semanticLabel: '$title: $value',
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
          child: Text(value, style: tokens.typography.bodyStrong),
        ),
      ),
    );
  }
}

/// Opens [address] in the browser; when nothing can open it, copies it and
/// says so (ROADMAP 1.3.3).
Future<void> openLink(
  BuildContext context,
  WidgetRef ref,
  String address,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final target = linkTarget(address);
  var opened = false;
  try {
    final uri = Uri.tryParse(target);
    if (uri != null) {
      opened = await ref.read(externalOpenerProvider).openUrl(uri);
    }
  } on Object catch (error, stack) {
    ref
        .read(appLoggerProvider)
        .warning(
          'links',
          'Opening a link failed; copying it instead',
          error: error,
          stack: stack,
        );
  }
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: target));
  messenger?.showSnackBar(SnackBar(content: Text(l10n.linkCopiedNoBrowser)));
}

/// The web addresses found in [text], each as a tappable line.
class LinkList extends ConsumerWidget {
  const new({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final links = [
      for (final part in linkify(text))
        if (part.isLink) part.text,
    ];
    if (links.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: tokens.space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final link in links)
            Tappable(
              onTap: () => unawaited(openLink(context, ref, link)),
              semanticLabel: link,
              minSize: 32,
              child: Text(
                link,
                style: tokens.typography.body.copyWith(
                  color: tokens.colors.accentText,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The photos and files of a task (ROADMAP 1.3.4).
class AttachmentsCard extends StatelessWidget {
  const new({
    required this.ownerType,
    required this.ownerId,
    required this.onClear,
    this.hasAttachments = false,
    super.key,
  });

  final AttachmentOwnerType ownerType;
  final String ownerId;

  /// The card can only be hidden while it holds nothing; files are removed
  /// one by one in the viewer.
  final bool hasAttachments;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => FieldCard(
    title: AppLocalizations.of(context).fieldAttachments,
    onClear: hasAttachments ? null : onClear,
    child: AttachmentsSection(ownerType: ownerType, ownerId: ownerId),
  );
}

/// The sub-steps of a task: tick, rename-free add, delete and drag to order.
class ChecklistCard extends ConsumerStatefulWidget {
  const new({required this.taskId, required this.onClear, super.key});

  final String taskId;

  /// Removes every sub-step.
  final VoidCallback onClear;

  @override
  ConsumerState<ChecklistCard> createState() => _ChecklistCardState();
}

class _ChecklistCardState extends ConsumerState<ChecklistCard> {
  final _add = TextEditingController();

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _addItem() async {
    final title = _add.text.trim();
    if (title.isEmpty) return;
    _add.clear();
    await ref.read(checklistRepositoryProvider).add(widget.taskId, title);
  }

  Future<void> _reorder(List<ChecklistItem> items, int from, int target) {
    if (target == from) return Future.value();
    final moved = items[from];
    final rest = [...items]..removeAt(from);
    return ref
        .read(checklistRepositoryProvider)
        .move(
          moved.id,
          afterId: target > 0 ? rest[target - 1].id : null,
          beforeId: target < rest.length ? rest[target].id : null,
        );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(checklistRepositoryProvider);
    final items = ref.watch(checklistOfProvider(widget.taskId)).value ?? [];
    return FieldCard(
      title: l10n.fieldChecklist,
      onClear: items.isEmpty ? null : widget.onClear,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderItem: (from, to) => unawaited(_reorder(items, from, to)),
            itemBuilder: (context, index) {
              final item = items[index];
              return Row(
                key: ValueKey('step:${item.id}'),
                children: [
                  Tappable(
                    onTap: () =>
                        unawaited(repo.setDone(item.id, done: !item.done)),
                    selected: item.done,
                    semanticLabel: item.title,
                    child: AppCheck(
                      item.done ? CheckState.done : CheckState.empty,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.title,
                      style: item.done
                          ? tokens.typography.body.copyWith(
                              color: tokens.colors.textFaint,
                              decoration: TextDecoration.lineThrough,
                            )
                          : tokens.typography.body,
                    ),
                  ),
                  Tappable(
                    onTap: () => unawaited(repo.delete(item.id)),
                    semanticLabel: l10n.checklistDeleteStep,
                    minSize: 32,
                    child: AppIcon(
                      AppIcons.close,
                      size: 14,
                      color: tokens.colors.textSecondary,
                    ),
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: Semantics(
                      label: l10n.projectDragHandle,
                      child: SizedBox(
                        width: 32,
                        height: tokens.space.minTouch,
                        child: Center(
                          child: AppIcon(
                            AppIcons.dragHandle,
                            size: 16,
                            color: tokens.colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          AppTextField(
            controller: _add,
            label: l10n.checklistAddHint,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_addItem()),
          ),
        ],
      ),
    );
  }
}

/// The tags of a task: every tag as a toggle chip and a field for a new one.
class TagsCard extends ConsumerStatefulWidget {
  const new({required this.taskId, required this.onClear, super.key});

  final String taskId;
  final VoidCallback onClear;

  @override
  ConsumerState<TagsCard> createState() => _TagsCardState();
}

class _TagsCardState extends ConsumerState<TagsCard> {
  final _add = TextEditingController();

  @override
  void dispose() {
    _add.dispose();
    super.dispose();
  }

  Future<void> _toggle(String tagId, Set<String> current) {
    final next = {...current};
    if (!next.remove(tagId)) next.add(tagId);
    return ref.read(tagRepositoryProvider).setTaskTags(widget.taskId, next);
  }

  Future<void> _addTag(Set<String> current) async {
    final name = _add.text.trim();
    if (name.isEmpty) return;
    _add.clear();
    final repo = ref.read(tagRepositoryProvider);
    final tag = await repo.getOrCreate(name);
    await repo.setTaskTags(widget.taskId, {...current, tag.id});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final tags = ref.watch(allTagsProvider).value ?? [];
    final chosen = ref.watch(tagIdsOfProvider(widget.taskId)).value ?? {};
    return FieldCard(
      title: l10n.fieldTags,
      onClear: chosen.isEmpty ? null : widget.onClear,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tags.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
              child: Wrap(
                spacing: tokens.space.xs,
                runSpacing: tokens.space.xs,
                children: [
                  for (final tag in tags)
                    AppChip(
                      tag.name,
                      accent: chosen.contains(tag.id),
                      onTap: () => unawaited(_toggle(tag.id, chosen)),
                    ),
                ],
              ),
            ),
          AppTextField(
            controller: _add,
            label: l10n.tagsAddHint,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_addTag(chosen)),
          ),
        ],
      ),
    );
  }
}

/// The priority in the chosen system (ENGINES §9).
class PriorityCard extends StatelessWidget {
  const new({
    required this.priority,
    required this.system,
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  final int? priority;
  final PrioritySystem system;
  final ValueChanged<int> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Three levels show 4 as "Düşük" like 3.
    final selected = system == PrioritySystem.three && priority == 4
        ? 3
        : (priority ?? -1);
    return FieldCard(
      title: l10n.fieldPriority,
      onClear: onClear,
      child: ChoiceRow<int>(
        label: l10n.fieldPriority,
        choices: [
          for (final level in system.levels)
            Choice(level, l10n.priorityTitle(system, level)),
        ],
        selected: selected,
        onChanged: onChanged,
      ),
    );
  }
}

/// A day (deadline or planned day).
class DateCard extends StatelessWidget {
  const new({
    required this.title,
    required this.date,
    required this.onPick,
    required this.onClear,
    super.key,
  });

  final String title;
  final LogicalDate date;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => PickedValueCard(
    title: title,
    value: AppLocalizations.of(context).shortDate(date),
    onPick: onPick,
    onClear: onClear,
  );
}

/// The energy a task asks for.
class EnergyCard extends StatelessWidget {
  const new({
    required this.energy,
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  final TaskEnergy? energy;
  final ValueChanged<TaskEnergy?> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FieldCard(
      title: l10n.fieldEnergy,
      onClear: onClear,
      child: ChoiceRow<TaskEnergy?>(
        label: l10n.fieldEnergy,
        choices: [
          for (final energy in TaskEnergy.values)
            Choice<TaskEnergy?>(energy, l10n.energyTitle(energy)),
        ],
        selected: energy,
        onChanged: onChanged,
      ),
    );
  }
}

/// Where a task can be done (several may apply).
class ContextCard extends StatelessWidget {
  const new({
    required this.contexts,
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  final Set<TaskContext> contexts;
  final ValueChanged<Set<TaskContext>> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return FieldCard(
      title: l10n.fieldContext,
      onClear: onClear,
      child: Padding(
        padding: EdgeInsets.only(top: tokens.space.xs),
        child: Wrap(
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xs,
          children: [
            for (final item in TaskContext.values)
              AppChip(
                l10n.contextTitle(item),
                accent: contexts.contains(item),
                onTap: () => onChanged(
                  contexts.contains(item)
                      ? ({...contexts}..remove(item))
                      : {...contexts, item},
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// On which devices a task shows, and "only this device" (DECISIONS X8).
class DevicesCard extends StatelessWidget {
  const new({
    required this.visibleOn,
    required this.localOnly,
    required this.onVisibleChanged,
    required this.onLocalOnlyChanged,
    required this.onClear,
    super.key,
  });

  final int visibleOn;
  final bool localOnly;
  final ValueChanged<int> onVisibleChanged;
  final ValueChanged<bool> onLocalOnlyChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final shown = DeviceVisibility.fromMask(visibleOn);
    return FieldCard(
      title: l10n.fieldDevices,
      onClear: onClear,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
            child: Wrap(
              spacing: tokens.space.xs,
              runSpacing: tokens.space.xs,
              children: [
                for (final device in DeviceVisibility.values)
                  AppChip(
                    l10n.deviceTitle(device),
                    accent: shown.contains(device),
                    onTap: () => onVisibleChanged(
                      DeviceVisibility.toMask(
                        shown.contains(device)
                            ? ({...shown}..remove(device))
                            : {...shown, device},
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.deviceLocalOnly,
                  style: tokens.typography.body,
                ),
              ),
              AppSwitch(
                value: localOnly,
                onChanged: onLocalOnlyChanged,
                semanticLabel: l10n.deviceLocalOnly,
              ),
            ],
          ),
          Text(l10n.deviceLocalOnlyHint, style: tokens.typography.caption),
        ],
      ),
    );
  }
}

/// Colour and emoji of a task.
class AppearanceCard extends StatelessWidget {
  const new({
    required this.color,
    required this.emoji,
    required this.emojiController,
    required this.onColor,
    required this.onClear,
    super.key,
  });

  final int? color;
  final String? emoji;
  final TextEditingController emojiController;
  final ValueChanged<int> onColor;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FieldCard(
      title: l10n.fieldAppearance,
      onClear: onClear,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ColorSwatchRow(
            label: l10n.projectColorLabel,
            selected: color,
            onChanged: onColor,
            colorLabel: l10n.projectColorOption,
          ),
          AppTextField(controller: emojiController, label: l10n.fieldEmoji),
        ],
      ),
    );
  }
}
