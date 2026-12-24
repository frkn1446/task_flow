import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/gamification/gamification.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/features/gamification/data/gamification_repository.dart';
import 'package:task_flow/features/gamification/presentation/gamification_providers.dart';
import 'package:task_flow/features/settings/presentation/advanced_settings_screen.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';

import '../../support/harness.dart';

/// DNT-33: the app starts a reconciliation from several listeners (the
/// entitled points, the badge facts, the level), so two can run at once.
/// Found by the Patrol durability test: the points ledger grew from 6 to 12
/// lines while only settings changed.
void main() {
  late AppHarness h;
  late GamificationRepository repo;
  final day = LogicalDate(2026, 12, 1);
  const entitled = [
    LedgerLine(reason: 'task_done', refType: 'task', refId: 't1', points: 16),
    LedgerLine(
      reason: 'routine_done',
      refType: 'routine',
      refId: 'r1:2026-12-01',
      points: 5,
    ),
  ];
  const facts = BadgeFacts(completedTasks: 100);

  setUp(() {
    h = AppHarness();
    repo = GamificationRepository(
      h.db,
      h.clock,
      UuidV7Generator(h.clock),
      () async => 'device-1',
    );
  });

  Future<Set<String>> reconcile() => reconcileGame(
    repo: repo,
    level: GamificationLevel.light,
    today: day,
    entitled: entitled,
    facts: facts,
  );

  Future<int> rows(String table) async =>
      (await h.db
              .customSelect(
                'SELECT COUNT(*) AS n FROM "$table" '
                'WHERE deleted_at IS NULL',
              )
              .getSingle())
          .read<int>('n');

  test('two reconciliations at once write every line and badge once', () async {
    final fresh = await Future.wait([reconcile(), reconcile(), reconcile()]);
    expect(await rows('points_ledger'), 2);
    expect(balance(await repo.ledger()), 21);
    expect(await rows('badges'), 1);
    // The new badge is announced by one run only.
    expect(fresh.expand((f) => f).toList(), [BadgeCode.tasks100.code]);
  });

  test('a ledger that already holds the same line twice is repaired', () async {
    await repo.apply(date: day, add: [entitled.first], revoke: const []);
    await repo.apply(date: day, add: [entitled.first], revoke: const []);
    expect(await rows('points_ledger'), 2);
    await reconcile();
    expect(await rows('points_ledger'), 2); // one task line, one routine line
    expect(balance(await repo.ledger()), 21);
  });

  testWidgets(
    'starting the app takes back nothing while the data is still loading',
    (tester) async {
      final app = AppHarness(tester);
      final ledger = GamificationRepository(
        app.db,
        app.clock,
        UuidV7Generator(app.clock),
        () async => 'device-1',
      );
      await tester.runAsync(() async {
        final tasks = TaskRepository(
          app.db,
          app.clock,
          UuidV7Generator(app.clock),
          () async => 'device-1',
        );
        final t = await tasks.create(title: 'Bitti', estimateMin: 30);
        await tasks.complete(t.id);
        await ledger.apply(
          date: day,
          add: [
            LedgerLine(
              reason: 'task_done',
              refType: 'task',
              refId: t.id,
              points: taskPoints(30),
            ),
          ],
          revoke: const [],
        );
      });

      for (var start = 0; start < 2; start++) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              ...app.overrides(),
              gameSyncEnabledProvider.overrideWithValue(true),
              appRouterProvider.overrideWith((ref) {
                final router = buildRouter(
                  initialLocation: galleryLocation,
                  logger: ref.watch(appLoggerProvider),
                );
                ref.onDispose(router.dispose);
                return router;
              }),
            ],
            child: const TaskFlowApp(),
          ),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      }
      final all = (await tester.runAsync(
        () => app.db.customSelect('SELECT deleted_at FROM points_ledger').get(),
      ))!;
      expect(all, hasLength(1), reason: 'no line taken back and written again');
      expect(all.single.read<int?>('deleted_at'), isNull);
    },
  );
}
