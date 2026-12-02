// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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
