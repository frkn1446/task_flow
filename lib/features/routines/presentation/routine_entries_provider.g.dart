// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_entries_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every live routine result of the last [routineLogWindowDays] days.

@ProviderFor(routineLogs)
final routineLogsProvider = RoutineLogsProvider._();

/// Every live routine result of the last [routineLogWindowDays] days.

final class RoutineLogsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RoutineLog>>,
          List<RoutineLog>,
          Stream<List<RoutineLog>>
        >
    with $FutureModifier<List<RoutineLog>>, $StreamProvider<List<RoutineLog>> {
  /// Every live routine result of the last [routineLogWindowDays] days.
  RoutineLogsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routineLogsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routineLogsHash();

  @$internal
  @override
  $StreamProviderElement<List<RoutineLog>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RoutineLog>> create(Ref ref) {
    return routineLogs(ref);
  }
}

String _$routineLogsHash() => r'ca87caf0eef3cf90ba3b6bd2245c3d01eaf07f60';

/// The results grouped by routine, then by day.

@ProviderFor(routineOutcomes)
final routineOutcomesProvider = RoutineOutcomesProvider._();

/// The results grouped by routine, then by day.

final class RoutineOutcomesProvider
    extends
        $FunctionalProvider<
          Map<String, Map<LogicalDate, RoutineOutcome>>,
          Map<String, Map<LogicalDate, RoutineOutcome>>,
          Map<String, Map<LogicalDate, RoutineOutcome>>
        >
    with $Provider<Map<String, Map<LogicalDate, RoutineOutcome>>> {
  /// The results grouped by routine, then by day.
  RoutineOutcomesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routineOutcomesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routineOutcomesHash();

  @$internal
  @override
  $ProviderElement<Map<String, Map<LogicalDate, RoutineOutcome>>>
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Map<String, Map<LogicalDate, RoutineOutcome>> create(Ref ref) {
    return routineOutcomes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Map<String, Map<LogicalDate, RoutineOutcome>> value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Map<String, Map<LogicalDate, RoutineOutcome>>>(
            value,
          ),
    );
  }
}

String _$routineOutcomesHash() => r'54a9fcadd7d72234bc9b13149d263893456cd34a';

/// Every routine as the list shows it today, sorted (ROADMAP 1.5.4).

@ProviderFor(routineEntries)
final routineEntriesProvider = RoutineEntriesProvider._();

/// Every routine as the list shows it today, sorted (ROADMAP 1.5.4).

final class RoutineEntriesProvider
    extends
        $FunctionalProvider<
          List<RoutineEntry>,
          List<RoutineEntry>,
          List<RoutineEntry>
        >
    with $Provider<List<RoutineEntry>> {
  /// Every routine as the list shows it today, sorted (ROADMAP 1.5.4).
  RoutineEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routineEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routineEntriesHash();

  @$internal
  @override
  $ProviderElement<List<RoutineEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<RoutineEntry> create(Ref ref) {
    return routineEntries(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<RoutineEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<RoutineEntry>>(value),
    );
  }
}

String _$routineEntriesHash() => r'19cac0b5ce7986c3ce97cee5bc29ec6b341e3623';

/// Today's open routines that count as "done" in progress (used by the
/// header of the list).

@ProviderFor(routineProgress)
final routineProgressProvider = RoutineProgressProvider._();

/// Today's open routines that count as "done" in progress (used by the
/// header of the list).

final class RoutineProgressProvider
    extends
        $FunctionalProvider<
          ({int done, int total}),
          ({int done, int total}),
          ({int done, int total})
        >
    with $Provider<({int done, int total})> {
  /// Today's open routines that count as "done" in progress (used by the
  /// header of the list).
  RoutineProgressProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routineProgressProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routineProgressHash();

  @$internal
  @override
  $ProviderElement<({int done, int total})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({int done, int total}) create(Ref ref) {
    return routineProgress(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({int done, int total}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({int done, int total})>(value),
    );
  }
}

String _$routineProgressHash() => r'cb205f355b3b6d5b183a30ae5d537e9f565b86fb';

/// The streak of one routine today (ROADMAP 1.5.8); `null` for an unknown
/// routine.

@ProviderFor(routineStreak)
final routineStreakProvider = RoutineStreakFamily._();

/// The streak of one routine today (ROADMAP 1.5.8); `null` for an unknown
/// routine.

final class RoutineStreakProvider
    extends $FunctionalProvider<StreakResult?, StreakResult?, StreakResult?>
    with $Provider<StreakResult?> {
  /// The streak of one routine today (ROADMAP 1.5.8); `null` for an unknown
  /// routine.
  RoutineStreakProvider._({
    required RoutineStreakFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'routineStreakProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routineStreakHash();

  @override
  String toString() {
    return r'routineStreakProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<StreakResult?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StreakResult? create(Ref ref) {
    final argument = this.argument as String;
    return routineStreak(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StreakResult? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StreakResult?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RoutineStreakProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routineStreakHash() => r'9c6a1971d0d605bd452970d2df79f8912420685d';

/// The streak of one routine today (ROADMAP 1.5.8); `null` for an unknown
/// routine.

final class RoutineStreakFamily extends $Family
    with $FunctionalFamilyOverride<StreakResult?, String> {
  RoutineStreakFamily._()
    : super(
        retry: null,
        name: r'routineStreakProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The streak of one routine today (ROADMAP 1.5.8); `null` for an unknown
  /// routine.

  RoutineStreakProvider call(String routineId) =>
      RoutineStreakProvider._(argument: routineId, from: this);

  @override
  String toString() => r'routineStreakProvider';
}
