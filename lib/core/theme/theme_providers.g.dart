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

/// The text size multiplier chosen in settings (`appearance.textScale`,
/// percent) as a factor: 100 % → 1.0. It multiplies the system font scale.

@ProviderFor(appTextScale)
final appTextScaleProvider = AppTextScaleProvider._();

/// The text size multiplier chosen in settings (`appearance.textScale`,
/// percent) as a factor: 100 % → 1.0. It multiplies the system font scale.

final class AppTextScaleProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  /// The text size multiplier chosen in settings (`appearance.textScale`,
  /// percent) as a factor: 100 % → 1.0. It multiplies the system font scale.
  AppTextScaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appTextScaleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appTextScaleHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return appTextScale(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$appTextScaleHash() => r'96bb3a1cdd6f708c458dbfead9c410cb6a574571';

/// The font family chosen in settings (`appearance.font`); `null` keeps the
/// theme's own.

@ProviderFor(selectedFontFamily)
final selectedFontFamilyProvider = SelectedFontFamilyProvider._();

/// The font family chosen in settings (`appearance.font`); `null` keeps the
/// theme's own.

final class SelectedFontFamilyProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The font family chosen in settings (`appearance.font`); `null` keeps the
  /// theme's own.
  SelectedFontFamilyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedFontFamilyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedFontFamilyHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return selectedFontFamily(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$selectedFontFamilyHash() =>
    r'69a1f9ef806132aa42eae13b83b574c8a521ef96';

/// Tokens of the chosen theme in light (with accent and contrast options).

@ProviderFor(lightTokens)
final lightTokensProvider = LightTokensProvider._();

/// Tokens of the chosen theme in light (with accent and contrast options).

final class LightTokensProvider
    extends $FunctionalProvider<ThemeTokens, ThemeTokens, ThemeTokens>
    with $Provider<ThemeTokens> {
  /// Tokens of the chosen theme in light (with accent and contrast options).
  LightTokensProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lightTokensProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lightTokensHash();

  @$internal
  @override
  $ProviderElement<ThemeTokens> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeTokens create(Ref ref) {
    return lightTokens(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeTokens value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeTokens>(value),
    );
  }
}

String _$lightTokensHash() => r'bab8391c33805005be591784ef682ed5c60317ae';

/// Tokens of the chosen theme in dark.

@ProviderFor(darkTokens)
final darkTokensProvider = DarkTokensProvider._();

/// Tokens of the chosen theme in dark.

final class DarkTokensProvider
    extends $FunctionalProvider<ThemeTokens, ThemeTokens, ThemeTokens>
    with $Provider<ThemeTokens> {
  /// Tokens of the chosen theme in dark.
  DarkTokensProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'darkTokensProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$darkTokensHash();

  @$internal
  @override
  $ProviderElement<ThemeTokens> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeTokens create(Ref ref) {
    return darkTokens(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeTokens value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeTokens>(value),
    );
  }
}

String _$darkTokensHash() => r'c4afded61621a53a05c58eb79ee699adf8b8ba2f';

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

String _$lightThemeDataHash() => r'de4413cd2b4f89642c8413bb4228e67d047351c9';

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

String _$darkThemeDataHash() => r'0683b9269fb76317db7c98e12045d9a0ca952b15';
