import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/suggest/suggest.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/suggest/presentation/suggest_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/today/presentation/today_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the suggestion screen.
const suggestLocation = '/suggest';

/// Minutes offered as quick choices.
const suggestChoices = [15, 30, 45, 60, 90];

/// "Şimdi ne yapsam?" (DESIGN §3.4, ROADMAP 3.1.3): how much time, what
/// energy, then one suggestion card with "Başla", "Başka öner" and "Bugün
/// değil"; a job that does not fit is offered for splitting.
class SuggestScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SuggestScreen> createState() => _SuggestScreenState();
}

class _SuggestScreenState extends ConsumerState<SuggestScreen> {
  /// `null` = the free time left today.
  int? _minutes;
  int? _energy;
  int _index = 0;

  void _set(void Function() change) => setState(() {
    change();
    _index = 0;
  });

  String _reason(AppLocalizations l10n, SuggestReason r) => switch (r.kind) {
    SuggestReasonKind.deadline =>
      r.value! > 0
          ? l10n.suggestReasonDeadline('${r.value}')
          : r.value == 0
          ? l10n.suggestReasonDeadlineToday
          : l10n.suggestReasonOverdue('${-r.value!}'),
    SuggestReasonKind.paceBehind => l10n.suggestReasonPace(r.name ?? ''),
    SuggestReasonKind.routineDue => l10n.suggestReasonRoutine,
    SuggestReasonKind.highPriority => l10n.suggestReasonPriority,
    SuggestReasonKind.projectIdle => l10n.suggestReasonIdle('${r.value}'),
    SuggestReasonKind.energyFit => l10n.suggestReasonEnergy,
    SuggestReasonKind.ifTimeAllows => l10n.suggestReasonPool,
  };

  Future<void> _start(SuggestCandidate c) async {
    final id = c.id.substring(2);
    final isRoutine = c.id.startsWith('r:');
    await ref
        .read(timerActionsProvider)
        .start(
          context,
          isRoutine ? TimerTargetType.routine : TimerTargetType.task,
          targetId: id,
        );
    if (!mounted) return;
    // Only a stepped routine has a page of its own (DNT-34).
    final stepped =
        isRoutine &&
        (await ref.read(routineRepositoryProvider).get(id))!.kind.hasSteps;
    if (!mounted) return;
    if (stepped) {
      unawaited(context.push('/routines/$id/run'));
    } else if (context.canPop()) {
      context.pop();
    }
  }

  Future<void> _snooze(SuggestCandidate c) => ref
      .read(snoozeRepositoryProvider)
      .snooze(
        targetType: c.id.startsWith('r:') ? 'routine' : 'task',
        targetId: c.id,
        date: ref.read(todayProvider),
      );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final bit = deviceVisibleBit(context);
    final free = ref.watch(suggestDefaultMinutesProvider(bit));
    final minutes = _minutes ?? free;
    final result = ref.watch(suggestionsProvider(bit, minutes, _energy));
    final ranked = result.ranked;
    final current = _index < ranked.length ? ranked[_index] : null;
    final gutter = tokens.space.pageGutter;
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, tokens.space.xxl),
          children: [
            Row(
              children: [
                Tappable(
                  onTap: context.closeScreen,
                  semanticLabel: l10n.runClose,
                  minSize: 44,
                  child: AppIcon(AppIcons.close, color: tokens.colors.text),
                ),
                Expanded(
                  child: Text(
                    l10n.screenSuggestTitle,
                    style: tokens.typography.heading,
                  ),
                ),
              ],
            ),
            SectionHeader(l10n.suggestHowLong),
            Wrap(
              spacing: tokens.space.xs,
              runSpacing: tokens.space.xs,
              children: [
                AppChip(
                  '${l10n.suggestFree}: ${formatMinutes(Minutes(free))}',
                  accent: _minutes == null,
                  onTap: () => _set(() => _minutes = null),
                ),
                for (final m in suggestChoices)
                  AppChip(
                    formatMinutes(Minutes(m)),
                    accent: _minutes == m,
                    onTap: () => _set(() => _minutes = m),
                  ),
              ],
            ),
            SectionHeader(l10n.suggestEnergyTitle),
            Wrap(
              spacing: tokens.space.xs,
              children: [
                AppChip(
                  l10n.suggestEnergyAny,
                  accent: _energy == null,
                  onTap: () => _set(() => _energy = null),
                ),
                AppChip(
                  l10n.energyLow,
                  accent: _energy == 0,
                  onTap: () => _set(() => _energy = 0),
                ),
                AppChip(
                  l10n.energyMedium,
                  accent: _energy == 1,
                  onTap: () => _set(() => _energy = 1),
                ),
                AppChip(
                  l10n.energyHigh,
                  accent: _energy == 2,
                  onTap: () => _set(() => _energy = 2),
                ),
              ],
            ),
            SizedBox(height: tokens.space.md),
            if (current != null)
              _Card(
                key: ValueKey('suggest-${current.candidate.id}'),
                suggestion: current,
                reasons: [for (final r in current.reasons) _reason(l10n, r)],
                onStart: () => unawaited(_start(current.candidate)),
                onOther: () => setState(() => _index++),
                onNotToday: () => unawaited(_snooze(current.candidate)),
              )
            else if (ranked.isNotEmpty)
              Text(
                l10n.suggestNoMore,
                key: const ValueKey('suggest-no-more'),
                style: tokens.typography.bodyStrong,
              )
            else if (result.split != null)
              _SplitHint(candidate: result.split!.candidate)
            else
              Text(
                l10n.suggestNone,
                key: const ValueKey('suggest-none'),
                style: tokens.typography.bodyStrong,
              ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const new({
    required this.suggestion,
    required this.reasons,
    required this.onStart,
    required this.onOther,
    required this.onNotToday,
    super.key,
  });

  final Suggestion suggestion;
  final List<String> reasons;
  final VoidCallback onStart;
  final VoidCallback onOther;
  final VoidCallback onNotToday;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final c = suggestion.candidate;
    return Container(
      padding: EdgeInsets.all(tokens.space.md),
      decoration: BoxDecoration(
        border: Border.all(color: tokens.colors.divider),
        borderRadius: BorderRadius.circular(tokens.radii.card),
        color: tokens.colors.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (c.projectName != null)
            Text(c.projectName!, style: tokens.typography.caption),
          Text(c.title, style: tokens.typography.heading),
          Text(
            formatMinutes(Minutes(c.durationMin)),
            style: tokens.typography.meta,
          ),
          SizedBox(height: tokens.space.xs),
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            children: [
              for (final r in reasons)
                AppChip(r, key: ValueKey('suggest-reason-$r')),
            ],
          ),
          SizedBox(height: tokens.space.md),
          AppButton(label: l10n.suggestStart, expand: true, onPressed: onStart),
          SizedBox(height: tokens.space.xs),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.suggestOther,
                  kind: ButtonKind.soft,
                  onPressed: onOther,
                ),
              ),
              SizedBox(width: tokens.space.xs),
              Expanded(
                child: AppButton(
                  label: l10n.suggestNotToday,
                  kind: ButtonKind.soft,
                  onPressed: onNotToday,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SplitHint extends StatelessWidget {
  const new({required this.candidate});

  final SuggestCandidate candidate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Column(
      key: const ValueKey('suggest-split'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(candidate.title, style: tokens.typography.heading),
        SizedBox(height: tokens.space.xs),
        Text(
          l10n.suggestSplit(formatMinutes(Minutes(candidate.durationMin))),
          style: tokens.typography.bodyStrong,
        ),
        SizedBox(height: tokens.space.sm),
        if (candidate.id.startsWith('t:'))
          AppButton(
            label: l10n.suggestSplitButton,
            onPressed: () => unawaited(
              context.push('/task/${candidate.id.substring(2)}?open=checklist'),
            ),
          ),
      ],
    );
  }
}
