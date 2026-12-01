// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'undo_snackbar.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Key of the root `ScaffoldMessenger`, shared by the app widget and the
/// undo service.

@ProviderFor(rootMessengerKey)
final rootMessengerKeyProvider = RootMessengerKeyProvider._();

/// Key of the root `ScaffoldMessenger`, shared by the app widget and the
/// undo service.

final class RootMessengerKeyProvider
    extends
        $FunctionalProvider<
          GlobalKey<ScaffoldMessengerState>,
          GlobalKey<ScaffoldMessengerState>,
          GlobalKey<ScaffoldMessengerState>
        >
    with $Provider<GlobalKey<ScaffoldMessengerState>> {
  /// Key of the root `ScaffoldMessenger`, shared by the app widget and the
  /// undo service.
  RootMessengerKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rootMessengerKeyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rootMessengerKeyHash();

  @$internal
  @override
  $ProviderElement<GlobalKey<ScaffoldMessengerState>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GlobalKey<ScaffoldMessengerState> create(Ref ref) {
    return rootMessengerKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GlobalKey<ScaffoldMessengerState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GlobalKey<ScaffoldMessengerState>>(
        value,
      ),
    );
  }
}

String _$rootMessengerKeyHash() => r'892c67b6c14abca734a4f19e243593e1832cd415';

/// Key of a widget below the theme and localizations (see
/// [UndoSnackbarService]).

@ProviderFor(rootContextKey)
final rootContextKeyProvider = RootContextKeyProvider._();

/// Key of a widget below the theme and localizations (see
/// [UndoSnackbarService]).

final class RootContextKeyProvider
    extends
        $FunctionalProvider<
          GlobalKey<State<StatefulWidget>>,
          GlobalKey<State<StatefulWidget>>,
          GlobalKey<State<StatefulWidget>>
        >
    with $Provider<GlobalKey<State<StatefulWidget>>> {
  /// Key of a widget below the theme and localizations (see
  /// [UndoSnackbarService]).
  RootContextKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rootContextKeyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rootContextKeyHash();

  @$internal
  @override
  $ProviderElement<GlobalKey<State<StatefulWidget>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GlobalKey<State<StatefulWidget>> create(Ref ref) {
    return rootContextKey(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GlobalKey<State<StatefulWidget>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GlobalKey<State<StatefulWidget>>>(
        value,
      ),
    );
  }
}

String _$rootContextKeyHash() => r'9fed50c7b02c91054ede370ffb8fe39913ef3ddc';

@ProviderFor(undoSnackbarService)
final undoSnackbarServiceProvider = UndoSnackbarServiceProvider._();

final class UndoSnackbarServiceProvider
    extends
        $FunctionalProvider<
          UndoSnackbarService,
          UndoSnackbarService,
          UndoSnackbarService
        >
    with $Provider<UndoSnackbarService> {
  UndoSnackbarServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'undoSnackbarServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$undoSnackbarServiceHash();

  @$internal
  @override
  $ProviderElement<UndoSnackbarService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UndoSnackbarService create(Ref ref) {
    return undoSnackbarService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UndoSnackbarService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UndoSnackbarService>(value),
    );
  }
}

String _$undoSnackbarServiceHash() =>
    r'57b771e91c55265a443f10378a25da0c1a256236';
