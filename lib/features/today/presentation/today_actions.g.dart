// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(todayActions)
final todayActionsProvider = TodayActionsProvider._();

final class TodayActionsProvider
    extends $FunctionalProvider<TodayActions, TodayActions, TodayActions>
    with $Provider<TodayActions> {
  TodayActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayActionsHash();

  @$internal
  @override
  $ProviderElement<TodayActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TodayActions create(Ref ref) {
    return todayActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TodayActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TodayActions>(value),
    );
  }
}

String _$todayActionsHash() => r'd01a910c96576b1a4ae43ab78379c04b51b02a3d';
