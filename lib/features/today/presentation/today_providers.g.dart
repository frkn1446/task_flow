// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The per-day state repository (`day_plans`).

@ProviderFor(dayPlanRepository)
final dayPlanRepositoryProvider = DayPlanRepositoryProvider._();

/// The per-day state repository (`day_plans`).

final class DayPlanRepositoryProvider
    extends
        $FunctionalProvider<
          DayPlanRepository,
          DayPlanRepository,
          DayPlanRepository
        >
    with $Provider<DayPlanRepository> {
  /// The per-day state repository (`day_plans`).
  DayPlanRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dayPlanRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dayPlanRepositoryHash();

  @$internal
  @override
  $ProviderElement<DayPlanRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DayPlanRepository create(Ref ref) {
    return dayPlanRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DayPlanRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DayPlanRepository>(value),
    );
  }
}

String _$dayPlanRepositoryHash() => r'81d51862bf9dbbed6b656ceeb5bb3cd2b07ca934';

/// The state of one day (closing run, carry-over screen).

@ProviderFor(dayPlan)
final dayPlanProvider = DayPlanFamily._();

/// The state of one day (closing run, carry-over screen).

final class DayPlanProvider
    extends
        $FunctionalProvider<AsyncValue<DayPlan?>, DayPlan?, Stream<DayPlan?>>
    with $FutureModifier<DayPlan?>, $StreamProvider<DayPlan?> {
  /// The state of one day (closing run, carry-over screen).
  DayPlanProvider._({
    required DayPlanFamily super.from,
    required LogicalDate super.argument,
  }) : super(
         retry: null,
         name: r'dayPlanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$dayPlanHash();

  @override
  String toString() {
    return r'dayPlanProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<DayPlan?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DayPlan?> create(Ref ref) {
    final argument = this.argument as LogicalDate;
    return dayPlan(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DayPlanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dayPlanHash() => r'69d24d92f78f0bed6125e21b6c75a1935d728c25';

/// The state of one day (closing run, carry-over screen).

final class DayPlanFamily extends $Family
    with $FunctionalFamilyOverride<Stream<DayPlan?>, LogicalDate> {
  DayPlanFamily._()
    : super(
        retry: null,
        name: r'dayPlanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The state of one day (closing run, carry-over screen).

  DayPlanProvider call(LogicalDate date) =>
      DayPlanProvider._(argument: date, from: this);

  @override
  String toString() => r'dayPlanProvider';
}

/// The closing run of past days.

@ProviderFor(dayCloseService)
final dayCloseServiceProvider = DayCloseServiceProvider._();

/// The closing run of past days.

final class DayCloseServiceProvider
    extends
        $FunctionalProvider<DayCloseService, DayCloseService, DayCloseService>
    with $Provider<DayCloseService> {
  /// The closing run of past days.
  DayCloseServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dayCloseServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dayCloseServiceHash();

  @$internal
  @override
  $ProviderElement<DayCloseService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DayCloseService create(Ref ref) {
    return dayCloseService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DayCloseService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DayCloseService>(value),
    );
  }
}

String _$dayCloseServiceHash() => r'7b82282c692537ef24a3919e377c45d3fa9756cd';

/// Runs the closing run for the current day (ENGINES §11): once when the
/// app opens and again whenever the logical day changes. Failures are
/// logged; the Today screen works without it.

@ProviderFor(dayClose)
final dayCloseProvider = DayCloseProvider._();

/// Runs the closing run for the current day (ENGINES §11): once when the
/// app opens and again whenever the logical day changes. Failures are
/// logged; the Today screen works without it.

final class DayCloseProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LogicalDate>>,
          List<LogicalDate>,
          FutureOr<List<LogicalDate>>
        >
    with
        $FutureModifier<List<LogicalDate>>,
        $FutureProvider<List<LogicalDate>> {
  /// Runs the closing run for the current day (ENGINES §11): once when the
  /// app opens and again whenever the logical day changes. Failures are
  /// logged; the Today screen works without it.
  DayCloseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dayCloseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dayCloseHash();

  @$internal
  @override
  $FutureProviderElement<List<LogicalDate>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LogicalDate>> create(Ref ref) {
    return dayClose(ref);
  }
}

String _$dayCloseHash() => r'3d35346ff895465a3ded826ab891b806d7bd86f9';

/// How far "Başka göster" has moved the pool choice of the current day.

@ProviderFor(PoolOffset)
final poolOffsetProvider = PoolOffsetProvider._();

/// How far "Başka göster" has moved the pool choice of the current day.
final class PoolOffsetProvider extends $NotifierProvider<PoolOffset, int> {
  /// How far "Başka göster" has moved the pool choice of the current day.
  PoolOffsetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'poolOffsetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$poolOffsetHash();

  @$internal
  @override
  PoolOffset create() => PoolOffset();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$poolOffsetHash() => r'7725f50ecfc35b4afea31d8fc82413d3057db082';

/// How far "Başka göster" has moved the pool choice of the current day.

abstract class _$PoolOffset extends $Notifier<int> {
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

/// The days the carry-over screen has already opened by itself on, so it
/// opens once per day and not on every visit of Bugün.

@ProviderFor(CarryoverShown)
final carryoverShownProvider = CarryoverShownProvider._();

/// The days the carry-over screen has already opened by itself on, so it
/// opens once per day and not on every visit of Bugün.
final class CarryoverShownProvider
    extends $NotifierProvider<CarryoverShown, Set<String>> {
  /// The days the carry-over screen has already opened by itself on, so it
  /// opens once per day and not on every visit of Bugün.
  CarryoverShownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'carryoverShownProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$carryoverShownHash();

  @$internal
  @override
  CarryoverShown create() => CarryoverShown();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$carryoverShownHash() => r'd717b6155cf5a90812a20ee0f9ef1bc2cdcdbddf';

/// The days the carry-over screen has already opened by itself on, so it
/// opens once per day and not on every visit of Bugün.

abstract class _$CarryoverShown extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Everything the Today screen shows, worked out by the builder (ENGINES
/// §4, ROADMAP 1.7.1–1.7.4) for the device whose `visible_on` bit is
/// [deviceBit].

@ProviderFor(todayData)
final todayDataProvider = TodayDataFamily._();

/// Everything the Today screen shows, worked out by the builder (ENGINES
/// §4, ROADMAP 1.7.1–1.7.4) for the device whose `visible_on` bit is
/// [deviceBit].

final class TodayDataProvider
    extends $FunctionalProvider<TodayData, TodayData, TodayData>
    with $Provider<TodayData> {
  /// Everything the Today screen shows, worked out by the builder (ENGINES
  /// §4, ROADMAP 1.7.1–1.7.4) for the device whose `visible_on` bit is
  /// [deviceBit].
  TodayDataProvider._({
    required TodayDataFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'todayDataProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$todayDataHash();

  @override
  String toString() {
    return r'todayDataProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<TodayData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TodayData create(Ref ref) {
    final argument = this.argument as int;
    return todayData(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TodayData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TodayData>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TodayDataProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$todayDataHash() => r'cc8e5f0b9d1f8ba07ad12fceed8efbac1c1d683c';

/// Everything the Today screen shows, worked out by the builder (ENGINES
/// §4, ROADMAP 1.7.1–1.7.4) for the device whose `visible_on` bit is
/// [deviceBit].

final class TodayDataFamily extends $Family
    with $FunctionalFamilyOverride<TodayData, int> {
  TodayDataFamily._()
    : super(
        retry: null,
        name: r'todayDataProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Everything the Today screen shows, worked out by the builder (ENGINES
  /// §4, ROADMAP 1.7.1–1.7.4) for the device whose `visible_on` bit is
  /// [deviceBit].

  TodayDataProvider call(int deviceBit) =>
      TodayDataProvider._(argument: deviceBit, from: this);

  @override
  String toString() => r'todayDataProvider';
}

/// The ids of the open tasks planned for a day before today, oldest plan
/// first ("dünden kalanlar", ENGINES §11).

@ProviderFor(carryOverTasks)
final carryOverTasksProvider = CarryOverTasksProvider._();

/// The ids of the open tasks planned for a day before today, oldest plan
/// first ("dünden kalanlar", ENGINES §11).

final class CarryOverTasksProvider
    extends $FunctionalProvider<List<Task>, List<Task>, List<Task>>
    with $Provider<List<Task>> {
  /// The ids of the open tasks planned for a day before today, oldest plan
  /// first ("dünden kalanlar", ENGINES §11).
  CarryOverTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'carryOverTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$carryOverTasksHash();

  @$internal
  @override
  $ProviderElement<List<Task>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Task> create(Ref ref) {
    return carryOverTasks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Task> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Task>>(value),
    );
  }
}

String _$carryOverTasksHash() => r'a365defba13ffdccb4587c5cd8989c21bb5956c7';
