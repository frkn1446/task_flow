import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/trash/domain/trash_entry.dart';
import 'package:task_flow/features/trash/presentation/trash_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the trash screen.
const trashLocation = '/trash';

/// The trash (DESIGN §3.13, ROADMAP 1.9.1): what was deleted, with Geri
/// yükle and Kalıcı sil per row, "Boşalt" for all, and how long each item
/// has left.
class TrashScreen extends ConsumerWidget {
  const new({super.key});

  String _kind(AppLocalizations l10n, TrashKind kind) => switch (kind) {
    TrashKind.project => l10n.trashKindProject,
    TrashKind.task => l10n.trashKindTask,
    TrashKind.routine => l10n.trashKindRoutine,
    TrashKind.attachment => l10n.trashKindAttachment,
    TrashKind.checklistItem => l10n.trashKindChecklistItem,
  };

  String _ago(AppLocalizations l10n, DateTime now, DateTime at) {
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(at.year, at.month, at.day)).inDays;
    final when = switch (days) {
      <= 0 => l10n.trashToday,
      1 => l10n.trashYesterday,
      _ => l10n.trashDaysAgo(days),
    };
    return l10n.trashDeletedAgo(when);
  }

  Future<void> _empty(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    int count,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: l10n.trashEmptyConfirmTitle,
      message: l10n.trashEmptyConfirmMessage(count),
      confirmLabel: l10n.trashEmpty,
      destructive: true,
    );
    if (ok) await ref.read(trashRepositoryProvider).empty();
  }

  Future<void> _purge(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    TrashEntry entry,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: l10n.trashPurgeConfirmTitle,
      message: l10n.trashPurgeConfirmMessage(entry.title),
      confirmLabel: l10n.trashPurge,
      destructive: true,
    );
    if (ok) await ref.read(trashRepositoryProvider).purge(entry);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(trashEntriesProvider).value ?? const [];
    final days = ref.watch(settingProvider(AppSettings.trashDays));
    final now = ref.watch(clockProvider).now();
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
                      l10n.trashTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                  if (entries.isNotEmpty)
                    AppButton(
                      label: l10n.trashEmpty,
                      kind: ButtonKind.soft,
                      small: true,
                      onPressed: () =>
                          unawaited(_empty(context, ref, l10n, entries.length)),
                    ),
                ],
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? EmptyState(
                      title: l10n.trashEmptyTitle,
                      message: l10n.trashEmptyMessage(days),
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        tokens.space.pageGutter,
                        0,
                        tokens.space.pageGutter,
                        tokens.space.xxl,
                      ),
                      children: [
                        for (final e in entries)
                          _Row(
                            key: ValueKey('${e.kind.name}:${e.id}'),
                            entry: e,
                            kind: _kind(l10n, e.kind),
                            when: _ago(l10n, now, e.deletedAt),
                            left: l10n.trashDaysLeft(
                              (days - now.difference(e.deletedAt).inDays).clamp(
                                0,
                                days,
                              ),
                            ),
                            l10n: l10n,
                            onRestore: () => unawaited(
                              ref.read(trashRepositoryProvider).restore(e),
                            ),
                            onPurge: () =>
                                unawaited(_purge(context, ref, l10n, e)),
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

class _Row extends StatelessWidget {
  const new({
    required this.entry,
    required this.kind,
    required this.when,
    required this.left,
    required this.l10n,
    required this.onRestore,
    required this.onPurge,
    super.key,
  });

  final TrashEntry entry;
  final String kind;
  final String when;
  final String left;
  final AppLocalizations l10n;
  final VoidCallback onRestore;
  final VoidCallback onPurge;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final detail = [kind, ?entry.subtitle, when, left].join(' · ');
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.title, style: tokens.typography.bodyStrong),
          Text(detail, style: tokens.typography.meta),
          SizedBox(height: tokens.space.xxs),
          Wrap(
            spacing: tokens.space.xs,
            children: [
              AppButton(
                label: l10n.trashRestore,
                small: true,
                kind: ButtonKind.soft,
                icon: AppIcons.restore,
                onPressed: onRestore,
              ),
              AppButton(
                label: l10n.trashPurge,
                small: true,
                kind: ButtonKind.soft,
                onPressed: onPurge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
