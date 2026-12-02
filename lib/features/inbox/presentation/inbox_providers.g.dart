// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The live tasks that belong to no project, in order (done ones too).

@ProviderFor(inboxTasks)
final inboxTasksProvider = InboxTasksProvider._();

/// The live tasks that belong to no project, in order (done ones too).

final class InboxTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Task>>,
          List<Task>,
          Stream<List<Task>>
        >
    with $FutureModifier<List<Task>>, $StreamProvider<List<Task>> {
  /// The live tasks that belong to no project, in order (done ones too).
  InboxTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<Task>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Task>> create(Ref ref) {
    return inboxTasks(ref);
  }
}

String _$inboxTasksHash() => r'02d57502ed79be3e7341118022df543924947694';

/// How many open tasks wait in the Inbox.

@ProviderFor(inboxOpenCount)
final inboxOpenCountProvider = InboxOpenCountProvider._();

/// How many open tasks wait in the Inbox.

final class InboxOpenCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// How many open tasks wait in the Inbox.
  InboxOpenCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxOpenCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxOpenCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return inboxOpenCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$inboxOpenCountHash() => r'47ce7ca5eddbb579b650fadf5d28cd96b2aed55c';
