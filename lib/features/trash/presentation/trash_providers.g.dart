// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(trashRepository)
final trashRepositoryProvider = TrashRepositoryProvider._();

final class TrashRepositoryProvider
    extends
        $FunctionalProvider<TrashRepository, TrashRepository, TrashRepository>
    with $Provider<TrashRepository> {
  TrashRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trashRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trashRepositoryHash();

  @$internal
  @override
  $ProviderElement<TrashRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TrashRepository create(Ref ref) {
    return trashRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TrashRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TrashRepository>(value),
    );
  }
}

String _$trashRepositoryHash() => r'5e7e1c3c0563d1a9b61ad4fc45d996e8628d561c';

/// The trash as a live list.

@ProviderFor(trashEntries)
final trashEntriesProvider = TrashEntriesProvider._();

/// The trash as a live list.

final class TrashEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TrashEntry>>,
          List<TrashEntry>,
          Stream<List<TrashEntry>>
        >
    with $FutureModifier<List<TrashEntry>>, $StreamProvider<List<TrashEntry>> {
  /// The trash as a live list.
  TrashEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trashEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trashEntriesHash();

  @$internal
  @override
  $StreamProviderElement<List<TrashEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TrashEntry>> create(Ref ref) {
    return trashEntries(ref);
  }
}

String _$trashEntriesHash() => r'667bc48d060669a460d6663c8a12b097096a1e12';

/// Whether the app runs its housekeeping (trash cleanup) at start and on
/// resume. Tests leave it off and call the repository directly.

@ProviderFor(maintenanceEnabled)
final maintenanceEnabledProvider = MaintenanceEnabledProvider._();

/// Whether the app runs its housekeeping (trash cleanup) at start and on
/// resume. Tests leave it off and call the repository directly.

final class MaintenanceEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the app runs its housekeeping (trash cleanup) at start and on
  /// resume. Tests leave it off and call the repository directly.
  MaintenanceEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'maintenanceEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$maintenanceEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return maintenanceEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$maintenanceEnabledHash() =>
    r'54fce070a6875742e8804fe5cefc2b9dc2683a29';

/// Removes what outlived the retention period; logs what went.

@ProviderFor(trashCleanup)
final trashCleanupProvider = TrashCleanupProvider._();

/// Removes what outlived the retention period; logs what went.

final class TrashCleanupProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Removes what outlived the retention period; logs what went.
  TrashCleanupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trashCleanupProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trashCleanupHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return trashCleanup(ref);
  }
}

String _$trashCleanupHash() => r'6dcfd16c91ac21a76568b19af8e64e6043ef0f90';
