// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_list_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(taskListSettings)
final taskListSettingsProvider = TaskListSettingsProvider._();

final class TaskListSettingsProvider
    extends
        $FunctionalProvider<
          TaskListSettings,
          TaskListSettings,
          TaskListSettings
        >
    with $Provider<TaskListSettings> {
  TaskListSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskListSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskListSettingsHash();

  @$internal
  @override
  $ProviderElement<TaskListSettings> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TaskListSettings create(Ref ref) {
    return taskListSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskListSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskListSettings>(value),
    );
  }
}

String _$taskListSettingsHash() => r'443896873cc0534aca060319a0b61fa823737382';
