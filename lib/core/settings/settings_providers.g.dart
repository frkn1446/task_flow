// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(settingsStore)
final settingsStoreProvider = SettingsStoreProvider._();

final class SettingsStoreProvider
    extends $FunctionalProvider<SettingsStore, SettingsStore, SettingsStore>
    with $Provider<SettingsStore> {
  SettingsStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsStoreHash();

  @$internal
  @override
  $ProviderElement<SettingsStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SettingsStore create(Ref ref) {
    return settingsStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsStore>(value),
    );
  }
}

String _$settingsStoreHash() => r'e45574648f5da454591233e80d2860c389abf66a';

/// Settings rows read before the first frame (`main` overrides this), so the
/// theme is right from the start instead of flashing the default.

@ProviderFor(initialSettings)
final initialSettingsProvider = InitialSettingsProvider._();

/// Settings rows read before the first frame (`main` overrides this), so the
/// theme is right from the start instead of flashing the default.

final class InitialSettingsProvider
    extends
        $FunctionalProvider<
          Map<String, String>,
          Map<String, String>,
          Map<String, String>
        >
    with $Provider<Map<String, String>> {
  /// Settings rows read before the first frame (`main` overrides this), so the
  /// theme is right from the start instead of flashing the default.
  InitialSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialSettingsHash();

  @$internal
  @override
  $ProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, String> create(Ref ref) {
    return initialSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$initialSettingsHash() => r'd024818e6ec4a4ee813868b5f75a2a841db3020b';

/// Raw stored settings (`key -> JSON`), always available synchronously and
/// refreshed whenever the table changes.

@ProviderFor(SettingsRaw)
final settingsRawProvider = SettingsRawProvider._();

/// Raw stored settings (`key -> JSON`), always available synchronously and
/// refreshed whenever the table changes.
final class SettingsRawProvider
    extends $NotifierProvider<SettingsRaw, Map<String, String>> {
  /// Raw stored settings (`key -> JSON`), always available synchronously and
  /// refreshed whenever the table changes.
  SettingsRawProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRawProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRawHash();

  @$internal
  @override
  SettingsRaw create() => SettingsRaw();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$settingsRawHash() => r'a3f442e16ec070b2c56887fbf0f615ac5b591965';

/// Raw stored settings (`key -> JSON`), always available synchronously and
/// refreshed whenever the table changes.

abstract class _$SettingsRaw extends $Notifier<Map<String, String>> {
  Map<String, String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<String, String>, Map<String, String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, String>, Map<String, String>>,
              Map<String, String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The current value of [def] (default when nothing is stored). Rebuilds
/// only when this one setting changes.

@ProviderFor(setting)
final settingProvider = SettingFamily._();

/// The current value of [def] (default when nothing is stored). Rebuilds
/// only when this one setting changes.

final class SettingProvider<T extends Object>
    extends $FunctionalProvider<T, T, T>
    with $Provider<T> {
  /// The current value of [def] (default when nothing is stored). Rebuilds
  /// only when this one setting changes.
  SettingProvider._({
    required SettingFamily super.from,
    required SettingDef<T> super.argument,
  }) : super(
         retry: null,
         name: r'settingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$settingHash();

  @override
  String toString() {
    return r'settingProvider'
        '<${T}>'
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<T> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  T create(Ref ref) {
    final argument = this.argument as SettingDef<T>;
    return setting<T>(ref, argument);
  }

  $R _captureGenerics<$R>($R Function<T extends Object>() cb) {
    return cb<T>();
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(T value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<T>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SettingProvider &&
        other.runtimeType == runtimeType &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, argument);
  }
}

String _$settingHash() => r'09be560a9195ba1af16548a0af91e5398ed4a1d0';

/// The current value of [def] (default when nothing is stored). Rebuilds
/// only when this one setting changes.

final class SettingFamily extends $Family {
  SettingFamily._()
    : super(
        retry: null,
        name: r'settingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The current value of [def] (default when nothing is stored). Rebuilds
  /// only when this one setting changes.

  SettingProvider<T> call<T extends Object>(SettingDef<T> def) =>
      SettingProvider<T>._(argument: def, from: this);

  @override
  String toString() => r'settingProvider';

  /// {@macro riverpod.override_with}
  Override overrideWith(
    T Function<T extends Object>(Ref ref, SettingDef<T> args) create,
  ) => $FamilyOverride(
    from: this,
    createElement: (pointer) {
      final provider = pointer.origin as SettingProvider;
      return provider._captureGenerics(<T extends Object>() {
        provider as SettingProvider<T>;
        final argument = provider.argument as SettingDef<T>;
        return provider
            .$view(create: (ref) => create(ref, argument))
            .$createElement(pointer);
      });
    },
  );
}
