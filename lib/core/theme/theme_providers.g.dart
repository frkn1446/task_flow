// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The theme chosen in settings (`appearance.theme`).

@ProviderFor(selectedThemeId)
final selectedThemeIdProvider = SelectedThemeIdProvider._();

/// The theme chosen in settings (`appearance.theme`).

final class SelectedThemeIdProvider
    extends $FunctionalProvider<AppThemeId, AppThemeId, AppThemeId>
    with $Provider<AppThemeId> {
  /// The theme chosen in settings (`appearance.theme`).
  SelectedThemeIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedThemeIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedThemeIdHash();

  @$internal
  @override
  $ProviderElement<AppThemeId> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppThemeId create(Ref ref) {
    return selectedThemeId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppThemeId value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppThemeId>(value),
    );
  }
}

String _$selectedThemeIdHash() => r'6f564d2bce7dc00e602c69569e74b3ee940b739c';

/// Light, dark or follow the system (`appearance.mode`).

@ProviderFor(selectedThemeMode)
final selectedThemeModeProvider = SelectedThemeModeProvider._();

/// Light, dark or follow the system (`appearance.mode`).

final class SelectedThemeModeProvider
    extends $FunctionalProvider<ThemeMode, ThemeMode, ThemeMode>
    with $Provider<ThemeMode> {
  /// Light, dark or follow the system (`appearance.mode`).
  SelectedThemeModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedThemeModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedThemeModeHash();

  @$internal
  @override
  $ProviderElement<ThemeMode> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeMode create(Ref ref) {
    return selectedThemeMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$selectedThemeModeHash() => r'2b08e49f025824c6f29be14ef9e8d40eba3fbe24';

/// `ThemeData` for the chosen theme in light.

@ProviderFor(lightThemeData)
final lightThemeDataProvider = LightThemeDataProvider._();

/// `ThemeData` for the chosen theme in light.

final class LightThemeDataProvider
    extends $FunctionalProvider<ThemeData, ThemeData, ThemeData>
    with $Provider<ThemeData> {
  /// `ThemeData` for the chosen theme in light.
  LightThemeDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lightThemeDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lightThemeDataHash();

  @$internal
  @override
  $ProviderElement<ThemeData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeData create(Ref ref) {
    return lightThemeData(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeData>(value),
    );
  }
}

String _$lightThemeDataHash() => r'526de1b16759b24c6ccd6ef4000de3b73697a879';

/// `ThemeData` for the chosen theme in dark.

@ProviderFor(darkThemeData)
final darkThemeDataProvider = DarkThemeDataProvider._();

/// `ThemeData` for the chosen theme in dark.

final class DarkThemeDataProvider
    extends $FunctionalProvider<ThemeData, ThemeData, ThemeData>
    with $Provider<ThemeData> {
  /// `ThemeData` for the chosen theme in dark.
  DarkThemeDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'darkThemeDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$darkThemeDataHash();

  @$internal
  @override
  $ProviderElement<ThemeData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeData create(Ref ref) {
    return darkThemeData(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeData>(value),
    );
  }
}

String _$darkThemeDataHash() => r'7f97ed02db5105e27063da5517d82681a7547bca';
