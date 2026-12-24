import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/format/turkish_case.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';

import '../../support/harness.dart';

/// A screen with no live queries (a placeholder): the place a test stands on
/// while it seeds data.
const neutralLocation = '/dev/gallery';

/// The running app for a projects test: the router, the provider container
/// and helpers that talk to the database in real async time.
class ProjectsApp {
  const new _(this.tester, this.harness, this.container, this.router);

  final WidgetTester tester;
  final AppHarness harness;
  final ProviderContainer container;
  final GoRouter router;

  ProjectRepository get repo => container.read(projectRepositoryProvider);

  /// Starts the app on a phone-sized surface at [location] with [seed]
  /// projects already stored.
  static Future<ProjectsApp> launch(
    WidgetTester tester, {
    String location = '/projects',
    Future<void> Function(ProjectRepository repo)? seed,
    Size size = const Size(400, 800),
    String theme = 'sade',
    bool dark = false,
    double textScale = 1,
    List<Override> extraOverrides = const [],
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final harness = AppHarness(tester);
    // Store theme and mode like a real start-up would find them.
    final store = SettingsStore(harness.db, harness.clock, harness.logger);
    await tester.runAsync(() async {
      await store.write(AppSettings.theme, theme);
      await store.write(AppSettings.themeMode, dark ? 'dark' : 'light');
    });
    final stored = await tester.runAsync(store.loadRaw);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...harness.overrides(initialSettings: stored),
          ...extraOverrides,
          // Start on a screen without live queries: data is seeded in real
          // async time, which would wait forever on the queries of an open
          // tab page (Bugün, Projeler, ...). The test then goes to
          // [location].
          appRouterProvider.overrideWith((ref) {
            final router = buildRouter(
              initialLocation: neutralLocation,
              logger: ref.watch(appLoggerProvider),
            );
            ref.onDispose(router.dispose);
            return router;
          }),
        ],
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final app = ProjectsApp._(
      tester,
      harness,
      container,
      container.read(appRouterProvider),
    );
    if (seed != null) await app.run(() => seed(app.repo));
    app.router.go(location);
    await tester.pumpAndSettle();
    return app;
  }

  /// Runs [action] with real async time (database work), then lets the
  /// widgets catch up.
  Future<T> run<T>(Future<T> Function() action) async {
    final result = (await tester.runAsync(action)) as T;
    await tester.pumpAndSettle();
    return result;
  }

  String get location =>
      router.routerDelegate.currentConfiguration.uri.toString();

  Future<List<Project>> all() async => (await tester.runAsync(repo.getAll))!;

  /// A project named [name], found among the live ones.
  Future<Project> byName(String name) async =>
      (await all()).firstWhere((p) => p.name == name);
}

/// Finds a section header whatever its letter case (Sade shows upper case).
Finder sectionHeader(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      widget.data != null &&
      lowerTr(widget.data!) == lowerTr(label),
  description: 'section header "$label"',
);

/// Finds a widget by its spoken label (no semantics tree needed).
Finder bySpokenLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
  description: 'spoken label "$label"',
);

/// The seeds most tests share: one project per group.
Future<void> seedAllGroups(ProjectRepository repo) async {
  await repo.create(name: 'Tez', deadline: LogicalDate(2026, 12, 15));
  final bekleyen = await repo.create(name: 'Bekleyen');
  await repo.setStatus(bekleyen.id, ProjectStatus.onHold);
  final birGun = await repo.create(name: 'Bir gün işi');
  await repo.setStatus(birGun.id, ProjectStatus.someday);
  await repo.create(name: 'Hobi', type: ProjectType.pool);
  final eski = await repo.create(name: 'Eski');
  await repo.setStatus(eski.id, ProjectStatus.archived);
}

/// Scrolls to [title] and taps it: opens a part ("Ayrıntılar",
/// "Gelişmiş") of the edit page.
Future<void> unfold(WidgetTester tester, String title) async {
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}
