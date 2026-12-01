// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(taskActions)
final taskActionsProvider = TaskActionsProvider._();

final class TaskActionsProvider
    extends $FunctionalProvider<TaskActions, TaskActions, TaskActions>
    with $Provider<TaskActions> {
  TaskActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskActionsHash();

  @$internal
  @override
  $ProviderElement<TaskActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TaskActions create(Ref ref) {
    return taskActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskActions>(value),
    );
  }
}

String _$taskActionsHash() => r'aeca6e2690128765ec396d4cd5273e31fa45374d';
