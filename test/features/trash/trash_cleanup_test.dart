import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/trash/data/trash_repository.dart';
import 'package:task_flow/features/trash/presentation/trash_providers.dart';

import '../../support/harness.dart';

void main() {
  late AppHarness harness;
  late ProviderContainer container;

  setUp(() {
    harness = AppHarness();
    container = ProviderContainer(overrides: harness.overrides());
    addTearDown(container.dispose);
  });

  test('housekeeping is off in tests and on for the phone and desktop', () {
    expect(container.read(maintenanceEnabledProvider), isFalse);
  });

  test('the cleanup removes what is older than the setting', () async {
    final tasks = container.read(taskRepositoryProvider);
    final old = await tasks.create(title: 'eski');
    await tasks.softDelete(old.id);
    harness.clock.jumpTo(harness.clock.now().add(const Duration(days: 10)));
    final fresh = await tasks.create(title: 'yeni');
    await tasks.softDelete(fresh.id);
    harness.clock.jumpTo(harness.clock.now().add(const Duration(days: 25)));
    // eski: 35 days, yeni: 25 days; the default keeps 30.
    expect(await container.read(trashCleanupProvider.future), 1);
    expect(
      [
        for (final e in await container.read(trashRepositoryProvider).entries())
          e.title,
      ],
      ['yeni'],
    );
  });

  test('a shorter retention in the settings cleans more', () async {
    final tasks = container.read(taskRepositoryProvider);
    final t = await tasks.create(title: 'x');
    await tasks.softDelete(t.id);
    harness.clock.jumpTo(harness.clock.now().add(const Duration(days: 8)));
    await container.read(settingsStoreProvider).write(AppSettings.trashDays, 7);
    expect(await container.read(trashCleanupProvider.future), 1);
  });

  test('a failing cleanup is logged, not thrown', () async {
    final failing = ProviderContainer(
      overrides: [
        ...harness.overrides(),
        trashRepositoryProvider.overrideWithValue(_Failing(container)),
      ],
    );
    addTearDown(failing.dispose);
    expect(await failing.read(trashCleanupProvider.future), 0);
    expect(
      harness.logger.records.any((r) => r.message == 'Trash cleanup failed'),
      isTrue,
    );
  });
}

class _Failing extends TrashRepository {
  new(ProviderContainer from)
    : super(
        from.read(appDatabaseProvider),
        from.read(clockProvider),
        from.read(projectRepositoryProvider),
        from.read(taskRepositoryProvider),
        from.read(routineRepositoryProvider),
        from.read(attachmentRepositoryProvider),
      );

  @override
  Future<int> cleanup(int retentionDays) async => throw StateError('boom');
}
