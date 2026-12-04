import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/gamification/gamification.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/widgets/confetti.dart';
import 'package:task_flow/features/gamification/data/gamification_repository.dart';
import 'package:task_flow/features/gamification/presentation/gamification_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../../support/harness.dart';
import '../today/today_support.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Runs [f] in the test's own zone and pumps until it is through (a write
/// in `runAsync` hangs while a screen with live queries is open).
Future<T> zone<T>(WidgetTester tester, Future<T> Function() f) async {
  T? result;
  var done = false;
  unawaited(
    f().then((v) {
      result = v;
      done = true;
    }),
  );
  for (var i = 0; i < 40 && !done; i++) {
    await _settle(tester);
  }
  expect(done, isTrue, reason: 'the call did not finish');
  return result as T;
}

void main() {
  GamificationRepository repoOf(AppHarness h) => GamificationRepository(
    h.db,
    h.clock,
    UuidV7Generator(h.clock),
    () async => 'd',
  );

  test('ledger: apply adds, revoke takes back, balance follows', () async {
    final h = AppHarness();
    final repo = repoOf(h);
    const a = LedgerLine(
      reason: 'task_done',
      refType: 'task',
      refId: '1',
      points: 12,
    );
    const b = LedgerLine(
      reason: 'routine_done',
      refType: 'routine',
      refId: 'r:d',
      points: 5,
    );
    await repo.apply(date: testDay, add: [a, b], revoke: const []);
    expect(balance(await repo.ledger()), 17);
    await repo.apply(date: testDay, add: const [], revoke: [a.key]);
    expect(balance(await repo.ledger()), 5);
    expect((await repo.watchLedger().first).length, 1);
    await repo.apply(date: testDay, add: const [], revoke: const []);
  });

  test('rewards: add, validate, buy with points, remove', () async {
    final h = AppHarness();
    final repo = repoOf(h);
    final r = await repo.addReward(title: ' Film ', cost: 30, emoji: ' ');
    expect(r.title, 'Film');
    expect(r.emoji, ' ');
    await expectLater(repo.addReward(title: ' ', cost: 5), throwsArgumentError);
    await expectLater(repo.addReward(title: 'x', cost: 0), throwsArgumentError);
    expect(await repo.redeem(r, testDay), isFalse);
    await repo.apply(
      date: testDay,
      add: const [
        LedgerLine(
          reason: 'task_done',
          refType: 'task',
          refId: '1',
          points: 40,
        ),
      ],
      revoke: const [],
    );
    expect(await repo.redeem(r, testDay), isTrue);
    expect(balance(await repo.ledger()), 10);
    expect((await repo.watchRewards().first).single.title, 'Film');
    await repo.removeReward(r.id);
    expect(await repo.rewards(), isEmpty);
  });

  test('badges are granted once', () async {
    final h = AppHarness();
    final repo = repoOf(h);
    expect(await repo.grant({BadgeCode.streak7}), {'streak_7'});
    expect(await repo.grant({BadgeCode.streak7, BadgeCode.tasks100}), {
      'tasks_100',
    });
    expect(await repo.badges(), {'streak_7', 'tasks_100'});
    expect((await repo.watchBadges().first).length, 2);
  });

  group('reconcile with the data (ROADMAP 3.5.1)', () {
    testWidgets(
      'done tasks and routines earn points; undoing takes them back',
      (tester) async {
        final app = await TodayApp.open(
          tester,
          seed: (a) async {
            final t = await a.tasks.create(title: 'Bir', estimateMin: 30);
            await a.tasks.complete(t.id);
            final r = await a.routines.create(
              title: 'Su',
              kind: RoutineKind.single,
              startDate: testDay.addDays(-5),
            );
            await a.logs.setOutcome(r.id, testDay, RoutineOutcome.done);
            final c = await a.routines.create(
              title: 'Vit',
              kind: RoutineKind.check,
              startDate: testDay.addDays(-5),
            );
            await a.logs.setOutcome(c.id, testDay, RoutineOutcome.done);
          },
        );
        final c = app.app.container..listen(entitledLedgerProvider, (_, _) {});
        await _settle(tester);
        await _settle(tester);
        final repo = c.read(gamificationRepositoryProvider);
        Future<void> run() =>
            repo.apply(date: testDay, add: const [], revoke: const []);
        await zone(tester, run);
        final fresh = await zone(
          tester,
          () => reconcileGame(
            repo: repo,
            level: GamificationLevel.light,
            today: testDay,
            entitled: c.read(entitledLedgerProvider),
            facts: c.read(badgeFactsProvider),
          ),
        );
        expect(fresh, isEmpty);
        // 10 + 30/5 = 16 for the task, 5 for the routine, 2 for the check.
        expect(balance(await zone(tester, repo.ledger)), 23);
        // Nothing changes on a second run.
        await zone(
          tester,
          () => reconcileGame(
            repo: repo,
            level: GamificationLevel.light,
            today: testDay,
            entitled: c.read(entitledLedgerProvider),
            facts: c.read(badgeFactsProvider),
          ),
        );
        expect(balance(await zone(tester, repo.ledger)), 23);
        // The task is reopened: its points go.
        final t = (await zone(tester, () => app.tasks.watchAll().first)).single;
        await zone(tester, () => app.tasks.reopen(t.id));
        await _settle(tester);
        await zone(
          tester,
          () => reconcileGame(
            repo: repo,
            level: GamificationLevel.light,
            today: testDay,
            entitled: c.read(entitledLedgerProvider),
            facts: c.read(badgeFactsProvider),
          ),
        );
        expect(balance(await zone(tester, repo.ledger)), 7);
      },
    );

    testWidgets('level off does nothing', (tester) async {
      final app = await TodayApp.open(tester);
      final repo = app.app.container.read(gamificationRepositoryProvider);
      final fresh = await zone(
        tester,
        () => reconcileGame(
          repo: repo,
          level: GamificationLevel.off,
          today: testDay,
          entitled: const [
            LedgerLine(
              reason: 'task_done',
              refType: 'task',
              refId: '1',
              points: 10,
            ),
          ],
          facts: const BadgeFacts(bestStreak: 9),
        ),
      );
      expect(fresh, isEmpty);
      expect(await zone(tester, repo.ledger), isEmpty);
      expect(await zone(tester, repo.badges), isEmpty);
    });
  });

  group('achievements screen (ROADMAP 3.5.3–3.5.5)', () {
    Future<TodayApp> open(WidgetTester tester, String level) => TodayApp.open(
      tester,
      location: '/achievements',
      seed: (a) async {
        await a.app.container
            .read(settingsStoreProvider)
            .write(AppSettings.gamificationLevel, level);
      },
    );

    testWidgets('light: badges only', (tester) async {
      await open(tester, 'light');
      await _settle(tester);
      expect(find.byKey(const ValueKey('badge-streak_7')), findsOneWidget);
      expect(find.byKey(const ValueKey('achievements-level')), findsNothing);
      expect(find.byKey(const ValueKey('achievements-points')), findsNothing);
      expect(find.text('Henüz kazanılmadı'), findsWidgets);
    });

    testWidgets('medium: level and XP bar', (tester) async {
      await open(tester, 'medium');
      await _settle(tester);
      expect(find.text('Seviye 0'), findsOneWidget);
      expect(find.text('0 / 50 XP'), findsOneWidget);
      expect(find.byKey(const ValueKey('achievements-points')), findsNothing);
    });

    testWidgets('heavy: points, add a reward, buy it', (tester) async {
      final app = await open(tester, 'heavy');
      await _settle(tester);
      final repo = app.app.container.read(gamificationRepositoryProvider);
      await zone(
        tester,
        () => repo.apply(
          date: testDay,
          add: const [
            LedgerLine(
              reason: 'task_done',
              refType: 'task',
              refId: '1',
              points: 60,
            ),
          ],
          revoke: const [],
        ),
      );
      await _settle(tester);
      expect(find.text('60 puan'), findsOneWidget);
      await tester.tap(find.text('Ödül ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'Film');
      await tester.enterText(find.byType(EditableText).last, '50');
      await tester.tap(find.text('Ödül ekle').last);
      await _settle(tester);
      await _settle(tester);
      expect(find.text('Film'), findsWidgets);
      await tester.tap(find.text('Al (50)'));
      await _settle(tester);
      await _settle(tester);
      expect(find.text('10 puan'), findsOneWidget);
    });

    testWidgets('off says how to turn it on', (tester) async {
      await open(tester, 'off');
      await _settle(tester);
      expect(find.byKey(const ValueKey('achievements-off')), findsOneWidget);
    });
  });

  group('confetti (ROADMAP 3.5.6)', () {
    testWidgets('finishing the last task of a project throws confetti', (
      tester,
    ) async {
      late String taskId;
      final app = await TodayApp.open(
        tester,
        seed: (a) async {
          final p = await a.project('Bitecek');
          taskId = (await a.tasks.create(title: 'Son', projectId: p.id)).id;
        },
      );
      final l10n = lookupAppLocalizations(const Locale('tr'));
      final task = (await zone(tester, () => app.tasks.get(taskId)))!;
      unawaited(
        app.app.container.read(taskActionsProvider).complete(task, l10n),
      );
      await _settle(tester);
      expect(find.byKey(const ValueKey('confetti')), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byKey(const ValueKey('confetti')), findsNothing);
    });

    testWidgets('the setting turns it off; a plain task throws none', (
      tester,
    ) async {
      late String taskId;
      final app = await TodayApp.open(
        tester,
        seed: (a) async {
          final p = await a.project('Bitecek');
          taskId = (await a.tasks.create(title: 'Son', projectId: p.id)).id;
          await a.app.container
              .read(settingsStoreProvider)
              .write(AppSettings.confetti, false);
        },
      );
      final l10n = lookupAppLocalizations(const Locale('tr'));
      final task = (await zone(tester, () => app.tasks.get(taskId)))!;
      unawaited(
        app.app.container.read(taskActionsProvider).complete(task, l10n),
      );
      await _settle(tester);
      expect(find.byKey(const ValueKey('confetti')), findsNothing);
    });

    testWidgets('reduced motion: no confetti at all', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: WidgetsApp(
            color: const Color(0xFF000000),
            builder: (context, _) => Builder(
              builder: (context) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => showConfetti(context),
                );
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('confetti')), findsNothing);
    });

    testWidgets('showConfetti paints and removes itself', (tester) async {
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => const SizedBox(),
          onGenerateRoute: (settings) => PageRouteBuilder<void>(
            settings: settings,
            pageBuilder: (context, _, _) => Builder(
              builder: (context) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => showConfetti(context),
                );
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
