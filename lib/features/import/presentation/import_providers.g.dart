// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves a parsed plan.

@ProviderFor(planImporter)
final planImporterProvider = PlanImporterProvider._();

/// Saves a parsed plan.

final class PlanImporterProvider
    extends $FunctionalProvider<PlanImporter, PlanImporter, PlanImporter>
    with $Provider<PlanImporter> {
  /// Saves a parsed plan.
  PlanImporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planImporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planImporterHash();

  @$internal
  @override
  $ProviderElement<PlanImporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlanImporter create(Ref ref) {
    return planImporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlanImporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlanImporter>(value),
    );
  }
}

String _$planImporterHash() => r'5fa0cebb92f58663d410ad5f789cdd3100686308';
