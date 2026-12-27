// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The chosen period (default: the last 7 days).

@ProviderFor(StatsPeriodChoice)
final statsPeriodChoiceProvider = StatsPeriodChoiceProvider._();

/// The chosen period (default: the last 7 days).
final class StatsPeriodChoiceProvider
    extends $NotifierProvider<StatsPeriodChoice, StatsPeriod> {
  /// The chosen period (default: the last 7 days).
  StatsPeriodChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsPeriodChoiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsPeriodChoiceHash();

  @$internal
  @override
  StatsPeriodChoice create() => StatsPeriodChoice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StatsPeriod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StatsPeriod>(value),
    );
  }
}

String _$statsPeriodChoiceHash() => r'128c32605d0b84be545bfb1ae1069b1087ef024b';

/// The chosen period (default: the last 7 days).

abstract class _$StatsPeriodChoice extends $Notifier<StatsPeriod> {
  StatsPeriod build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<StatsPeriod, StatsPeriod>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StatsPeriod, StatsPeriod>,
              StatsPeriod,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The chosen project filter (`null` = all projects).

@ProviderFor(StatsProjectChoice)
final statsProjectChoiceProvider = StatsProjectChoiceProvider._();

/// The chosen project filter (`null` = all projects).
final class StatsProjectChoiceProvider
    extends $NotifierProvider<StatsProjectChoice, String?> {
  /// The chosen project filter (`null` = all projects).
  StatsProjectChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsProjectChoiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsProjectChoiceHash();

  @$internal
  @override
  StatsProjectChoice create() => StatsProjectChoice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$statsProjectChoiceHash() =>
    r'97b9835e70d5ee100c8a6177c783739e469ed73b';

/// The chosen project filter (`null` = all projects).

abstract class _$StatsProjectChoice extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(statsRangeNow)
final statsRangeNowProvider = StatsRangeNowProvider._();

final class StatsRangeNowProvider
    extends $FunctionalProvider<StatsRange, StatsRange, StatsRange>
    with $Provider<StatsRange> {
  StatsRangeNowProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsRangeNowProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsRangeNowHash();

  @$internal
  @override
  $ProviderElement<StatsRange> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StatsRange create(Ref ref) {
    return statsRangeNow(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StatsRange value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StatsRange>(value),
    );
  }
}

String _$statsRangeNowHash() => r'3472e25b0bc8859d7783a196b3455cdbee4cfc87';

/// Every finished session as the statistics see it (project resolved from
/// the task, routine or project it ran on).

@ProviderFor(statSessions)
final statSessionsProvider = StatSessionsProvider._();

/// Every finished session as the statistics see it (project resolved from
/// the task, routine or project it ran on).

final class StatSessionsProvider
    extends
        $FunctionalProvider<
          List<StatSession>,
          List<StatSession>,
          List<StatSession>
        >
    with $Provider<List<StatSession>> {
  /// Every finished session as the statistics see it (project resolved from
  /// the task, routine or project it ran on).
  StatSessionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statSessionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statSessionsHash();

  @$internal
  @override
  $ProviderElement<List<StatSession>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<StatSession> create(Ref ref) {
    return statSessions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<StatSession> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<StatSession>>(value),
    );
  }
}

String _$statSessionsHash() => r'01af235699980ad6e578124b480c8160a787eb6a';

/// The tasks done, with the time tracked on each.

@ProviderFor(statTasks)
final statTasksProvider = StatTasksProvider._();

/// The tasks done, with the time tracked on each.

final class StatTasksProvider
    extends $FunctionalProvider<List<StatTask>, List<StatTask>, List<StatTask>>
    with $Provider<List<StatTask>> {
  /// The tasks done, with the time tracked on each.
  StatTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statTasksHash();

  @$internal
  @override
  $ProviderElement<List<StatTask>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<StatTask> create(Ref ref) {
    return statTasks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<StatTask> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<StatTask>>(value),
    );
  }
}

String _$statTasksHash() => r'8f54809c31bcdc75978536613ac23bd51a3da80b';

@ProviderFor(statsOverview)
final statsOverviewProvider = StatsOverviewProvider._();

final class StatsOverviewProvider
    extends $FunctionalProvider<Overview, Overview, Overview>
    with $Provider<Overview> {
  StatsOverviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsOverviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsOverviewHash();

  @$internal
  @override
  $ProviderElement<Overview> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Overview create(Ref ref) {
    return statsOverview(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Overview value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Overview>(value),
    );
  }
}

String _$statsOverviewHash() => r'4d9bed63ef0f4f14628e508e45df92e372d2c3c2';

@ProviderFor(statsAccuracy)
final statsAccuracyProvider = StatsAccuracyProvider._();

final class StatsAccuracyProvider
    extends $FunctionalProvider<Accuracy, Accuracy, Accuracy>
    with $Provider<Accuracy> {
  StatsAccuracyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsAccuracyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsAccuracyHash();

  @$internal
  @override
  $ProviderElement<Accuracy> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Accuracy create(Ref ref) {
    return statsAccuracy(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Accuracy value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Accuracy>(value),
    );
  }
}

String _$statsAccuracyHash() => r'b7a9e48a5523cc40c0f6a42e7aac024864b0d7cc';

@ProviderFor(statsProjectTimes)
final statsProjectTimesProvider = StatsProjectTimesProvider._();

final class StatsProjectTimesProvider
    extends
        $FunctionalProvider<
          List<({int minutes, String? projectId})>,
          List<({int minutes, String? projectId})>,
          List<({int minutes, String? projectId})>
        >
    with $Provider<List<({int minutes, String? projectId})>> {
  StatsProjectTimesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsProjectTimesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsProjectTimesHash();

  @$internal
  @override
  $ProviderElement<List<({int minutes, String? projectId})>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<({int minutes, String? projectId})> create(Ref ref) {
    return statsProjectTimes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<({int minutes, String? projectId})> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<List<({int minutes, String? projectId})>>(value),
    );
  }
}

String _$statsProjectTimesHash() => r'ebf6510ad3f74866dba84dcebe688297e9e55ede';

@ProviderFor(statsRoutineRates)
final statsRoutineRatesProvider = StatsRoutineRatesProvider._();

final class StatsRoutineRatesProvider
    extends
        $FunctionalProvider<
          List<RoutineRate>,
          List<RoutineRate>,
          List<RoutineRate>
        >
    with $Provider<List<RoutineRate>> {
  StatsRoutineRatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsRoutineRatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsRoutineRatesHash();

  @$internal
  @override
  $ProviderElement<List<RoutineRate>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<RoutineRate> create(Ref ref) {
    return statsRoutineRates(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<RoutineRate> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<RoutineRate>>(value),
    );
  }
}

String _$statsRoutineRatesHash() => r'd59d7b72a84a2d3ab53518b222393b36253311c3';

/// Active projects that have a pace target, for the pace charts.

@ProviderFor(statsPaceProjects)
final statsPaceProjectsProvider = StatsPaceProjectsProvider._();

/// Active projects that have a pace target, for the pace charts.

final class StatsPaceProjectsProvider
    extends $FunctionalProvider<List<String>, List<String>, List<String>>
    with $Provider<List<String>> {
  /// Active projects that have a pace target, for the pace charts.
  StatsPaceProjectsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsPaceProjectsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsPaceProjectsHash();

  @$internal
  @override
  $ProviderElement<List<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<String> create(Ref ref) {
    return statsPaceProjects(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$statsPaceProjectsHash() => r'92780f072e1932ee3fa8c2243941a59f3c159dd7';

@ProviderFor(statsHeat)
final statsHeatProvider = StatsHeatProvider._();

final class StatsHeatProvider
    extends
        $FunctionalProvider<List<List<int>>, List<List<int>>, List<List<int>>>
    with $Provider<List<List<int>>> {
  StatsHeatProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsHeatProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsHeatHash();

  @$internal
  @override
  $ProviderElement<List<List<int>>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<List<int>> create(Ref ref) {
    return statsHeat(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<List<int>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<List<int>>>(value),
    );
  }
}

String _$statsHeatHash() => r'a71b15964f029ddd06fa5c5d5bf4ba6014a1cbc3';

@ProviderFor(statsWeekCompare)
final statsWeekCompareProvider = StatsWeekCompareProvider._();

final class StatsWeekCompareProvider
    extends
        $FunctionalProvider<
          ({Overview current, Overview previous}),
          ({Overview current, Overview previous}),
          ({Overview current, Overview previous})
        >
    with $Provider<({Overview current, Overview previous})> {
  StatsWeekCompareProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsWeekCompareProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsWeekCompareHash();

  @$internal
  @override
  $ProviderElement<({Overview current, Overview previous})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({Overview current, Overview previous}) create(Ref ref) {
    return statsWeekCompare(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({Overview current, Overview previous}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<({Overview current, Overview previous})>(value),
    );
  }
}

String _$statsWeekCompareHash() => r'3f55187f04c6aae83f09a1866c04ecee27dd950d';

@ProviderFor(statsPostponed)
final statsPostponedProvider = StatsPostponedProvider._();

final class StatsPostponedProvider
    extends
        $FunctionalProvider<List<Postponed>, List<Postponed>, List<Postponed>>
    with $Provider<List<Postponed>> {
  StatsPostponedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsPostponedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsPostponedHash();

  @$internal
  @override
  $ProviderElement<List<Postponed>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Postponed> create(Ref ref) {
    return statsPostponed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Postponed> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Postponed>>(value),
    );
  }
}

String _$statsPostponedHash() => r'de4f210f64f315b17dc6938dc0fd0316114bbe0f';

/// "About every N days" of each check item, by routine id (ROADMAP 3.4.4).

@ProviderFor(statsCheckIntervals)
final statsCheckIntervalsProvider = StatsCheckIntervalsProvider._();

/// "About every N days" of each check item, by routine id (ROADMAP 3.4.4).

final class StatsCheckIntervalsProvider
    extends
        $FunctionalProvider<
          Map<String, double>,
          Map<String, double>,
          Map<String, double>
        >
    with $Provider<Map<String, double>> {
  /// "About every N days" of each check item, by routine id (ROADMAP 3.4.4).
  StatsCheckIntervalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsCheckIntervalsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsCheckIntervalsHash();

  @$internal
  @override
  $ProviderElement<Map<String, double>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, double> create(Ref ref) {
    return statsCheckIntervals(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, double> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, double>>(value),
    );
  }
}

String _$statsCheckIntervalsHash() =>
    r'c58bbe2ef622f046b166088b7074ed70b5d72053';

/// The statistics as CSV text (ROADMAP 3.4.5).

@ProviderFor(statsCsv)
final statsCsvProvider = StatsCsvProvider._();

/// The statistics as CSV text (ROADMAP 3.4.5).

final class StatsCsvProvider extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The statistics as CSV text (ROADMAP 3.4.5).
  StatsCsvProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsCsvProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsCsvHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return statsCsv(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$statsCsvHash() => r'c043058388fb39f74013e888fc0b9f3de27df5c2';
