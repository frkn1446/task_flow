// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How far today's (or last night's) run got, live from `ui_state`.

@ProviderFor(routineRunProgress)
final routineRunProgressProvider = RoutineRunProgressFamily._();

/// How far today's (or last night's) run got, live from `ui_state`.

final class RoutineRunProgressProvider
    extends
        $FunctionalProvider<
          AsyncValue<StepProgress>,
          StepProgress,
          Stream<StepProgress>
        >
    with $FutureModifier<StepProgress>, $StreamProvider<StepProgress> {
  /// How far today's (or last night's) run got, live from `ui_state`.
  RoutineRunProgressProvider._({
    required RoutineRunProgressFamily super.from,
    required (String, LogicalDate) super.argument,
  }) : super(
         retry: null,
         name: r'routineRunProgressProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routineRunProgressHash();

  @override
  String toString() {
    return r'routineRunProgressProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<StepProgress> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<StepProgress> create(Ref ref) {
    final argument = this.argument as (String, LogicalDate);
    return routineRunProgress(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RoutineRunProgressProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routineRunProgressHash() =>
    r'7df8da622d0efef78b96777c7dac0594fee62c6a';

/// How far today's (or last night's) run got, live from `ui_state`.

final class RoutineRunProgressFamily extends $Family
    with
        $FunctionalFamilyOverride<Stream<StepProgress>, (String, LogicalDate)> {
  RoutineRunProgressFamily._()
    : super(
        retry: null,
        name: r'routineRunProgressProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// How far today's (or last night's) run got, live from `ui_state`.

  RoutineRunProgressProvider call(String routineId, LogicalDate day) =>
      RoutineRunProgressProvider._(argument: (routineId, day), from: this);

  @override
  String toString() => r'routineRunProgressProvider';
}

/// The result of a routine on [day], live; `null` while it is open.

@ProviderFor(routineLogOn)
final routineLogOnProvider = RoutineLogOnFamily._();

/// The result of a routine on [day], live; `null` while it is open.

final class RoutineLogOnProvider
    extends
        $FunctionalProvider<
          AsyncValue<RoutineLog?>,
          RoutineLog?,
          Stream<RoutineLog?>
        >
    with $FutureModifier<RoutineLog?>, $StreamProvider<RoutineLog?> {
  /// The result of a routine on [day], live; `null` while it is open.
  RoutineLogOnProvider._({
    required RoutineLogOnFamily super.from,
    required (String, LogicalDate) super.argument,
  }) : super(
         retry: null,
         name: r'routineLogOnProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routineLogOnHash();

  @override
  String toString() {
    return r'routineLogOnProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<RoutineLog?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<RoutineLog?> create(Ref ref) {
    final argument = this.argument as (String, LogicalDate);
    return routineLogOn(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RoutineLogOnProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routineLogOnHash() => r'5375af2b0cc2860fd5672ace227e7061384327dc';

/// The result of a routine on [day], live; `null` while it is open.

final class RoutineLogOnFamily extends $Family
    with $FunctionalFamilyOverride<Stream<RoutineLog?>, (String, LogicalDate)> {
  RoutineLogOnFamily._()
    : super(
        retry: null,
        name: r'routineLogOnProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The result of a routine on [day], live; `null` while it is open.

  RoutineLogOnProvider call(String routineId, LogicalDate day) =>
      RoutineLogOnProvider._(argument: (routineId, day), from: this);

  @override
  String toString() => r'routineLogOnProvider';
}

/// The first photo attached to a routine step, shown large while the step
/// runs; `null` when there is none (or its file is gone).

@ProviderFor(stepImage)
final stepImageProvider = StepImageFamily._();

/// The first photo attached to a routine step, shown large while the step
/// runs; `null` when there is none (or its file is gone).

final class StepImageProvider
    extends $FunctionalProvider<AsyncValue<File?>, File?, FutureOr<File?>>
    with $FutureModifier<File?>, $FutureProvider<File?> {
  /// The first photo attached to a routine step, shown large while the step
  /// runs; `null` when there is none (or its file is gone).
  StepImageProvider._({
    required StepImageFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'stepImageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stepImageHash();

  @override
  String toString() {
    return r'stepImageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<File?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<File?> create(Ref ref) {
    final argument = this.argument as String;
    return stepImage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StepImageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stepImageHash() => r'5073b41a8e05a491f0a2efa767f57d1d1d46d685';

/// The first photo attached to a routine step, shown large while the step
/// runs; `null` when there is none (or its file is gone).

final class StepImageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<File?>, String> {
  StepImageFamily._()
    : super(
        retry: null,
        name: r'stepImageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The first photo attached to a routine step, shown large while the step
  /// runs; `null` when there is none (or its file is gone).

  StepImageProvider call(String stepId) =>
      StepImageProvider._(argument: stepId, from: this);

  @override
  String toString() => r'stepImageProvider';
}
