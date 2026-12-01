import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Step of the +/- editor per setting type (minutes for time and duration).
int stepFor(SettingDef<Object> def) => switch (def.type) {
  SettingType.timeOfDay => 15,
  SettingType.duration => 5,
  _ => 1,
};

/// Opens the editor for [def] in a bottom sheet: a list of options for
/// choices, a +/- stepper for numbers and times. Every change is saved
/// immediately. Toggles need no sheet; the row flips them.
Future<void> showSettingEditor(BuildContext context, SettingDef<Object> def) {
  final labels = SettingLabels(AppLocalizations.of(context));
  return showAppBottomSheet<void>(
    context,
    title: labels.title(def),
    builder: (context) => switch (def.type) {
      SettingType.choice => _ChoiceEditor(def: def),
      _ => _StepperEditor(def: def),
    },
  );
}

Future<void> _save(WidgetRef ref, SettingDef<Object> def, Object value) =>
    ref.read(settingsStoreProvider).write<Object>(def, value);

class _ChoiceEditor extends ConsumerWidget {
  const new({required this.def});

  final SettingDef<Object> def;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = SettingLabels(AppLocalizations.of(context));
    final current = ref.watch(settingProvider<Object>(def));
    return Column(
      children: [
        for (final option in def.choices)
          Semantics(
            button: true,
            selected: option == current,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                unawaited(_save(ref, def, option));
                Navigator.of(context).pop();
              },
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: tokens.space.minTouch),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        labels.option(def, option),
                        style: tokens.typography.body,
                      ),
                    ),
                    if (option == current)
                      Icon(Icons.check, size: 20, color: tokens.colors.accent),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StepperEditor extends ConsumerWidget {
  const new({required this.def});

  final SettingDef<Object> def;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final labels = SettingLabels(l10n);
    final current = ref.watch(settingProvider<Object>(def)) as int;
    final step = stepFor(def);
    final min = def.min!;
    final max = def.max!;

    void change(int delta) {
      final next = (current + delta).clamp(min, max);
      if (next != current) unawaited(_save(ref, def, next));
    }

    return Column(
      children: [
        Text(labels.description(def), style: tokens.typography.meta),
        SizedBox(height: tokens.space.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _StepButton(
              icon: Icons.remove,
              label: l10n.settingsStepperDecrease,
              enabled: current > min,
              onTap: () => change(-step),
            ),
            SizedBox(
              width: 140,
              child: Text(
                labels.value(def, current),
                textAlign: TextAlign.center,
                style: tokens.typography.timerDigits,
              ),
            ),
            _StepButton(
              icon: Icons.add,
              label: l10n.settingsStepperIncrease,
              enabled: current < max,
              onTap: () => change(step),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.colors.surfaceMuted,
            borderRadius: tokens.radii.pillRadius,
          ),
          child: Icon(
            icon,
            color: enabled ? tokens.colors.text : tokens.colors.textGhost,
          ),
        ),
      ),
    );
  }
}
