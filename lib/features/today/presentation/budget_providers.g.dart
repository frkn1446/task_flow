// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The time already worked, by task over all days and by routine today; the
/// running timer counts up to now.

@ProviderFor(workedTime)
final workedTimeProvider = WorkedTimeProvider._();

/// The time already worked, by task over all days and by routine today; the
/// running timer counts up to now.

final class WorkedTimeProvider
    extends
        $FunctionalProvider<
          ({
            int atMs,
            Map<String, int> routines,
            Map<String, int> tasks,
            int todayMs,
          }),
          ({
            int atMs,
            Map<String, int> routines,
            Map<String, int> tasks,
            int todayMs,
          }),
          ({
            int atMs,
            Map<String, int> routines,
            Map<String, int> tasks,
            int todayMs,
          })
        >
    with
        $Provider<
          ({
            int atMs,
            Map<String, int> routines,
            Map<String, int> tasks,
            int todayMs,
          })
        > {
  /// The time already worked, by task over all days and by routine today; the
  /// running timer counts up to now.
  WorkedTimeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workedTimeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workedTimeHash();

  @$internal
  @override
  $ProviderElement<
    ({int atMs, Map<String, int> routines, Map<String, int> tasks, int todayMs})
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ({int atMs, Map<String, int> routines, Map<String, int> tasks, int todayMs})
  create(Ref ref) {
    return workedTime(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    ({int atMs, Map<String, int> routines, Map<String, int> tasks, int todayMs})
    value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<
            ({
              int atMs,
              Map<String, int> routines,
              Map<String, int> tasks,
              int todayMs,
            })
          >(value),
    );
  }
}

String _$workedTimeHash() => r'a6518e9713eb95fa02336475bfb20b4c1fbd28da';

/// The time of today for a device class. Bugün, the plan, the notifications
/// and the widgets all take their numbers from here (DNT-34 C6).

@ProviderFor(dayBudget)
final dayBudgetProvider = DayBudgetFamily._();

/// The time of today for a device class. Bugün, the plan, the notifications
/// and the widgets all take their numbers from here (DNT-34 C6).

final class DayBudgetProvider
    extends $FunctionalProvider<DayBudget, DayBudget, DayBudget>
    with $Provider<DayBudget> {
  /// The time of today for a device class. Bugün, the plan, the notifications
  /// and the widgets all take their numbers from here (DNT-34 C6).
  DayBudgetProvider._({
    required DayBudgetFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'dayBudgetProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$dayBudgetHash();

  @override
  String toString() {
    return r'dayBudgetProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DayBudget> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DayBudget create(Ref ref) {
    final argument = this.argument as int;
    return dayBudget(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DayBudget value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DayBudget>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DayBudgetProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dayBudgetHash() => r'8e16c4e2d2f647ba9a302b4d64c580478bff7b36';

/// The time of today for a device class. Bugün, the plan, the notifications
/// and the widgets all take their numbers from here (DNT-34 C6).

final class DayBudgetFamily extends $Family
    with $FunctionalFamilyOverride<DayBudget, int> {
  DayBudgetFamily._()
    : super(
        retry: null,
        name: r'dayBudgetProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The time of today for a device class. Bugün, the plan, the notifications
  /// and the widgets all take their numbers from here (DNT-34 C6).

  DayBudgetProvider call(int deviceBit) =>
      DayBudgetProvider._(argument: deviceBit, from: this);

  @override
  String toString() => r'dayBudgetProvider';
}
