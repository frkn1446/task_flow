import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The editable state of a repeat rule: the type, the chosen weekdays and
/// the three numbers, each in its own text field. [toRule] turns it into a
/// [RecurrenceRule], or `null` while it is not valid.
class RuleDraft {
  new(RecurrenceRule rule)
    : type = rule.type,
      days = {...rule.days},
      every = TextEditingController(
        text: rule.type == RuleType.everyNDays ? '${rule.n}' : '2',
      ),
      monthDay = TextEditingController(
        text: rule.type == RuleType.monthlyDay ? '${rule.value}' : '1',
      ),
      count = TextEditingController(
        text: rule.type == RuleType.timesPerWeek ? '${rule.value}' : '3',
      );

  RuleType type;
  final Set<int> days;
  final TextEditingController every;
  final TextEditingController monthDay;
  final TextEditingController count;

  /// An empty weekday set stays empty until the user picks one.
  void dispose() {
    every.dispose();
    monthDay.dispose();
    count.dispose();
  }

  int? _number(TextEditingController c, int min, int max) {
    final value = int.tryParse(c.text.trim());
    return value == null || value < min || value > max ? null : value;
  }

  bool get everyValid => _number(every, 1, 3650) != null;
  bool get monthDayValid => _number(monthDay, 1, 31) != null;
  bool get countValid => _number(count, 1, 7) != null;

  /// Whether the fields the current type needs are valid.
  bool get isValid => switch (type) {
    RuleType.weekly => days.isNotEmpty,
    RuleType.everyNDays => everyValid,
    RuleType.monthlyDay => monthDayValid,
    RuleType.timesPerWeek => countValid,
    _ => true,
  };

  /// The rule, or `null` when [isValid] is false.
  RecurrenceRule? toRule() {
    if (!isValid) return null;
    return switch (type) {
      RuleType.daily => const RecurrenceRule.daily(),
      RuleType.weekdays => const RecurrenceRule.weekdays(),
      RuleType.weekends => const RecurrenceRule.weekends(),
      RuleType.weekly => RecurrenceRule.weekly(days),
      RuleType.everyNDays => RecurrenceRule.everyNDays(
        _number(every, 1, 3650)!,
      ),
      RuleType.monthlyDay => RecurrenceRule.monthlyDay(
        _number(monthDay, 1, 31)!,
      ),
      RuleType.timesPerWeek => RecurrenceRule.timesPerWeek(
        _number(count, 1, 7)!,
      ),
    };
  }
}

/// Picks a repeat rule of any type (ROADMAP 1.5.3): the type chips and,
/// under them, the fields that type needs.
class RuleEditor extends StatelessWidget {
  const new({
    required this.draft,
    required this.onChanged,
    required this.showErrors,
    super.key,
  });

  final RuleDraft draft;
  final VoidCallback onChanged;

  /// Whether invalid fields show their error text.
  final bool showErrors;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceRow<RuleType>(
          label: l10n.routineRuleLabel,
          choices: [
            for (final type in RuleType.values)
              Choice(type, l10n.ruleTypeTitle(type)),
          ],
          selected: draft.type,
          onChanged: (type) {
            draft.type = type;
            onChanged();
          },
        ),
        if (draft.type == RuleType.weekly) ...[
          SizedBox(height: tokens.space.sm),
          Text(l10n.ruleDaysLabel, style: tokens.typography.caption),
          SizedBox(height: tokens.space.xxs),
          Wrap(
            spacing: tokens.space.xs,
            children: [
              for (var day = 1; day <= 7; day++)
                AppChip(
                  l10n.weekdayName(day),
                  accent: draft.days.contains(day),
                  onTap: () {
                    if (!draft.days.remove(day)) draft.days.add(day);
                    onChanged();
                  },
                ),
            ],
          ),
          if (showErrors && draft.days.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: tokens.space.xxs),
              child: Text(
                l10n.ruleWeeklyNeedsDay,
                style: tokens.typography.caption.copyWith(
                  color: tokens.colors.danger,
                ),
              ),
            ),
        ],
        if (draft.type == RuleType.everyNDays) ...[
          SizedBox(height: tokens.space.sm),
          _number(context, draft.every, l10n.ruleEveryNLabel, draft.everyValid),
        ],
        if (draft.type == RuleType.monthlyDay) ...[
          SizedBox(height: tokens.space.sm),
          _number(
            context,
            draft.monthDay,
            l10n.ruleMonthDayLabel,
            draft.monthDayValid,
          ),
        ],
        if (draft.type == RuleType.timesPerWeek) ...[
          SizedBox(height: tokens.space.sm),
          _number(context, draft.count, l10n.ruleCountLabel, draft.countValid),
        ],
      ],
    );
  }

  Widget _number(
    BuildContext context,
    TextEditingController controller,
    String label,
    bool valid,
  ) => AppTextField(
    controller: controller,
    label: label,
    keyboardType: TextInputType.number,
    errorText: showErrors && !valid
        ? AppLocalizations.of(context).ruleNumberInvalid
        : null,
    onChanged: (_) => onChanged(),
  );
}
