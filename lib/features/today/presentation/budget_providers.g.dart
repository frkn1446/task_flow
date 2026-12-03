// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The budget of today for a device class.

@ProviderFor(dayBudget)
final dayBudgetProvider = DayBudgetFamily._();

/// The budget of today for a device class.

final class DayBudgetProvider
    extends $FunctionalProvider<DayBudget, DayBudget, DayBudget>
    with $Provider<DayBudget> {
  /// The budget of today for a device class.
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

String _$dayBudgetHash() => r'05710e6948e627d366b11a2573dcc072b4ce173e';

/// The budget of today for a device class.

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

  /// The budget of today for a device class.

  DayBudgetProvider call(int deviceBit) =>
      DayBudgetProvider._(argument: deviceBit, from: this);

  @override
  String toString() => r'dayBudgetProvider';
}
