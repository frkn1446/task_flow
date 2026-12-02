// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The routine repository (routines and their steps).

@ProviderFor(routineRepository)
final routineRepositoryProvider = RoutineRepositoryProvider._();

/// The routine repository (routines and their steps).

final class RoutineRepositoryProvider
    extends
        $FunctionalProvider<
          RoutineRepository,
          RoutineRepository,
          RoutineRepository
        >
    with $Provider<RoutineRepository> {
  /// The routine repository (routines and their steps).
  RoutineRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routineRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routineRepositoryHash();

  @$internal
  @override
  $ProviderElement<RoutineRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RoutineRepository create(Ref ref) {
    return routineRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutineRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutineRepository>(value),
    );
  }
}

String _$routineRepositoryHash() => r'e8c78f16007b8c7057c8ac5614cd4e5f2134bbfd';

/// The routine results repository.

@ProviderFor(routineLogRepository)
final routineLogRepositoryProvider = RoutineLogRepositoryProvider._();

/// The routine results repository.

final class RoutineLogRepositoryProvider
    extends
        $FunctionalProvider<
          RoutineLogRepository,
          RoutineLogRepository,
          RoutineLogRepository
        >
    with $Provider<RoutineLogRepository> {
  /// The routine results repository.
  RoutineLogRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routineLogRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routineLogRepositoryHash();

  @$internal
  @override
  $ProviderElement<RoutineLogRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RoutineLogRepository create(Ref ref) {
    return routineLogRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutineLogRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutineLogRepository>(value),
    );
  }
}

String _$routineLogRepositoryHash() =>
    r'f483924599565e60872486c72e3dcf726902a781';

/// The sets done in workout runs.

@ProviderFor(workoutSetLogRepository)
final workoutSetLogRepositoryProvider = WorkoutSetLogRepositoryProvider._();

/// The sets done in workout runs.

final class WorkoutSetLogRepositoryProvider
    extends
        $FunctionalProvider<
          WorkoutSetLogRepository,
          WorkoutSetLogRepository,
          WorkoutSetLogRepository
        >
    with $Provider<WorkoutSetLogRepository> {
  /// The sets done in workout runs.
  WorkoutSetLogRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workoutSetLogRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workoutSetLogRepositoryHash();

  @$internal
  @override
  $ProviderElement<WorkoutSetLogRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WorkoutSetLogRepository create(Ref ref) {
    return workoutSetLogRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkoutSetLogRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkoutSetLogRepository>(value),
    );
  }
}

String _$workoutSetLogRepositoryHash() =>
    r'0c1a51ee415b1dc89abc3e76c04ece782b9a4455';

/// The pause repository.

@ProviderFor(routinePauseRepository)
final routinePauseRepositoryProvider = RoutinePauseRepositoryProvider._();

/// The pause repository.

final class RoutinePauseRepositoryProvider
    extends
        $FunctionalProvider<
          RoutinePauseRepository,
          RoutinePauseRepository,
          RoutinePauseRepository
        >
    with $Provider<RoutinePauseRepository> {
  /// The pause repository.
  RoutinePauseRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routinePauseRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routinePauseRepositoryHash();

  @$internal
  @override
  $ProviderElement<RoutinePauseRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RoutinePauseRepository create(Ref ref) {
    return routinePauseRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutinePauseRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutinePauseRepository>(value),
    );
  }
}

String _$routinePauseRepositoryHash() =>
    r'd0db3aacbd1f7e078b91ace5cb4b9c50d3dcd470';

/// Pauses routines and neutralises the days it covers.

@ProviderFor(routinePauseService)
final routinePauseServiceProvider = RoutinePauseServiceProvider._();

/// Pauses routines and neutralises the days it covers.

final class RoutinePauseServiceProvider
    extends
        $FunctionalProvider<
          RoutinePauseService,
          RoutinePauseService,
          RoutinePauseService
        >
    with $Provider<RoutinePauseService> {
  /// Pauses routines and neutralises the days it covers.
  RoutinePauseServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routinePauseServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routinePauseServiceHash();

  @$internal
  @override
  $ProviderElement<RoutinePauseService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RoutinePauseService create(Ref ref) {
    return routinePauseService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutinePauseService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutinePauseService>(value),
    );
  }
}

String _$routinePauseServiceHash() =>
    r'c8e94e3ef438a7ff280fbe179bf4d05a2a7ca353';

/// The user's own templates.

@ProviderFor(templateRepository)
final templateRepositoryProvider = TemplateRepositoryProvider._();

/// The user's own templates.

final class TemplateRepositoryProvider
    extends
        $FunctionalProvider<
          TemplateRepository,
          TemplateRepository,
          TemplateRepository
        >
    with $Provider<TemplateRepository> {
  /// The user's own templates.
  TemplateRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'templateRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$templateRepositoryHash();

  @$internal
  @override
  $ProviderElement<TemplateRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TemplateRepository create(Ref ref) {
    return templateRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TemplateRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TemplateRepository>(value),
    );
  }
}

String _$templateRepositoryHash() =>
    r'9698d74061d901d5b397af99bb8d7ded1ba37f31';

/// Live list of all routines (not in the trash), in display order.

@ProviderFor(routines)
final routinesProvider = RoutinesProvider._();

/// Live list of all routines (not in the trash), in display order.

final class RoutinesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Routine>>,
          List<Routine>,
          Stream<List<Routine>>
        >
    with $FutureModifier<List<Routine>>, $StreamProvider<List<Routine>> {
  /// Live list of all routines (not in the trash), in display order.
  RoutinesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routinesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routinesHash();

  @$internal
  @override
  $StreamProviderElement<List<Routine>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Routine>> create(Ref ref) {
    return routines(ref);
  }
}

String _$routinesHash() => r'd9c9ed27420b4ede967409db5ff3b128a01bcb49';

/// One routine by id; `null` when it does not exist (or was deleted).

@ProviderFor(routineById)
final routineByIdProvider = RoutineByIdFamily._();

/// One routine by id; `null` when it does not exist (or was deleted).

final class RoutineByIdProvider
    extends
        $FunctionalProvider<AsyncValue<Routine?>, Routine?, Stream<Routine?>>
    with $FutureModifier<Routine?>, $StreamProvider<Routine?> {
  /// One routine by id; `null` when it does not exist (or was deleted).
  RoutineByIdProvider._({
    required RoutineByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'routineByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routineByIdHash();

  @override
  String toString() {
    return r'routineByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Routine?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Routine?> create(Ref ref) {
    final argument = this.argument as String;
    return routineById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RoutineByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routineByIdHash() => r'e152a4ba7b05b62f894fa55b794a0935028932c4';

/// One routine by id; `null` when it does not exist (or was deleted).

final class RoutineByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Routine?>, String> {
  RoutineByIdFamily._()
    : super(
        retry: null,
        name: r'routineByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One routine by id; `null` when it does not exist (or was deleted).

  RoutineByIdProvider call(String id) =>
      RoutineByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'routineByIdProvider';
}

/// The days an exercise (routine step) was done, newest first.

@ProviderFor(workoutHistory)
final workoutHistoryProvider = WorkoutHistoryFamily._();

/// The days an exercise (routine step) was done, newest first.

final class WorkoutHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WorkoutSession>>,
          List<WorkoutSession>,
          FutureOr<List<WorkoutSession>>
        >
    with
        $FutureModifier<List<WorkoutSession>>,
        $FutureProvider<List<WorkoutSession>> {
  /// The days an exercise (routine step) was done, newest first.
  WorkoutHistoryProvider._({
    required WorkoutHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'workoutHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workoutHistoryHash();

  @override
  String toString() {
    return r'workoutHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<WorkoutSession>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<WorkoutSession>> create(Ref ref) {
    final argument = this.argument as String;
    return workoutHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkoutHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workoutHistoryHash() => r'5266526444ca46cd31c69651dbb4aabbde81324c';

/// The days an exercise (routine step) was done, newest first.

final class WorkoutHistoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<WorkoutSession>>, String> {
  WorkoutHistoryFamily._()
    : super(
        retry: null,
        name: r'workoutHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The days an exercise (routine step) was done, newest first.

  WorkoutHistoryProvider call(String stepId) =>
      WorkoutHistoryProvider._(argument: stepId, from: this);

  @override
  String toString() => r'workoutHistoryProvider';
}

/// The steps of one routine in order.

@ProviderFor(routineSteps)
final routineStepsProvider = RoutineStepsFamily._();

/// The steps of one routine in order.

final class RoutineStepsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RoutineStep>>,
          List<RoutineStep>,
          Stream<List<RoutineStep>>
        >
    with
        $FutureModifier<List<RoutineStep>>,
        $StreamProvider<List<RoutineStep>> {
  /// The steps of one routine in order.
  RoutineStepsProvider._({
    required RoutineStepsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'routineStepsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routineStepsHash();

  @override
  String toString() {
    return r'routineStepsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<RoutineStep>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RoutineStep>> create(Ref ref) {
    final argument = this.argument as String;
    return routineSteps(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RoutineStepsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routineStepsHash() => r'71cb90094e61f7d87da92142bb2d83e7bd6a09c2';

/// The steps of one routine in order.

final class RoutineStepsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<RoutineStep>>, String> {
  RoutineStepsFamily._()
    : super(
        retry: null,
        name: r'routineStepsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The steps of one routine in order.

  RoutineStepsProvider call(String routineId) =>
      RoutineStepsProvider._(argument: routineId, from: this);

  @override
  String toString() => r'routineStepsProvider';
}

/// The steps of every routine, by routine id.

@ProviderFor(allRoutineSteps)
final allRoutineStepsProvider = AllRoutineStepsProvider._();

/// The steps of every routine, by routine id.

final class AllRoutineStepsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, List<RoutineStep>>>,
          Map<String, List<RoutineStep>>,
          Stream<Map<String, List<RoutineStep>>>
        >
    with
        $FutureModifier<Map<String, List<RoutineStep>>>,
        $StreamProvider<Map<String, List<RoutineStep>>> {
  /// The steps of every routine, by routine id.
  AllRoutineStepsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allRoutineStepsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allRoutineStepsHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, List<RoutineStep>>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, List<RoutineStep>>> create(Ref ref) {
    return allRoutineSteps(ref);
  }
}

String _$allRoutineStepsHash() => r'2f1493e046ba632786e99fc7aae5463f03c183db';

/// Every live pause.

@ProviderFor(routinePauses)
final routinePausesProvider = RoutinePausesProvider._();

/// Every live pause.

final class RoutinePausesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RoutinePause>>,
          List<RoutinePause>,
          Stream<List<RoutinePause>>
        >
    with
        $FutureModifier<List<RoutinePause>>,
        $StreamProvider<List<RoutinePause>> {
  /// Every live pause.
  RoutinePausesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routinePausesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routinePausesHash();

  @$internal
  @override
  $StreamProviderElement<List<RoutinePause>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RoutinePause>> create(Ref ref) {
    return routinePauses(ref);
  }
}

String _$routinePausesHash() => r'045b90e9e6f81d7f1429c39372507808457db6ae';

/// The user's own templates.

@ProviderFor(userTemplates)
final userTemplatesProvider = UserTemplatesProvider._();

/// The user's own templates.

final class UserTemplatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Template>>,
          List<Template>,
          Stream<List<Template>>
        >
    with $FutureModifier<List<Template>>, $StreamProvider<List<Template>> {
  /// The user's own templates.
  UserTemplatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userTemplatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userTemplatesHash();

  @$internal
  @override
  $StreamProviderElement<List<Template>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Template>> create(Ref ref) {
    return userTemplates(ref);
  }
}

String _$userTemplatesHash() => r'87843abb306497253d6a999531b0789f5bfe8535';
