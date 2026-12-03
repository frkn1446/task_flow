// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(searchRepository)
final searchRepositoryProvider = SearchRepositoryProvider._();

final class SearchRepositoryProvider
    extends
        $FunctionalProvider<
          SearchRepository,
          SearchRepository,
          SearchRepository
        >
    with $Provider<SearchRepository> {
  SearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchRepositoryHash();

  @$internal
  @override
  $ProviderElement<SearchRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SearchRepository create(Ref ref) {
    return searchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchRepository>(value),
    );
  }
}

String _$searchRepositoryHash() => r'00f5f62f8fccbbeee879458959e72fe003e8a78d';

/// Everything searchable, live.

@ProviderFor(searchItemList)
final searchItemListProvider = SearchItemListProvider._();

/// Everything searchable, live.

final class SearchItemListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SearchItem>>,
          List<SearchItem>,
          Stream<List<SearchItem>>
        >
    with $FutureModifier<List<SearchItem>>, $StreamProvider<List<SearchItem>> {
  /// Everything searchable, live.
  SearchItemListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchItemListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchItemListHash();

  @$internal
  @override
  $StreamProviderElement<List<SearchItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SearchItem>> create(Ref ref) {
    return searchItemList(ref);
  }
}

String _$searchItemListHash() => r'91069ef96c649c5bf108634fcb81acb1fb8eb909';

/// The hits for [text] under [filters] on today's date.

@ProviderFor(searchHits)
final searchHitsProvider = SearchHitsFamily._();

/// The hits for [text] under [filters] on today's date.

final class SearchHitsProvider
    extends
        $FunctionalProvider<List<SearchHit>, List<SearchHit>, List<SearchHit>>
    with $Provider<List<SearchHit>> {
  /// The hits for [text] under [filters] on today's date.
  SearchHitsProvider._({
    required SearchHitsFamily super.from,
    required (String, SearchFilters) super.argument,
  }) : super(
         retry: null,
         name: r'searchHitsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$searchHitsHash();

  @override
  String toString() {
    return r'searchHitsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<List<SearchHit>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<SearchHit> create(Ref ref) {
    final argument = this.argument as (String, SearchFilters);
    return searchHits(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<SearchHit> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<SearchHit>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SearchHitsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchHitsHash() => r'5f84014792e2f75e9050f083f5617bcfe5e4856a';

/// The hits for [text] under [filters] on today's date.

final class SearchHitsFamily extends $Family
    with $FunctionalFamilyOverride<List<SearchHit>, (String, SearchFilters)> {
  SearchHitsFamily._()
    : super(
        retry: null,
        name: r'searchHitsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The hits for [text] under [filters] on today's date.

  SearchHitsProvider call(String text, SearchFilters filters) =>
      SearchHitsProvider._(argument: (text, filters), from: this);

  @override
  String toString() => r'searchHitsProvider';
}
