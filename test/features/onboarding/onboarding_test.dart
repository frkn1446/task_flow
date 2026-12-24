import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_providers.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../../support/fake_timer_port.dart';
import '../projects/projects_support.dart' show neutralLocation;
import '../today/today_support.dart';

void main() {
  group('sample data (ROADMAP 1.10.2)', () {
    testWidgets('add creates the set, remove deletes exactly it', (
      tester,
    ) async {
      final app = await TodayApp.open(tester, location: neutralLocation);
      final c = app.app.container;
      final service = c.read(sampleDataServiceProvider);
      await tester.runAsync(() async {
        final mine = await c
            .read(taskRepositoryProvider)
            .create(title: 'Benim işim');
        expect(await service.exists(), isFalse);
        await service.add();
        expect(await service.exists(), isTrue);
        await service.add(); // twice changes nothing
        final projects = await c.read(projectRepositoryProvider).getAll();
        expect(projects, hasLength(2));
        expect(projects.map((p) => p.type.storageName).toSet(), {
          'sequential',
          'parallel',
        });
        final routines = await c.read(routineRepositoryProvider).getAll();
        expect(routines.map((r) => r.kind.storageName).toSet(), {
          'single',
          'check',
          'workout',
        });
        final inbox = (await c.read(taskRepositoryProvider).watchInbox().first)
            .map((t) => t.title);
        expect(inbox, containsAll(['Benim işim', 'Fatura öde']));

        await service.remove();
        expect(await service.exists(), isFalse);
        expect(await c.read(projectRepositoryProvider).getAll(), isEmpty);
        expect(await c.read(routineRepositoryProvider).getAll(), isEmpty);
        final left = (await c.read(taskRepositoryProvider).watchInbox().first)
            .map((t) => t.id);
        expect(left, [mine.id]);
        expect(await c.read(taskRepositoryProvider).getDeleted(), isEmpty);
      });
    });
  });

  testWidgets('at night the sample routines start on the shown day', (
    tester,
  ) async {
    final app = await TodayApp.open(tester, location: neutralLocation);
    final c = app.app.container;
    // 01:30 on the 2nd is still the logical day of the 1st.
    (c.read(clockProvider) as FixedClock).jumpTo(DateTime(2026, 12, 2, 1, 30));
    c.invalidate(todayProvider);
    await tester.runAsync(() async {
      await c.read(sampleDataServiceProvider).add();
      final routines = await c.read(routineRepositoryProvider).getAll();
      expect(routines.map((r) => r.schedule.startDate).toSet(), {testDay});
    });
  });

  group('introduction (ROADMAP 1.10.1)', () {
    testWidgets('three screens, then start with sample data', (tester) async {
      final app = await TodayApp.open(tester, location: '/onboarding');
      expect(find.text('Her gün ne yapacağını bil'), findsOneWidget);
      await tester.tap(find.text('İleri'));
      await tester.pumpAndSettle();
      expect(find.text('Boş anında «şimdi şunu yap»'), findsOneWidget);
      await tester.tap(find.text('İleri'));
      await tester.pumpAndSettle();
      expect(find.text('Her şey bu telefonda'), findsOneWidget);
      await tester.tap(find.text('Örnek verilerle başla'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/today');
      expect(find.text('Örnek: Su iç'), findsOneWidget);
      final done = await tester.runAsync(
        () => app.app.container
            .read(appMetaStoreProvider)
            .get(AppMetaKeys.onboardingDone),
      );
      expect(done, '1');
    });

    testWidgets('Atla jumps to the last screen; empty start adds nothing', (
      tester,
    ) async {
      final app = await TodayApp.open(tester, location: '/onboarding');
      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();
      expect(find.text('Her şey bu telefonda'), findsOneWidget);
      await tester.tap(find.text('Boş başla'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/today');
      expect(find.text('Bugün için plan boş'), findsOneWidget);
    });

    testWidgets('Ayarlar offers the one-button removal', (tester) async {
      final app = await TodayApp.open(
        tester,
        location: '/settings/advanced',
        size: const Size(400, 7000),
        seed: (a) => a.app.container.read(sampleDataServiceProvider).add(),
      );
      expect(find.text('Örnek verileri sil'), findsOneWidget);
      // The search finds the row too, on its own.
      await tester.enterText(find.byType(EditableText).first, 'örnek veri');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Örnek verileri sil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Örnek verileri sil').last);
      await tester.pumpAndSettle();
      expect(find.text('Örnek verileri sil'), findsNothing);
      expect(await app.app.run(() => app.app.repo.getAll()), isEmpty);
    });
  });

  group('Samsung battery guide (ROADMAP 1.10.3)', () {
    testWidgets('only opens the system screens', (tester) async {
      final port = FakeTimerNotificationPort();
      await TodayApp.open(
        tester,
        location: '/battery-guide',
        extraOverrides: [timerNotificationPortProvider.overrideWithValue(port)],
      );
      expect(find.textContaining('Kısıtlama yok'), findsOneWidget);
      await tester.tap(find.text('Uygulama bilgisini aç'));
      await tester.tap(find.text('Bildirim ayarlarını aç'));
      await tester.pump();
      expect(port.opened, [
        SystemSettingsPage.battery,
        SystemSettingsPage.notifications,
      ]);
    });

    testWidgets('Ayarlar → Samsung pil rehberi opens it', (tester) async {
      final app = await TodayApp.open(
        tester,
        location: '/settings/advanced',
        size: const Size(400, 7000),
      );
      await tester.tap(find.text('Samsung pil rehberi'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/battery-guide');
    });
  });
}
