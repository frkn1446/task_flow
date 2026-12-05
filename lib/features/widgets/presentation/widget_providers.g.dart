// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'widget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The widgets are kept in step on Android only.

@ProviderFor(widgetSyncEnabled)
final widgetSyncEnabledProvider = WidgetSyncEnabledProvider._();

/// The widgets are kept in step on Android only.

final class WidgetSyncEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// The widgets are kept in step on Android only.
  WidgetSyncEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'widgetSyncEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$widgetSyncEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return widgetSyncEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$widgetSyncEnabledHash() => r'6afbf093b0cacaf725eb16997a8567d42086253d';

@ProviderFor(widgetPort)
final widgetPortProvider = WidgetPortProvider._();

final class WidgetPortProvider
    extends $FunctionalProvider<WidgetPort, WidgetPort, WidgetPort>
    with $Provider<WidgetPort> {
  WidgetPortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'widgetPortProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$widgetPortHash();

  @$internal
  @override
  $ProviderElement<WidgetPort> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WidgetPort create(Ref ref) {
    return widgetPort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WidgetPort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WidgetPort>(value),
    );
  }
}

String _$widgetPortHash() => r'dcfbfa8723e37897c688a9866752a89cc54d4d5f';

/// What the home screen widgets show now (ROADMAP 4.4.1–4.4.7).

@ProviderFor(widgetSnapshot)
final widgetSnapshotProvider = WidgetSnapshotProvider._();

/// What the home screen widgets show now (ROADMAP 4.4.1–4.4.7).

final class WidgetSnapshotProvider
    extends $FunctionalProvider<WidgetSnapshot, WidgetSnapshot, WidgetSnapshot>
    with $Provider<WidgetSnapshot> {
  /// What the home screen widgets show now (ROADMAP 4.4.1–4.4.7).
  WidgetSnapshotProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'widgetSnapshotProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$widgetSnapshotHash();

  @$internal
  @override
  $ProviderElement<WidgetSnapshot> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WidgetSnapshot create(Ref ref) {
    return widgetSnapshot(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WidgetSnapshot value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WidgetSnapshot>(value),
    );
  }
}

String _$widgetSnapshotHash() => r'25fe11f6ab3b90cb451a59173ce698ecd45745f5';
