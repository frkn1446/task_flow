// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(timerActions)
final timerActionsProvider = TimerActionsProvider._();

final class TimerActionsProvider
    extends $FunctionalProvider<TimerActions, TimerActions, TimerActions>
    with $Provider<TimerActions> {
  TimerActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timerActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timerActionsHash();

  @$internal
  @override
  $ProviderElement<TimerActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TimerActions create(Ref ref) {
    return timerActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimerActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimerActions>(value),
    );
  }
}

String _$timerActionsHash() => r'c3498fca6d2da70d35453123d91c77502e06a9bd';
