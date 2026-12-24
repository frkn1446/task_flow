import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The repeat rules that do not go by weekdays.
const List<RuleType> specialRuleTypes = [
  RuleType.everyNDays,
  RuleType.monthlyDay,
  RuleType.timesPerWeek,
];

/// "Özel tekrar" (DNT-34 E): every N days, a day of the month, N times a
/// week, or none of them. [onChanged] gets the rule; `null` with `valid`
/// means none, without it the number is unusable.
class SpecialRuleEditor extends StatefulWidget {
  const new({
    required this.rule,
    required this.onChanged,
    required this.showErrors,
    super.key,
  });

  final RecurrenceRule? rule;
  final void Function(RecurrenceRule? rule, {required bool valid}) onChanged;

  /// Whether an unusable number shows its error text.
  final bool showErrors;

  @override
  State<SpecialRuleEditor> createState() => _SpecialRuleEditorState();
}

class _SpecialRuleEditorState extends State<SpecialRuleEditor> {
  final _number = TextEditingController();
  RuleType? _type;

  /// The rule last reported, to tell an outside change from our own.
  RecurrenceRule? _reported;

  @override
  void initState() {
    super.initState();
    _load(widget.rule);
  }

  @override
  void didUpdateWidget(SpecialRuleEditor old) {
    super.didUpdateWidget(old);
    if (widget.rule != old.rule && widget.rule != _reported) {
      _load(widget.rule);
    }
  }

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _load(RecurrenceRule? rule) {
    _reported = rule;
    _type = rule?.type;
    _number.text = switch (rule?.type) {
      null => '',
      RuleType.everyNDays => '${rule!.n}',
      _ => '${rule!.value}',
    };
  }

  RecurrenceRule? get _rule {
    final value = int.tryParse(_number.text.trim());
    if (value == null || value < 1) return null;
    return switch (_type) {
      RuleType.everyNDays when value <= 3650 => RecurrenceRule.everyNDays(
        value,
      ),
      RuleType.monthlyDay when value <= 31 => RecurrenceRule.monthlyDay(value),
      RuleType.timesPerWeek when value <= 7 => RecurrenceRule.timesPerWeek(
        value,
      ),
      _ => null,
    };
  }

  void _pick(RuleType? type) {
    _type = type;
    _number.text = switch (type) {
      RuleType.everyNDays => '2',
      RuleType.monthlyDay => '1',
      RuleType.timesPerWeek => '3',
      _ => '',
    };
    _report();
  }

  void _report() {
    final rule = _rule;
    setState(() => _reported = rule);
    widget.onChanged(rule, valid: _type == null || rule != null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = _type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceRow<RuleType?>(
          label: l10n.jobSpecialRule,
          choices: [
            Choice(null, l10n.jobSpecialRuleNone),
            for (final t in specialRuleTypes) Choice(t, l10n.ruleTypeTitle(t)),
          ],
          selected: type,
          onChanged: _pick,
        ),
        if (type != null) ...[
          SizedBox(height: context.tokens.space.sm),
          AppTextField(
            key: const ValueKey('rule-number'),
            controller: _number,
            label: switch (type) {
              RuleType.everyNDays => l10n.ruleEveryNLabel,
              RuleType.monthlyDay => l10n.ruleMonthDayLabel,
              _ => l10n.ruleCountLabel,
            },
            keyboardType: TextInputType.number,
            errorText: widget.showErrors && _rule == null
                ? l10n.ruleNumberInvalid
                : null,
            onChanged: (_) => _report(),
          ),
        ],
      ],
    );
  }
}
