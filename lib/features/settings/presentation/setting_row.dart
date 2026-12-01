import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/setting_editor_sheet.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// One line of the settings list: name, short description, current value
/// and, when the value differs from the default, a "varsayılana dön" button.
/// Tapping edits the value (toggles flip right away).
class SettingRow extends ConsumerWidget {
  const new({required this.def, super.key});

  final SettingDef<Object> def;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final labels = SettingLabels(l10n);
    final value = ref.watch(settingProvider<Object>(def));
    final modified = value != def.defaultValue;

    void edit() {
      if (def.type == SettingType.toggle) {
        unawaited(
          ref.read(settingsStoreProvider).write<Object>(def, !(value as bool)),
        );
      } else {
        unawaited(showSettingEditor(context, def));
      }
    }

    Future<void> reset() async {
      final store = ref.read(settingsStoreProvider);
      await store.reset(def);
      unawaited(
        ref
            .read(undoSnackbarServiceProvider)
            .show(
              l10n.settingsResetDone,
              onUndo: () => store.write<Object>(def, value),
            ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: tokens.colors.dividerRow)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: '${labels.title(def)}, ${labels.value(def, value)}',
              excludeSemantics: true,
              onTap: edit,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: edit,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: tokens.space.minTouch),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: tokens.space.rowPaddingV,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                labels.title(def),
                                style: tokens.typography.bodyStrong,
                              ),
                              SizedBox(height: tokens.space.xxs / 2),
                              Text(
                                labels.description(def),
                                style: tokens.typography.caption,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: tokens.space.sm),
                        _ValueView(def: def, value: value),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (modified)
            Semantics(
              button: true,
              label: l10n.settingsResetToDefault,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => unawaited(reset()),
                child: SizedBox(
                  width: tokens.space.minTouch,
                  height: tokens.space.minTouch,
                  child: Icon(
                    Icons.restart_alt,
                    size: 20,
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ),
            )
          else
            SizedBox(width: tokens.space.minTouch),
        ],
      ),
    );
  }
}

class _ValueView extends StatelessWidget {
  const new({required this.def, required this.value});

  final SettingDef<Object> def;
  final Object value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = SettingLabels(AppLocalizations.of(context));
    if (def.type == SettingType.toggle) {
      return Switch(
        value: value as bool,
        onChanged: null,
        activeThumbColor: tokens.colors.onAccent,
        activeTrackColor: tokens.colors.accent,
        inactiveThumbColor: tokens.colors.surface,
        inactiveTrackColor: tokens.colors.checkboxBorder,
        trackOutlineColor: const WidgetStatePropertyAll(Color(0x00000000)),
      );
    }
    return Text(
      labels.value(def, value),
      style: tokens.typography.meta.copyWith(color: tokens.colors.accent),
    );
  }
}
