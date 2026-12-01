// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The open database. `main` (and every test) must override it, so there is
/// never an accidental second connection.

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// The open database. `main` (and every test) must override it, so there is
/// never an accidental second connection.

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// The open database. `main` (and every test) must override it, so there is
  /// never an accidental second connection.
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'7b884142d58689710a9f19182b927e669587e97d';

/// Per-device view state (folded projects and the like).

@ProviderFor(uiStateStore)
final uiStateStoreProvider = UiStateStoreProvider._();

/// Per-device view state (folded projects and the like).

final class UiStateStoreProvider
    extends $FunctionalProvider<UiStateStore, UiStateStore, UiStateStore>
    with $Provider<UiStateStore> {
  /// Per-device view state (folded projects and the like).
  UiStateStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'uiStateStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$uiStateStoreHash();

  @$internal
  @override
  $ProviderElement<UiStateStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UiStateStore create(Ref ref) {
    return uiStateStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UiStateStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UiStateStore>(value),
    );
  }
}

String _$uiStateStoreHash() => r'3d9d4af74608de6feee1c64b4a54c52e8ba7a8bf';

/// Whether the project [projectId] is folded on this device (DECISIONS D7).

@ProviderFor(projectCollapsed)
final projectCollapsedProvider = ProjectCollapsedFamily._();

/// Whether the project [projectId] is folded on this device (DECISIONS D7).

final class ProjectCollapsedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Whether the project [projectId] is folded on this device (DECISIONS D7).
  ProjectCollapsedProvider._({
    required ProjectCollapsedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectCollapsedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectCollapsedHash();

  @override
  String toString() {
    return r'projectCollapsedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    final argument = this.argument as String;
    return projectCollapsed(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectCollapsedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectCollapsedHash() => r'5c0a3533916f0e68e49da05fdadb98d748894686';

/// Whether the project [projectId] is folded on this device (DECISIONS D7).

final class ProjectCollapsedFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, String> {
  ProjectCollapsedFamily._()
    : super(
        retry: null,
        name: r'projectCollapsedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the project [projectId] is folded on this device (DECISIONS D7).

  ProjectCollapsedProvider call(String projectId) =>
      ProjectCollapsedProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectCollapsedProvider';
}
