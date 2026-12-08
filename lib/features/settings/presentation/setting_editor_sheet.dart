import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/features/settings/presentation/theme_picker.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the editor for [def] in a bottom sheet: the theme picker for the
/// theme, a list of options for other choices, a +/- stepper for numbers and
/// times. Every change is saved immediately. Toggles and accent swatches
/// need no sheet; the row handles them.
Future<void> showSettingEditor(BuildContext context, SettingDef<Object> def) {
  final labels = SettingLabels(AppLocalizations.of(context));
  if (def.key == AppSettings.theme.key) return showThemePicker(context);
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
          Tappable(
            semanticLabel: labels.option(def, option),
            selected: option == current,
            onTap: () {
              unawaited(_save(ref, def, option));
              Navigator.of(context).pop();
            },
            child: SizedBox(
              width: double.infinity,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      labels.option(def, option),
                      style: tokens.typography.body,
                    ),
                  ),
                  if (option == current)
                    AppIcon(
                      AppIcons.check,
                      size: 20,
                      color: tokens.colors.accentText,
                    ),
                ],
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
    final labels = SettingLabels(l10n, clock12: context.clock12);
    final current = ref.watch(settingProvider<Object>(def)) as int;
    final step = def.step;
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
              icon: AppIcons.remove,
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
              icon: AppIcons.add,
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

  final AppIconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tappable(
      onTap: enabled ? onTap : null,
      semanticLabel: label,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tokens.colors.surfaceMuted,
          borderRadius: tokens.radii.pillRadius,
        ),
        child: AppIcon(
          icon,
          color: enabled ? tokens.colors.text : tokens.colors.textGhost,
        ),
      ),
    );
  }
}
