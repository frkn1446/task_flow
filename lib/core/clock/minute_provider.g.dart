// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'minute_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Moves on once a minute while the app is open, and when it comes back to
/// the front (the app root drives it). What depends on the time of day
/// watches this and then asks the clock, so nothing stays at the time it was
/// first worked out (DNT-34 C6).

@ProviderFor(MinuteTick)
final minuteTickProvider = MinuteTickProvider._();

/// Moves on once a minute while the app is open, and when it comes back to
/// the front (the app root drives it). What depends on the time of day
/// watches this and then asks the clock, so nothing stays at the time it was
/// first worked out (DNT-34 C6).
final class MinuteTickProvider extends $NotifierProvider<MinuteTick, int> {
  /// Moves on once a minute while the app is open, and when it comes back to
  /// the front (the app root drives it). What depends on the time of day
  /// watches this and then asks the clock, so nothing stays at the time it was
  /// first worked out (DNT-34 C6).
  MinuteTickProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'minuteTickProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$minuteTickHash();

  @$internal
  @override
  MinuteTick create() => MinuteTick();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$minuteTickHash() => r'ab3324ac731ee4ee315aa85a27ba2c7126922432';

/// Moves on once a minute while the app is open, and when it comes back to
/// the front (the app root drives it). What depends on the time of day
/// watches this and then asks the clock, so nothing stays at the time it was
/// first worked out (DNT-34 C6).

abstract class _$MinuteTick extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
