import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/logging/logging_providers.dart';
import 'package:task_flow/core/settings/setting_def.dart';
import 'package:task_flow/core/settings/settings_store.dart';

part 'settings_providers.g.dart';

@Riverpod(keepAlive: true)
SettingsStore settingsStore(Ref ref) => SettingsStore(
  ref.watch(appDatabaseProvider),
  ref.watch(clockProvider),
  ref.watch(appLoggerProvider),
);

/// Settings rows read before the first frame (`main` overrides this), so the
/// theme is right from the start instead of flashing the default.
@Riverpod(keepAlive: true)
Map<String, String> initialSettings(Ref ref) => const {};

/// Raw stored settings (`key -> JSON`), always available synchronously and
/// refreshed whenever the table changes.
@Riverpod(keepAlive: true)
class SettingsRaw extends _$SettingsRaw {
  @override
  Map<String, String> build() {
    final subscription = ref
        .watch(settingsStoreProvider)
        .watchRaw()
        .listen((rows) => state = rows);
    ref.onDispose(() => unawaited(subscription.cancel()));
    return ref.watch(initialSettingsProvider);
  }
}

/// The current value of [def] (default when nothing is stored). Rebuilds
/// only when this one setting changes.
@riverpod
T setting<T extends Object>(Ref ref, SettingDef<T> def) {
  final raw = ref.watch(settingsRawProvider.select((rows) => rows[def.key]));
  return decodeSetting(def, raw, ref.watch(appLoggerProvider));
}
