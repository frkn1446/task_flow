import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The seven weekdays as one row of buttons.
class DayButtons extends StatelessWidget {
  const new({
    required this.selected,
    required this.onToggle,
    this.errorText,
    super.key,
  });

  final Set<int> selected;
  final ValueChanged<int> onToggle;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var day = 1; day <= 7; day++)
              Expanded(
                child: Tappable(
                  key: ValueKey('day:$day'),
                  onTap: () => onToggle(day),
                  selected: selected.contains(day),
                  semanticLabel: l10n.weekdayLong('$day'),
                  minSize: 1,
                  child: Container(
                    height: tokens.space.minTouch,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected.contains(day)
                          ? colors.accentStrong
                          : colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(tokens.radii.control),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.weekdayName(day),
                        style: tokens.typography.caption.copyWith(
                          color: selected.contains(day)
                              ? colors.onAccentStrong
                              : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (errorText != null)
          Padding(
            padding: EdgeInsets.only(top: tokens.space.xxs),
            child: Text(
              errorText!,
              style: tokens.typography.caption.copyWith(color: colors.danger),
            ),
          ),
      ],
    );
  }
}

/// The durations offered in one tap.
const quickDurations = [10, 25, 45, 60];

/// "Süre": none, four quick ones, or typed minutes. When the steps have
/// lengths, no duration of its own means their sum: the first choice says so
/// instead of "Yok" (DNT-35).
class DurationChoice extends StatelessWidget {
  const new({
    required this.minutes,
    required this.onChanged,
    this.stepsMinutes,
    super.key,
  });

  final int? minutes;

  /// What the steps add up to; `null` when they have no lengths.
  final int? stepsMinutes;
  final ValueChanged<int?> onChanged;

  Future<void> _custom(BuildContext context) async {
    final value = await showAppBottomSheet<int>(
      context,
      title: AppLocalizations.of(context).jobDurationAsk,
      builder: (_) => _MinutesForm(initial: minutes),
    );
    if (value != null) onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final custom = minutes != null && !quickDurations.contains(minutes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.jobDuration, style: tokens.typography.caption),
        SizedBox(height: tokens.space.xxs),
        Wrap(
          spacing: tokens.space.xs,
          children: [
            AppChip(
              stepsMinutes == null
                  ? l10n.jobDurationNone
                  : l10n.jobDurationFromSteps(
                      formatMinutes(Minutes(stepsMinutes!)),
                    ),
              accent: minutes == null,
              onTap: () => onChanged(null),
            ),
            for (final m in quickDurations)
              AppChip(
                formatMinutes(Minutes(m)),
                accent: minutes == m,
                onTap: () => onChanged(m),
              ),
            AppChip(
              custom
                  ? formatMinutes(Minutes(minutes!))
                  : l10n.jobDurationCustom,
              accent: custom,
              onTap: () => unawaited(_custom(context)),
            ),
          ],
        ),
      ],
    );
  }
}

class _MinutesForm extends StatefulWidget {
  const new({required this.initial});

  final int? initial;

  @override
  State<_MinutesForm> createState() => _MinutesFormState();
}

class _MinutesFormState extends State<_MinutesForm> {
  late final _text = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial}',
  );
  bool _showError = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_text.text.trim());
    if (value == null || value < 1 || value > 12 * 60) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          key: const ValueKey('job-minutes'),
          controller: _text,
          label: '',
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          errorText: _showError ? l10n.jobDurationInvalid : null,
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: context.tokens.space.md),
        AppButton(label: l10n.actionConfirm, expand: true, onPressed: _submit),
      ],
    );
  }
}

/// The line that opens and closes a part of the form; [summary] tells what
/// is filled in while it is closed.
class FoldHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.open,
    required this.onTap,
    this.summary,
    super.key,
  });

  final String title;
  final bool open;
  final VoidCallback onTap;
  final String? summary;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tappable(
      onTap: onTap,
      selected: open,
      semanticLabel: title,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.space.minTouch),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: tokens.typography.bodyStrong),
                  if (!open && (summary ?? '').isNotEmpty)
                    Text(
                      summary!,
                      style: tokens.typography.meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            AppIcon(
              open ? AppIcons.chevronUp : AppIcons.chevronDown,
              size: 18,
              color: tokens.colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// The frame of the edit page: back, title, menu, the fields and the save
/// button that stays in sight.
class JobEditFrame extends StatelessWidget {
  const new({
    required this.onBack,
    required this.children,
    this.empty,
    this.onMenu,
    this.onSave,
    super.key,
  });

  final VoidCallback onBack;
  final List<Widget> children;

  /// Shown instead of the fields: the job is gone or still loading.
  final Widget? empty;
  final VoidCallback? onMenu;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    onTap: onBack,
                    semanticLabel: l10n.actionBack,
                    child: AppIcon(
                      AppIcons.chevronLeft,
                      color: tokens.colors.text,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      l10n.jobEditTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                  if (onMenu != null)
                    AppIconButton(
                      icon: AppIcons.more,
                      onPressed: onMenu,
                      semanticLabel: l10n.jobMenu,
                      style: IconButtonStyle.soft,
                    ),
                ],
              ),
            ),
            Expanded(
              child:
                  empty ??
                  ListView(
                    padding: EdgeInsets.fromLTRB(
                      tokens.space.pageGutter,
                      tokens.space.xs,
                      tokens.space.pageGutter,
                      tokens.space.xl,
                    ),
                    children: children,
                  ),
            ),
            if (empty == null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.space.pageGutter,
                  tokens.space.xs,
                  tokens.space.pageGutter,
                  tokens.space.sm,
                ),
                child: AppButton(
                  key: const ValueKey('job-save'),
                  label: l10n.jobSave,
                  expand: true,
                  onPressed: onSave,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
