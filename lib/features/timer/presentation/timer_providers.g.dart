// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notification layer: the Android code on Android, nothing elsewhere.
/// Tests override it with a fake.

@ProviderFor(timerNotificationPort)
final timerNotificationPortProvider = TimerNotificationPortProvider._();

/// The notification layer: the Android code on Android, nothing elsewhere.
/// Tests override it with a fake.

final class TimerNotificationPortProvider
    extends
        $FunctionalProvider<
          TimerNotificationPort,
          TimerNotificationPort,
          TimerNotificationPort
        >
    with $Provider<TimerNotificationPort> {
  /// The notification layer: the Android code on Android, nothing elsewhere.
  /// Tests override it with a fake.
  TimerNotificationPortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timerNotificationPortProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timerNotificationPortHash();

  @$internal
  @override
  $ProviderElement<TimerNotificationPort> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TimerNotificationPort create(Ref ref) {
    return timerNotificationPort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimerNotificationPort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimerNotificationPort>(value),
    );
  }
}

String _$timerNotificationPortHash() =>
    r'069237fff7174c74d132a1a2d1675e793d87d00f';

@ProviderFor(timerRepository)
final timerRepositoryProvider = TimerRepositoryProvider._();

final class TimerRepositoryProvider
    extends
        $FunctionalProvider<TimerRepository, TimerRepository, TimerRepository>
    with $Provider<TimerRepository> {
  TimerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timerRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timerRepositoryHash();

  @$internal
  @override
  $ProviderElement<TimerRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TimerRepository create(Ref ref) {
    return timerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimerRepository>(value),
    );
  }
}

String _$timerRepositoryHash() => r'8a2260f1dd1d5b01861996a0cea8886d159ed77f';

@ProviderFor(timerService)
final timerServiceProvider = TimerServiceProvider._();

final class TimerServiceProvider
    extends $FunctionalProvider<TimerService, TimerService, TimerService>
    with $Provider<TimerService> {
  TimerServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timerServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timerServiceHash();

  @$internal
  @override
  $ProviderElement<TimerService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TimerService create(Ref ref) {
    return timerService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimerService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimerService>(value),
    );
  }
}

String _$timerServiceHash() => r'450b70e2699875b70828c43fab27d08015a97ad1';

/// The one service behind every action on a job (DNT-34 B).

@ProviderFor(workService)
final workServiceProvider = WorkServiceProvider._();

/// The one service behind every action on a job (DNT-34 B).

final class WorkServiceProvider
    extends $FunctionalProvider<WorkService, WorkService, WorkService>
    with $Provider<WorkService> {
  /// The one service behind every action on a job (DNT-34 B).
  WorkServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workServiceHash();

  @$internal
  @override
  $ProviderElement<WorkService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WorkService create(Ref ref) {
    return workService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkService>(value),
    );
  }
}

String _$workServiceHash() => r'7404dc6f73c9d9c67188fbda8dfdd921bc01487e';

/// The timer that counts as running now: the running session, else the most
/// recently paused one.

@ProviderFor(activeTimer)
final activeTimerProvider = ActiveTimerProvider._();

/// The timer that counts as running now: the running session, else the most
/// recently paused one.

final class ActiveTimerProvider
    extends
        $FunctionalProvider<
          AsyncValue<TimerRecord?>,
          TimerRecord?,
          Stream<TimerRecord?>
        >
    with $FutureModifier<TimerRecord?>, $StreamProvider<TimerRecord?> {
  /// The timer that counts as running now: the running session, else the most
  /// recently paused one.
  ActiveTimerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeTimerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeTimerHash();

  @$internal
  @override
  $StreamProviderElement<TimerRecord?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<TimerRecord?> create(Ref ref) {
    return activeTimer(ref);
  }
}

String _$activeTimerHash() => r'5f36c00752706b9c984d6c58b4da113b97fd5895';

/// Every open session (one running, the rest paused).

@ProviderFor(openTimers)
final openTimersProvider = OpenTimersProvider._();

/// Every open session (one running, the rest paused).

final class OpenTimersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TimerRecord>>,
          List<TimerRecord>,
          Stream<List<TimerRecord>>
        >
    with
        $FutureModifier<List<TimerRecord>>,
        $StreamProvider<List<TimerRecord>> {
  /// Every open session (one running, the rest paused).
  OpenTimersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openTimersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openTimersHash();

  @$internal
  @override
  $StreamProviderElement<List<TimerRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TimerRecord>> create(Ref ref) {
    return openTimers(ref);
  }
}

String _$openTimersHash() => r'd7490908e65e1931268dab9ab926d9b6ebbc6a45';

/// The current instant (UTC epoch ms), once a second while something watches
/// it. Screens show the timer from [elapsedMs] and this value; nothing counts
/// by itself (ENGINES §8, H9).

@ProviderFor(timerNow)
final timerNowProvider = TimerNowProvider._();

/// The current instant (UTC epoch ms), once a second while something watches
/// it. Screens show the timer from [elapsedMs] and this value; nothing counts
/// by itself (ENGINES §8, H9).

final class TimerNowProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// The current instant (UTC epoch ms), once a second while something watches
  /// it. Screens show the timer from [elapsedMs] and this value; nothing counts
  /// by itself (ENGINES §8, H9).
  TimerNowProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timerNowProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timerNowHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return timerNow(ref);
  }
}

String _$timerNowHash() => r'758c011dbbb9280a222a3ea3147899d96d40a90c';

/// Finished sessions of one target, newest first.

@ProviderFor(targetSessions)
final targetSessionsProvider = TargetSessionsFamily._();

/// Finished sessions of one target, newest first.

final class TargetSessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TimerRecord>>,
          List<TimerRecord>,
          Stream<List<TimerRecord>>
        >
    with
        $FutureModifier<List<TimerRecord>>,
        $StreamProvider<List<TimerRecord>> {
  /// Finished sessions of one target, newest first.
  TargetSessionsProvider._({
    required TargetSessionsFamily super.from,
    required (TimerTargetType, String) super.argument,
  }) : super(
         retry: null,
         name: r'targetSessionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$targetSessionsHash();

  @override
  String toString() {
    return r'targetSessionsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<TimerRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TimerRecord>> create(Ref ref) {
    final argument = this.argument as (TimerTargetType, String);
    return targetSessions(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TargetSessionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$targetSessionsHash() => r'f40ce46ade7d0f37362ae8534933e0b80a36b712';

/// Finished sessions of one target, newest first.

final class TargetSessionsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<TimerRecord>>,
          (TimerTargetType, String)
        > {
  TargetSessionsFamily._()
    : super(
        retry: null,
        name: r'targetSessionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Finished sessions of one target, newest first.

  TargetSessionsProvider call(TimerTargetType type, String targetId) =>
      TargetSessionsProvider._(argument: (type, targetId), from: this);

  @override
  String toString() => r'targetSessionsProvider';
}

/// What the system says about notifications now (permission on or off).
/// Invalidate it when the app comes back to the front.

@ProviderFor(notificationStatus)
final notificationStatusProvider = NotificationStatusProvider._();

/// What the system says about notifications now (permission on or off).
/// Invalidate it when the app comes back to the front.

final class NotificationStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<TimerNotificationStatus>,
          TimerNotificationStatus,
          FutureOr<TimerNotificationStatus>
        >
    with
        $FutureModifier<TimerNotificationStatus>,
        $FutureProvider<TimerNotificationStatus> {
  /// What the system says about notifications now (permission on or off).
  /// Invalidate it when the app comes back to the front.
  NotificationStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationStatusHash();

  @$internal
  @override
  $FutureProviderElement<TimerNotificationStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TimerNotificationStatus> create(Ref ref) {
    return notificationStatus(ref);
  }
}

String _$notificationStatusHash() =>
    r'5c12a9acb63cb943764388006d4c76038413090e';

/// Every finished session, live.

@ProviderFor(finishedSessions)
final finishedSessionsProvider = FinishedSessionsProvider._();

/// Every finished session, live.

final class FinishedSessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TimerRecord>>,
          List<TimerRecord>,
          Stream<List<TimerRecord>>
        >
    with
        $FutureModifier<List<TimerRecord>>,
        $StreamProvider<List<TimerRecord>> {
  /// Every finished session, live.
  FinishedSessionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'finishedSessionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$finishedSessionsHash();

  @$internal
  @override
  $StreamProviderElement<List<TimerRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TimerRecord>> create(Ref ref) {
    return finishedSessions(ref);
  }
}

String _$finishedSessionsHash() => r'9448aa4dcf885e391935008858e972f42465f13f';

/// The title and project of what a timer runs on.

@ProviderFor(timerTargetInfo)
final timerTargetInfoProvider = TimerTargetInfoFamily._();

/// The title and project of what a timer runs on.

final class TimerTargetInfoProvider
    extends
        $FunctionalProvider<
          AsyncValue<TimerTargetInfo>,
          TimerTargetInfo,
          FutureOr<TimerTargetInfo>
        >
    with $FutureModifier<TimerTargetInfo>, $FutureProvider<TimerTargetInfo> {
  /// The title and project of what a timer runs on.
  TimerTargetInfoProvider._({
    required TimerTargetInfoFamily super.from,
    required (TimerTargetType, String?) super.argument,
  }) : super(
         retry: null,
         name: r'timerTargetInfoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$timerTargetInfoHash();

  @override
  String toString() {
    return r'timerTargetInfoProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<TimerTargetInfo> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TimerTargetInfo> create(Ref ref) {
    final argument = this.argument as (TimerTargetType, String?);
    return timerTargetInfo(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TimerTargetInfoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$timerTargetInfoHash() => r'f2ac6c23c5d1c9955ea81559a45489974feaffa3';

/// The title and project of what a timer runs on.

final class TimerTargetInfoFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<TimerTargetInfo>,
          (TimerTargetType, String?)
        > {
  TimerTargetInfoFamily._()
    : super(
        retry: null,
        name: r'timerTargetInfoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The title and project of what a timer runs on.

  TimerTargetInfoProvider call(TimerTargetType type, String? targetId) =>
      TimerTargetInfoProvider._(argument: (type, targetId), from: this);

  @override
  String toString() => r'timerTargetInfoProvider';
}

/// The open timer of each task (by task id), for the ▶ buttons of task rows.

@ProviderFor(openTaskTimers)
final openTaskTimersProvider = OpenTaskTimersProvider._();

/// The open timer of each task (by task id), for the ▶ buttons of task rows.

final class OpenTaskTimersProvider
    extends
        $FunctionalProvider<
          Map<String, TimerRecord>,
          Map<String, TimerRecord>,
          Map<String, TimerRecord>
        >
    with $Provider<Map<String, TimerRecord>> {
  /// The open timer of each task (by task id), for the ▶ buttons of task rows.
  OpenTaskTimersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openTaskTimersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openTaskTimersHash();

  @$internal
  @override
  $ProviderElement<Map<String, TimerRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, TimerRecord> create(Ref ref) {
    return openTaskTimers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, TimerRecord> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, TimerRecord>>(value),
    );
  }
}

String _$openTaskTimersHash() => r'31b246477887e60057021e11de78f4592b5bbe9e';

/// The open timer of each routine (by routine id).

@ProviderFor(openRoutineTimers)
final openRoutineTimersProvider = OpenRoutineTimersProvider._();

/// The open timer of each routine (by routine id).

final class OpenRoutineTimersProvider
    extends
        $FunctionalProvider<
          Map<String, TimerRecord>,
          Map<String, TimerRecord>,
          Map<String, TimerRecord>
        >
    with $Provider<Map<String, TimerRecord>> {
  /// The open timer of each routine (by routine id).
  OpenRoutineTimersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openRoutineTimersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openRoutineTimersHash();

  @$internal
  @override
  $ProviderElement<Map<String, TimerRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, TimerRecord> create(Ref ref) {
    return openRoutineTimers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, TimerRecord> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, TimerRecord>>(value),
    );
  }
}

String _$openRoutineTimersHash() => r'c7d0cc2f3dd1880f0abd0f57c75f55ee1d761ecc';

/// Whether the app rebuilds the timer notification at start and on resume.
/// Only Android has one; tests override it to check the wiring.

@ProviderFor(timerResyncEnabled)
final timerResyncEnabledProvider = TimerResyncEnabledProvider._();

/// Whether the app rebuilds the timer notification at start and on resume.
/// Only Android has one; tests override it to check the wiring.

final class TimerResyncEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the app rebuilds the timer notification at start and on resume.
  /// Only Android has one; tests override it to check the wiring.
  TimerResyncEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timerResyncEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timerResyncEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return timerResyncEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$timerResyncEnabledHash() =>
    r'a8270f1ae6fa7f19c6a0014f8386ad4d22c81f6d';

/// The sessions of one logical day (not cancelled), live.

@ProviderFor(daySessions)
final daySessionsProvider = DaySessionsFamily._();

/// The sessions of one logical day (not cancelled), live.

final class DaySessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TimerRecord>>,
          List<TimerRecord>,
          Stream<List<TimerRecord>>
        >
    with
        $FutureModifier<List<TimerRecord>>,
        $StreamProvider<List<TimerRecord>> {
  /// The sessions of one logical day (not cancelled), live.
  DaySessionsProvider._({
    required DaySessionsFamily super.from,
    required LogicalDate super.argument,
  }) : super(
         retry: null,
         name: r'daySessionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$daySessionsHash();

  @override
  String toString() {
    return r'daySessionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<TimerRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TimerRecord>> create(Ref ref) {
    final argument = this.argument as LogicalDate;
    return daySessions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DaySessionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$daySessionsHash() => r'e871baf549f1313233c52737c24c08487502c950';

/// The sessions of one logical day (not cancelled), live.

final class DaySessionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TimerRecord>>, LogicalDate> {
  DaySessionsFamily._()
    : super(
        retry: null,
        name: r'daySessionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The sessions of one logical day (not cancelled), live.

  DaySessionsProvider call(LogicalDate date) =>
      DaySessionsProvider._(argument: date, from: this);

  @override
  String toString() => r'daySessionsProvider';
}

/// The finished time of every task over all days, by task id, live.

@ProviderFor(finishedTaskWork)
final finishedTaskWorkProvider = FinishedTaskWorkProvider._();

/// The finished time of every task over all days, by task id, live.

final class FinishedTaskWorkProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          Stream<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $StreamProvider<Map<String, int>> {
  /// The finished time of every task over all days, by task id, live.
  FinishedTaskWorkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'finishedTaskWorkProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$finishedTaskWorkHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, int>> create(Ref ref) {
    return finishedTaskWork(ref);
  }
}

String _$finishedTaskWorkHash() => r'9f76ca316a5abd1146ca893936c89f9934c98f4f';
