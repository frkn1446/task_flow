// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appMetaStore)
final appMetaStoreProvider = AppMetaStoreProvider._();

final class AppMetaStoreProvider
    extends $FunctionalProvider<AppMetaStore, AppMetaStore, AppMetaStore>
    with $Provider<AppMetaStore> {
  AppMetaStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appMetaStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appMetaStoreHash();

  @$internal
  @override
  $ProviderElement<AppMetaStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppMetaStore create(Ref ref) {
    return appMetaStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppMetaStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppMetaStore>(value),
    );
  }
}

String _$appMetaStoreHash() => r'8ca5a5c85f749b82b31b64d84eb4518fc6549ef1';

@ProviderFor(sampleDataService)
final sampleDataServiceProvider = SampleDataServiceProvider._();

final class SampleDataServiceProvider
    extends
        $FunctionalProvider<
          SampleDataService,
          SampleDataService,
          SampleDataService
        >
    with $Provider<SampleDataService> {
  SampleDataServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sampleDataServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sampleDataServiceHash();

  @$internal
  @override
  $ProviderElement<SampleDataService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SampleDataService create(Ref ref) {
    return sampleDataService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SampleDataService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SampleDataService>(value),
    );
  }
}

String _$sampleDataServiceHash() => r'acd08d05a5f51ed1532204cae7cc88f7da595fe4';

/// Whether the first start shows the introduction. `main` turns it on; tests
/// and the Patrol runs (which start on clean data) leave it off.

@ProviderFor(onboardingEnabled)
final onboardingEnabledProvider = OnboardingEnabledProvider._();

/// Whether the first start shows the introduction. `main` turns it on; tests
/// and the Patrol runs (which start on clean data) leave it off.

final class OnboardingEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the first start shows the introduction. `main` turns it on; tests
  /// and the Patrol runs (which start on clean data) leave it off.
  OnboardingEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return onboardingEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$onboardingEnabledHash() => r'11bbaa97bd7d5208b794e1e1e6c1c116e7d4bd17';

/// Whether sample data is present (the "Örnek verileri sil" row shows).

@ProviderFor(sampleDataExists)
final sampleDataExistsProvider = SampleDataExistsProvider._();

/// Whether sample data is present (the "Örnek verileri sil" row shows).

final class SampleDataExistsProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether sample data is present (the "Örnek verileri sil" row shows).
  SampleDataExistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sampleDataExistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sampleDataExistsHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return sampleDataExists(ref);
  }
}

String _$sampleDataExistsHash() => r'0e0cb37da096cd016e80513a9b6a5ca5a0fc12be';
