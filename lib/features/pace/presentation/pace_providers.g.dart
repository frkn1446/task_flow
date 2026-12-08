// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pace_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(progressLogRepository)
final progressLogRepositoryProvider = ProgressLogRepositoryProvider._();

final class ProgressLogRepositoryProvider
    extends
        $FunctionalProvider<
          ProgressLogRepository,
          ProgressLogRepository,
          ProgressLogRepository
        >
    with $Provider<ProgressLogRepository> {
  ProgressLogRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'progressLogRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$progressLogRepositoryHash();

  @$internal
  @override
  $ProviderElement<ProgressLogRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProgressLogRepository create(Ref ref) {
    return progressLogRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProgressLogRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProgressLogRepository>(value),
    );
  }
}

String _$progressLogRepositoryHash() =>
    r'aa88880cac7d743957175e6f8d626f691ab6d80c';

/// The logs of one project, live.

@ProviderFor(projectProgress)
final projectProgressProvider = ProjectProgressFamily._();

/// The logs of one project, live.

final class ProjectProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProgressLog>>,
          List<ProgressLog>,
          Stream<List<ProgressLog>>
        >
    with
        $FutureModifier<List<ProgressLog>>,
        $StreamProvider<List<ProgressLog>> {
  /// The logs of one project, live.
  ProjectProgressProvider._({
    required ProjectProgressFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectProgressHash();

  @override
  String toString() {
    return r'projectProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ProgressLog>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ProgressLog>> create(Ref ref) {
    final argument = this.argument as String;
    return projectProgress(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectProgressHash() => r'59d1682324c3f519c2ab2d12b535cb1be01c15d9';

/// The logs of one project, live.

final class ProjectProgressFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ProgressLog>>, String> {
  ProjectProgressFamily._()
    : super(
        retry: null,
        name: r'projectProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The logs of one project, live.

  ProjectProgressProvider call(String projectId) =>
      ProjectProgressProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectProgressProvider';
}

/// Minutes per unit learned from the sessions progress was entered for.

@ProviderFor(projectMinutesPerUnit)
final projectMinutesPerUnitProvider = ProjectMinutesPerUnitFamily._();

/// Minutes per unit learned from the sessions progress was entered for.

final class ProjectMinutesPerUnitProvider
    extends $FunctionalProvider<AsyncValue<double?>, double?, FutureOr<double?>>
    with $FutureModifier<double?>, $FutureProvider<double?> {
  /// Minutes per unit learned from the sessions progress was entered for.
  ProjectMinutesPerUnitProvider._({
    required ProjectMinutesPerUnitFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectMinutesPerUnitProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectMinutesPerUnitHash();

  @override
  String toString() {
    return r'projectMinutesPerUnitProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<double?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<double?> create(Ref ref) {
    final argument = this.argument as String;
    return projectMinutesPerUnit(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectMinutesPerUnitProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectMinutesPerUnitHash() =>
    r'b495ed67fe7d24275ddbfc5562b159303df67c7f';

/// Minutes per unit learned from the sessions progress was entered for.

final class ProjectMinutesPerUnitFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<double?>, String> {
  ProjectMinutesPerUnitFamily._()
    : super(
        retry: null,
        name: r'projectMinutesPerUnitProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Minutes per unit learned from the sessions progress was entered for.

  ProjectMinutesPerUnitProvider call(String projectId) =>
      ProjectMinutesPerUnitProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectMinutesPerUnitProvider';
}

/// The pace of a project with a target and a deadline, else `null`.

@ProviderFor(projectPace)
final projectPaceProvider = ProjectPaceFamily._();

/// The pace of a project with a target and a deadline, else `null`.

final class ProjectPaceProvider
    extends $FunctionalProvider<PaceResult?, PaceResult?, PaceResult?>
    with $Provider<PaceResult?> {
  /// The pace of a project with a target and a deadline, else `null`.
  ProjectPaceProvider._({
    required ProjectPaceFamily super.from,
    required Project super.argument,
  }) : super(
         retry: null,
         name: r'projectPaceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectPaceHash();

  @override
  String toString() {
    return r'projectPaceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<PaceResult?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PaceResult? create(Ref ref) {
    final argument = this.argument as Project;
    return projectPace(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PaceResult? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PaceResult?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectPaceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectPaceHash() => r'dc5e7e15f100715d5ed4fe05c7b8d6273ea45eef';

/// The pace of a project with a target and a deadline, else `null`.

final class ProjectPaceFamily extends $Family
    with $FunctionalFamilyOverride<PaceResult?, Project> {
  ProjectPaceFamily._()
    : super(
        retry: null,
        name: r'projectPaceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The pace of a project with a target and a deadline, else `null`.

  ProjectPaceProvider call(Project project) =>
      ProjectPaceProvider._(argument: project, from: this);

  @override
  String toString() => r'projectPaceProvider';
}

/// The logs of one task, live.

@ProviderFor(taskProgress)
final taskProgressProvider = TaskProgressFamily._();

/// The logs of one task, live.

final class TaskProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProgressLog>>,
          List<ProgressLog>,
          Stream<List<ProgressLog>>
        >
    with
        $FutureModifier<List<ProgressLog>>,
        $StreamProvider<List<ProgressLog>> {
  /// The logs of one task, live.
  TaskProgressProvider._({
    required TaskProgressFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskProgressHash();

  @override
  String toString() {
    return r'taskProgressProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ProgressLog>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ProgressLog>> create(Ref ref) {
    final argument = this.argument as String;
    return taskProgress(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskProgressHash() => r'aab7c23e65798bdb6d2f7eed7e72f4cc8d39d799';

/// The logs of one task, live.

final class TaskProgressFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ProgressLog>>, String> {
  TaskProgressFamily._()
    : super(
        retry: null,
        name: r'taskProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The logs of one task, live.

  TaskProgressProvider call(String taskId) =>
      TaskProgressProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskProgressProvider';
}

/// Minutes per unit learned from the sessions of a task.

@ProviderFor(taskMinutesPerUnit)
final taskMinutesPerUnitProvider = TaskMinutesPerUnitFamily._();

/// Minutes per unit learned from the sessions of a task.

final class TaskMinutesPerUnitProvider
    extends $FunctionalProvider<AsyncValue<double?>, double?, FutureOr<double?>>
    with $FutureModifier<double?>, $FutureProvider<double?> {
  /// Minutes per unit learned from the sessions of a task.
  TaskMinutesPerUnitProvider._({
    required TaskMinutesPerUnitFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskMinutesPerUnitProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskMinutesPerUnitHash();

  @override
  String toString() {
    return r'taskMinutesPerUnitProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<double?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<double?> create(Ref ref) {
    final argument = this.argument as String;
    return taskMinutesPerUnit(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskMinutesPerUnitProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskMinutesPerUnitHash() =>
    r'e5261045b2d37b13efa9fabde27f90ac1aae7609';

/// Minutes per unit learned from the sessions of a task.

final class TaskMinutesPerUnitFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<double?>, String> {
  TaskMinutesPerUnitFamily._()
    : super(
        retry: null,
        name: r'taskMinutesPerUnitProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Minutes per unit learned from the sessions of a task.

  TaskMinutesPerUnitProvider call(String taskId) =>
      TaskMinutesPerUnitProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskMinutesPerUnitProvider';
}

/// The pace of a task with a target and a deadline (DNT-29): starts the
/// day the target was entered; without a deadline there is no pace.

@ProviderFor(taskPace)
final taskPaceProvider = TaskPaceFamily._();

/// The pace of a task with a target and a deadline (DNT-29): starts the
/// day the target was entered; without a deadline there is no pace.

final class TaskPaceProvider
    extends $FunctionalProvider<PaceResult?, PaceResult?, PaceResult?>
    with $Provider<PaceResult?> {
  /// The pace of a task with a target and a deadline (DNT-29): starts the
  /// day the target was entered; without a deadline there is no pace.
  TaskPaceProvider._({
    required TaskPaceFamily super.from,
    required Task super.argument,
  }) : super(
         retry: null,
         name: r'taskPaceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskPaceHash();

  @override
  String toString() {
    return r'taskPaceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<PaceResult?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PaceResult? create(Ref ref) {
    final argument = this.argument as Task;
    return taskPace(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PaceResult? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PaceResult?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TaskPaceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskPaceHash() => r'741b88acc7b701266a147acb4c4f5d91ace69232';

/// The pace of a task with a target and a deadline (DNT-29): starts the
/// day the target was entered; without a deadline there is no pace.

final class TaskPaceFamily extends $Family
    with $FunctionalFamilyOverride<PaceResult?, Task> {
  TaskPaceFamily._()
    : super(
        retry: null,
        name: r'taskPaceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The pace of a task with a target and a deadline (DNT-29): starts the
  /// day the target was entered; without a deadline there is no pace.

  TaskPaceProvider call(Task task) =>
      TaskPaceProvider._(argument: task, from: this);

  @override
  String toString() => r'taskPaceProvider';
}

/// Expected against real progress of a project day by day (statistics,
/// ROADMAP 3.3.3); empty without a target and a deadline.

@ProviderFor(projectPaceSeries)
final projectPaceSeriesProvider = ProjectPaceSeriesFamily._();

/// Expected against real progress of a project day by day (statistics,
/// ROADMAP 3.3.3); empty without a target and a deadline.

final class ProjectPaceSeriesProvider
    extends
        $FunctionalProvider<List<PacePoint>, List<PacePoint>, List<PacePoint>>
    with $Provider<List<PacePoint>> {
  /// Expected against real progress of a project day by day (statistics,
  /// ROADMAP 3.3.3); empty without a target and a deadline.
  ProjectPaceSeriesProvider._({
    required ProjectPaceSeriesFamily super.from,
    required Project super.argument,
  }) : super(
         retry: null,
         name: r'projectPaceSeriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectPaceSeriesHash();

  @override
  String toString() {
    return r'projectPaceSeriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<PacePoint>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<PacePoint> create(Ref ref) {
    final argument = this.argument as Project;
    return projectPaceSeries(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PacePoint> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PacePoint>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectPaceSeriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectPaceSeriesHash() => r'66f9504a47d1e087544636531a4adb20f76f71c5';

/// Expected against real progress of a project day by day (statistics,
/// ROADMAP 3.3.3); empty without a target and a deadline.

final class ProjectPaceSeriesFamily extends $Family
    with $FunctionalFamilyOverride<List<PacePoint>, Project> {
  ProjectPaceSeriesFamily._()
    : super(
        retry: null,
        name: r'projectPaceSeriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Expected against real progress of a project day by day (statistics,
  /// ROADMAP 3.3.3); empty without a target and a deadline.

  ProjectPaceSeriesProvider call(Project project) =>
      ProjectPaceSeriesProvider._(argument: project, from: this);

  @override
  String toString() => r'projectPaceSeriesProvider';
}
