// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_bit_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The `visible_on` bit of this device, for what has no screen of its own to
/// measure: the calendar, the notifications and the widgets. The app sets it
/// at start; a phone until then.

@ProviderFor(DeviceBit)
final deviceBitProvider = DeviceBitProvider._();

/// The `visible_on` bit of this device, for what has no screen of its own to
/// measure: the calendar, the notifications and the widgets. The app sets it
/// at start; a phone until then.
final class DeviceBitProvider extends $NotifierProvider<DeviceBit, int> {
  /// The `visible_on` bit of this device, for what has no screen of its own to
  /// measure: the calendar, the notifications and the widgets. The app sets it
  /// at start; a phone until then.
  DeviceBitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceBitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceBitHash();

  @$internal
  @override
  DeviceBit create() => DeviceBit();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$deviceBitHash() => r'e0d5e7964565f56a3c81a4fa5100c5ad535e7d43';

/// The `visible_on` bit of this device, for what has no screen of its own to
/// measure: the calendar, the notifications and the widgets. The app sets it
/// at start; a phone until then.

abstract class _$DeviceBit extends $Notifier<int> {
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
