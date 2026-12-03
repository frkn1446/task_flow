import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/logbook/data/logbook_repository.dart';

part 'logbook_providers.g.dart';

@Riverpod(keepAlive: true)
LogbookRepository logbookRepository(Ref ref) =>
    LogbookRepository(ref.watch(appDatabaseProvider));

/// Finished tasks and routines, newest first, live.
@riverpod
Stream<List<LogbookEntry>> logbookEntries(Ref ref) => ref
    .watch(logbookRepositoryProvider)
    .watch(dayStartMinutes: ref.watch(settingProvider(AppSettings.dayStart)));
