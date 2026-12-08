// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_sync_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notification layer: the Android code on Android, nothing elsewhere.
/// Tests override it with a fake.

@ProviderFor(planNotificationPort)
final planNotificationPortProvider = PlanNotificationPortProvider._();

/// The notification layer: the Android code on Android, nothing elsewhere.
/// Tests override it with a fake.

final class PlanNotificationPortProvider
    extends
        $FunctionalProvider<
          PlanNotificationPort,
          PlanNotificationPort,
          PlanNotificationPort
        >
    with $Provider<PlanNotificationPort> {
  /// The notification layer: the Android code on Android, nothing elsewhere.
  /// Tests override it with a fake.
  PlanNotificationPortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planNotificationPortProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planNotificationPortHash();

  @$internal
  @override
  $ProviderElement<PlanNotificationPort> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PlanNotificationPort create(Ref ref) {
    return planNotificationPort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlanNotificationPort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlanNotificationPort>(value),
    );
  }
}

String _$planNotificationPortHash() =>
    r'942da6c3a0b57bcdfce75b4714617c1c793a4714';

/// Whether the plan is kept in sync with the system (Android only).

@ProviderFor(planSyncEnabled)
final planSyncEnabledProvider = PlanSyncEnabledProvider._();

/// Whether the plan is kept in sync with the system (Android only).

final class PlanSyncEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the plan is kept in sync with the system (Android only).
  PlanSyncEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planSyncEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planSyncEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return planSyncEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$planSyncEnabledHash() => r'20e759ea35459b3ebd81c49e01b3402d0409bcf9';

/// The notification settings as the engine takes them.

@ProviderFor(notificationSettings)
final notificationSettingsProvider = NotificationSettingsProvider._();

/// The notification settings as the engine takes them.

final class NotificationSettingsProvider
    extends
        $FunctionalProvider<
          NotificationSettings,
          NotificationSettings,
          NotificationSettings
        >
    with $Provider<NotificationSettings> {
  /// The notification settings as the engine takes them.
  NotificationSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationSettingsHash();

  @$internal
  @override
  $ProviderElement<NotificationSettings> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NotificationSettings create(Ref ref) {
    return notificationSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationSettings>(value),
    );
  }
}

String _$notificationSettingsHash() =>
    r'0cb4cf63d2acd80bdb4e8c1139a15fd9a1a36457';

/// What should be armed now: the engine over the live data.

@ProviderFor(plannedNotifications)
final plannedNotificationsProvider = PlannedNotificationsProvider._();

/// What should be armed now: the engine over the live data.

final class PlannedNotificationsProvider
    extends
        $FunctionalProvider<
          List<PlannedNotification>,
          List<PlannedNotification>,
          List<PlannedNotification>
        >
    with $Provider<List<PlannedNotification>> {
  /// What should be armed now: the engine over the live data.
  PlannedNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'plannedNotificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$plannedNotificationsHash();

  @$internal
  @override
  $ProviderElement<List<PlannedNotification>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<PlannedNotification> create(Ref ref) {
    return plannedNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PlannedNotification> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PlannedNotification>>(value),
    );
  }
}

String _$plannedNotificationsHash() =>
    r'3d3d0ac7818c4ce25f8cca7e0b9bad198123abc2';

/// The sync that applies [plannedNotificationsProvider] to the system.

@ProviderFor(planSync)
final planSyncProvider = PlanSyncProvider._();

/// The sync that applies [plannedNotificationsProvider] to the system.

final class PlanSyncProvider
    extends $FunctionalProvider<PlanSync, PlanSync, PlanSync>
    with $Provider<PlanSync> {
  /// The sync that applies [plannedNotificationsProvider] to the system.
  PlanSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planSyncHash();

  @$internal
  @override
  $ProviderElement<PlanSync> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlanSync create(Ref ref) {
    return planSync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlanSync value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlanSync>(value),
    );
  }
}

String _$planSyncHash() => r'51ba3e50b802589a751b5a2edfe86566f89e2972';
