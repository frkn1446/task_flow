// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(taskRepository)
final taskRepositoryProvider = TaskRepositoryProvider._();

final class TaskRepositoryProvider
    extends $FunctionalProvider<TaskRepository, TaskRepository, TaskRepository>
    with $Provider<TaskRepository> {
  TaskRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskRepositoryHash();

  @$internal
  @override
  $ProviderElement<TaskRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TaskRepository create(Ref ref) {
    return taskRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskRepository>(value),
    );
  }
}

String _$taskRepositoryHash() => r'40bc022375c6c88550b1e8f15240836764ad407b';

@ProviderFor(checklistRepository)
final checklistRepositoryProvider = ChecklistRepositoryProvider._();

final class ChecklistRepositoryProvider
    extends
        $FunctionalProvider<
          ChecklistRepository,
          ChecklistRepository,
          ChecklistRepository
        >
    with $Provider<ChecklistRepository> {
  ChecklistRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checklistRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checklistRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChecklistRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ChecklistRepository create(Ref ref) {
    return checklistRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChecklistRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChecklistRepository>(value),
    );
  }
}

String _$checklistRepositoryHash() =>
    r'4ca28df9ce1208314dded5b5e81323ad58e5f311';

@ProviderFor(tagRepository)
final tagRepositoryProvider = TagRepositoryProvider._();

final class TagRepositoryProvider
    extends $FunctionalProvider<TagRepository, TagRepository, TagRepository>
    with $Provider<TagRepository> {
  TagRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tagRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tagRepositoryHash();

  @$internal
  @override
  $ProviderElement<TagRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TagRepository create(Ref ref) {
    return tagRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TagRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TagRepository>(value),
    );
  }
}

String _$tagRepositoryHash() => r'8553d9e6872da95e05cda5fb608fbfe0a75310ed';

/// Every live task, in `(sortKey, id)` order.

@ProviderFor(allTasks)
final allTasksProvider = AllTasksProvider._();

/// Every live task, in `(sortKey, id)` order.

final class AllTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Task>>,
          List<Task>,
          Stream<List<Task>>
        >
    with $FutureModifier<List<Task>>, $StreamProvider<List<Task>> {
  /// Every live task, in `(sortKey, id)` order.
  AllTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<Task>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Task>> create(Ref ref) {
    return allTasks(ref);
  }
}

String _$allTasksHash() => r'd88bba62b0b7070462c4a2ee2fa06e9a024c9ad7';

/// The live tasks somebody is asked to work on: those of active projects and
/// of the Inbox. A project that is on hold, for someday, archived or deleted
/// asks for nothing, so whatever plans, reminds or calls something late
/// takes this list and not [allTasks] (DNT-35).

@ProviderFor(activeTasks)
final activeTasksProvider = ActiveTasksProvider._();

/// The live tasks somebody is asked to work on: those of active projects and
/// of the Inbox. A project that is on hold, for someday, archived or deleted
/// asks for nothing, so whatever plans, reminds or calls something late
/// takes this list and not [allTasks] (DNT-35).

final class ActiveTasksProvider
    extends $FunctionalProvider<List<Task>, List<Task>, List<Task>>
    with $Provider<List<Task>> {
  /// The live tasks somebody is asked to work on: those of active projects and
  /// of the Inbox. A project that is on hold, for someday, archived or deleted
  /// asks for nothing, so whatever plans, reminds or calls something late
  /// takes this list and not [allTasks] (DNT-35).
  ActiveTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeTasksHash();

  @$internal
  @override
  $ProviderElement<List<Task>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Task> create(Ref ref) {
    return activeTasks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Task> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Task>>(value),
    );
  }
}

String _$activeTasksHash() => r'c1496ac2489d5067266bc86199174b47600a48e4';

/// The live tasks of one project in order, done ones included.

@ProviderFor(projectTasks)
final projectTasksProvider = ProjectTasksFamily._();

/// The live tasks of one project in order, done ones included.

final class ProjectTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Task>>,
          List<Task>,
          Stream<List<Task>>
        >
    with $FutureModifier<List<Task>>, $StreamProvider<List<Task>> {
  /// The live tasks of one project in order, done ones included.
  ProjectTasksProvider._({
    required ProjectTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectTasksHash();

  @override
  String toString() {
    return r'projectTasksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Task>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Task>> create(Ref ref) {
    final argument = this.argument as String;
    return projectTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectTasksHash() => r'63d434a90a82b93f6a8cecbccb21056264305a2e';

/// The live tasks of one project in order, done ones included.

final class ProjectTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Task>>, String> {
  ProjectTasksFamily._()
    : super(
        retry: null,
        name: r'projectTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The live tasks of one project in order, done ones included.

  ProjectTasksProvider call(String projectId) =>
      ProjectTasksProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectTasksProvider';
}

/// One live task; `null` when it does not exist (or was deleted).

@ProviderFor(taskById)
final taskByIdProvider = TaskByIdFamily._();

/// One live task; `null` when it does not exist (or was deleted).

final class TaskByIdProvider
    extends $FunctionalProvider<AsyncValue<Task?>, Task?, Stream<Task?>>
    with $FutureModifier<Task?>, $StreamProvider<Task?> {
  /// One live task; `null` when it does not exist (or was deleted).
  TaskByIdProvider._({
    required TaskByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskByIdHash();

  @override
  String toString() {
    return r'taskByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Task?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Task?> create(Ref ref) {
    final argument = this.argument as String;
    return taskById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskByIdHash() => r'47672544a367eec0c7162ffd7add0ac5c0f89b7f';

/// One live task; `null` when it does not exist (or was deleted).

final class TaskByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Task?>, String> {
  TaskByIdFamily._()
    : super(
        retry: null,
        name: r'taskByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One live task; `null` when it does not exist (or was deleted).

  TaskByIdProvider call(String id) =>
      TaskByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'taskByIdProvider';
}

/// The sub-steps of one task in order.

@ProviderFor(checklistOf)
final checklistOfProvider = ChecklistOfFamily._();

/// The sub-steps of one task in order.

final class ChecklistOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChecklistItem>>,
          List<ChecklistItem>,
          Stream<List<ChecklistItem>>
        >
    with
        $FutureModifier<List<ChecklistItem>>,
        $StreamProvider<List<ChecklistItem>> {
  /// The sub-steps of one task in order.
  ChecklistOfProvider._({
    required ChecklistOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'checklistOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$checklistOfHash();

  @override
  String toString() {
    return r'checklistOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ChecklistItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChecklistItem>> create(Ref ref) {
    final argument = this.argument as String;
    return checklistOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChecklistOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$checklistOfHash() => r'c8421da1baa26de077d3cf6b2b1e6aaf4d4475cc';

/// The sub-steps of one task in order.

final class ChecklistOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ChecklistItem>>, String> {
  ChecklistOfFamily._()
    : super(
        retry: null,
        name: r'checklistOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The sub-steps of one task in order.

  ChecklistOfProvider call(String taskId) =>
      ChecklistOfProvider._(argument: taskId, from: this);

  @override
  String toString() => r'checklistOfProvider';
}

/// All live tags by name.

@ProviderFor(allTags)
final allTagsProvider = AllTagsProvider._();

/// All live tags by name.

final class AllTagsProvider
    extends
        $FunctionalProvider<AsyncValue<List<Tag>>, List<Tag>, Stream<List<Tag>>>
    with $FutureModifier<List<Tag>>, $StreamProvider<List<Tag>> {
  /// All live tags by name.
  AllTagsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allTagsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allTagsHash();

  @$internal
  @override
  $StreamProviderElement<List<Tag>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Tag>> create(Ref ref) {
    return allTags(ref);
  }
}

String _$allTagsHash() => r'b881b2201f6debe5c9a275a288c5ac1d56ea8d98';

/// The ids of the tags on one task.

@ProviderFor(tagIdsOf)
final tagIdsOfProvider = TagIdsOfFamily._();

/// The ids of the tags on one task.

final class TagIdsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  /// The ids of the tags on one task.
  TagIdsOfProvider._({
    required TagIdsOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'tagIdsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tagIdsOfHash();

  @override
  String toString() {
    return r'tagIdsOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    final argument = this.argument as String;
    return tagIdsOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TagIdsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tagIdsOfHash() => r'0e0152f8ab7bdec18c9c6f09679e58beab922110';

/// The ids of the tags on one task.

final class TagIdsOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Set<String>>, String> {
  TagIdsOfFamily._()
    : super(
        retry: null,
        name: r'tagIdsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The ids of the tags on one task.

  TagIdsOfProvider call(String taskId) =>
      TagIdsOfProvider._(argument: taskId, from: this);

  @override
  String toString() => r'tagIdsOfProvider';
}
