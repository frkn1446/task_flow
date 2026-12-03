// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logbook_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(logbookRepository)
final logbookRepositoryProvider = LogbookRepositoryProvider._();

final class LogbookRepositoryProvider
    extends
        $FunctionalProvider<
          LogbookRepository,
          LogbookRepository,
          LogbookRepository
        >
    with $Provider<LogbookRepository> {
  LogbookRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logbookRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logbookRepositoryHash();

  @$internal
  @override
  $ProviderElement<LogbookRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LogbookRepository create(Ref ref) {
    return logbookRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LogbookRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LogbookRepository>(value),
    );
  }
}

String _$logbookRepositoryHash() => r'cf3bffcbf5dd043a36ecf77ae8b32cf7f2bb18e8';

/// Finished tasks and routines, newest first, live.

@ProviderFor(logbookEntries)
final logbookEntriesProvider = LogbookEntriesProvider._();

/// Finished tasks and routines, newest first, live.

final class LogbookEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LogbookEntry>>,
          List<LogbookEntry>,
          Stream<List<LogbookEntry>>
        >
    with
        $FutureModifier<List<LogbookEntry>>,
        $StreamProvider<List<LogbookEntry>> {
  /// Finished tasks and routines, newest first, live.
  LogbookEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logbookEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logbookEntriesHash();

  @$internal
  @override
  $StreamProviderElement<List<LogbookEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LogbookEntry>> create(Ref ref) {
    return logbookEntries(ref);
  }
}

String _$logbookEntriesHash() => r'ae91bb24d5b10aa9448b4d1ecfd2b11bb688af8f';
