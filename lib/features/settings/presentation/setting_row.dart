import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/setting_editor_sheet.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// One line of the settings list: name, short description, current value
/// and, when the value differs from the default, a "varsayılana dön" button.
/// Tapping edits the value (toggles flip right away, accent swatches pick).
class SettingRow extends ConsumerWidget {
  const new({required this.def, this.divider = true, super.key});

  final SettingDef<Object> def;

  /// A line under the row; off for the last row of a group.
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final labels = SettingLabels(l10n, clock12: context.clock12);
    final value = ref.watch(settingProvider<Object>(def));
    final modified = value != def.defaultValue;

    Future<void> writeThen(Object next) async {
      await ref.read(settingsStoreProvider).write<Object>(def, next);
      // Do Not Disturb needs the user's access: send them to the system
      // screen that grants it (ROADMAP 1.8.11).
      if (def.key == AppSettings.timerDnd.key && next == true) {
        final port = ref.read(timerNotificationPortProvider);
        if (!await port.dndAccess()) {
          await port.openSettings(SystemSettingsPage.dnd);
        }
      }
    }

    void write(Object next) => unawaited(writeThen(next));

    void edit() {
      if (def.type == SettingType.toggle) {
        write(!(value as bool));
      } else if (def.type != SettingType.swatch) {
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

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labels.title(def), style: tokens.typography.bodyStrong),
        SizedBox(height: tokens.space.xxs / 2),
        Text(labels.description(def), style: tokens.typography.caption),
      ],
    );

    final valueView = switch (def.type) {
      SettingType.toggle => AppSwitch(
        value: value as bool,
        onChanged: write,
        semanticLabel: labels.title(def),
      ),
      SettingType.swatch => _Swatches(
        label: labels.title(def),
        selected: value as int,
        onSelected: write,
      ),
      _ => Text(
        labels.value(def, value),
        style: tokens.typography.meta.copyWith(color: tokens.colors.accentText),
      ),
    };

    final isSimple =
        def.type != SettingType.toggle && def.type != SettingType.swatch;
    // With large text the value takes a line of its own.
    final stacked =
        def.type != SettingType.toggle &&
        MediaQuery.textScalerOf(context).scale(10) > 14;
    return Container(
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: tokens.colors.dividerRow))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: _RowSemantics(
              enabled: isSimple,
              label: '${labels.title(def)}, ${labels.value(def, value)}',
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
                    child: stacked
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              info,
                              SizedBox(height: tokens.space.xs),
                              valueView,
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(child: info),
                              SizedBox(width: tokens.space.sm),
                              valueView,
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
          if (modified)
            Tappable(
              onTap: () => unawaited(reset()),
              semanticLabel: l10n.settingsResetToDefault,
              child: AppIcon(
                AppIcons.restore,
                size: 20,
                color: tokens.colors.textSecondary,
              ),
            )
          else
            SizedBox(width: tokens.space.minTouch),
        ],
      ),
    );
  }
}

/// The four accent colours of the active theme.
class _Swatches extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final options = tokens.colors.accentOptions;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < options.length; i++)
          Tappable(
            onTap: () => onSelected(i),
            semanticLabel: '$label ${i + 1}',
            selected: i == selected,
            minSize: 36,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: options[i],
                shape: BoxShape.circle,
                border: Border.all(
                  color: i == selected
                      ? tokens.colors.text
                      : tokens.colors.divider,
                  width: i == selected ? 2 : 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Reads the whole row as one button for plain values; rows that hold their
/// own controls (switch, swatches) keep their children's semantics.
class _RowSemantics extends StatelessWidget {
  const new({
    required this.enabled,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final bool enabled;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: child,
    );
  }
}
