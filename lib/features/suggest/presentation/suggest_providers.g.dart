// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suggest_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(snoozeRepository)
final snoozeRepositoryProvider = SnoozeRepositoryProvider._();

final class SnoozeRepositoryProvider
    extends
        $FunctionalProvider<
          SnoozeRepository,
          SnoozeRepository,
          SnoozeRepository
        >
    with $Provider<SnoozeRepository> {
  SnoozeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'snoozeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$snoozeRepositoryHash();

  @$internal
  @override
  $ProviderElement<SnoozeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SnoozeRepository create(Ref ref) {
    return snoozeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SnoozeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SnoozeRepository>(value),
    );
  }
}

String _$snoozeRepositoryHash() => r'e1aff66c0c06db4708072616f7e9c25c04e8dcc0';

/// What was left out of today's suggestions.

@ProviderFor(todaySnoozes)
final todaySnoozesProvider = TodaySnoozesProvider._();

/// What was left out of today's suggestions.

final class TodaySnoozesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  /// What was left out of today's suggestions.
  TodaySnoozesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todaySnoozesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todaySnoozesHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return todaySnoozes(ref);
  }
}

String _$todaySnoozesHash() => r'59719a4a69db330d12601b76be2da6ee03ab190a';

/// The ranked suggestions for [available] minutes and an optional [energy]
/// (0 low, 1 medium, 2 high), over today's open items (ENGINES §10).

@ProviderFor(suggestions)
final suggestionsProvider = SuggestionsFamily._();

/// The ranked suggestions for [available] minutes and an optional [energy]
/// (0 low, 1 medium, 2 high), over today's open items (ENGINES §10).

final class SuggestionsProvider
    extends $FunctionalProvider<SuggestResult, SuggestResult, SuggestResult>
    with $Provider<SuggestResult> {
  /// The ranked suggestions for [available] minutes and an optional [energy]
  /// (0 low, 1 medium, 2 high), over today's open items (ENGINES §10).
  SuggestionsProvider._({
    required SuggestionsFamily super.from,
    required (int, int, int?) super.argument,
  }) : super(
         retry: null,
         name: r'suggestionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$suggestionsHash();

  @override
  String toString() {
    return r'suggestionsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<SuggestResult> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SuggestResult create(Ref ref) {
    final argument = this.argument as (int, int, int?);
    return suggestions(ref, argument.$1, argument.$2, argument.$3);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SuggestResult value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SuggestResult>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SuggestionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$suggestionsHash() => r'afb2f9feb7bd0b630a6de575ce5cbe340dba4c13';

/// The ranked suggestions for [available] minutes and an optional [energy]
/// (0 low, 1 medium, 2 high), over today's open items (ENGINES §10).

final class SuggestionsFamily extends $Family
    with $FunctionalFamilyOverride<SuggestResult, (int, int, int?)> {
  SuggestionsFamily._()
    : super(
        retry: null,
        name: r'suggestionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The ranked suggestions for [available] minutes and an optional [energy]
  /// (0 low, 1 medium, 2 high), over today's open items (ENGINES §10).

  SuggestionsProvider call(int deviceBit, int available, int? energy) =>
      SuggestionsProvider._(
        argument: (deviceBit, available, energy),
        from: this,
      );

  @override
  String toString() => r'suggestionsProvider';
}
