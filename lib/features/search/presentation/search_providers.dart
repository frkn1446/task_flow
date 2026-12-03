import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/engines/search/search.dart';
import 'package:task_flow/features/search/data/search_repository.dart';

part 'search_providers.g.dart';

@Riverpod(keepAlive: true)
SearchRepository searchRepository(Ref ref) =>
    SearchRepository(ref.watch(appDatabaseProvider));

/// Everything searchable, live.
@riverpod
Stream<List<SearchItem>> searchItemList(Ref ref) =>
    ref.watch(searchRepositoryProvider).watch();

/// The hits for [text] under [filters] on today's date.
@riverpod
List<SearchHit> searchHits(Ref ref, String text, SearchFilters filters) {
  final items = ref.watch(searchItemListProvider).value ?? const [];
  return searchItems(
    items,
    text,
    filters: filters,
    today: ref.watch(todayProvider),
  );
}
