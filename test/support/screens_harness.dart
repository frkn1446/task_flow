import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_repository.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_store.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/tag_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import 'attachment_fakes.dart';

/// The data of the screens in a screenshot: one project with tasks in every
/// state, and one task with many fields filled in.
class SampleData {
  const new({
    required this.project,
    required this.tasks,
    required this.detailTask,
  });

  final Project project;
  final List<Task> tasks;

  /// The task whose page is shown.
  final Task detailTask;
}

/// Fills [db] with the sample project "Tez" (sequential, a deadline), tasks in
/// every state and a task page with its fields.
///
/// The writes need real async time, so this must run before any widget with
/// live queries exists (see `TasksApp.open`).
Future<SampleData> seedSample(AppDatabase db, Clock clock) async {
  final ids = UuidV7Generator(clock);
  Future<String> device() async => 'device-1';
  final projects = ProjectRepository(db, clock, ids, device);
  final tasks = TaskRepository(db, clock, ids, device);
  final checklist = ChecklistRepository(db, clock, ids, device);
  final tags = TagRepository(db, clock, ids, device);

  final project = await projects.create(
    name: 'Tez',
    color: 1,
    deadline: LogicalDateSample.deadline,
  );
  await projects.create(name: 'Spor programı', color: 4);
  final hobby = await projects.create(name: 'Hobi', type: ProjectType.pool);
  await tasks.create(title: 'Gitar çal', projectId: hobby.id);

  const titles = [
    'Kaynakları tara',
    'Taslağı yaz',
    'Kaynakçayı düzenle',
    'Danışmana gönder',
    'Son okuma',
    'Savunma sunumu',
    'Teşekkür yazısı',
  ];
  final created = [
    for (final title in titles)
      await tasks.create(title: title, projectId: project.id),
  ];
  Future<void> edit(int i, Task Function(Task t) change) =>
      tasks.update(change(created[i]));
  await edit(1, (t) => t.copyWith(estimateMin: 45, priority: 1));
  await edit(2, (t) => t.copyWith(estimateMin: 20));
  await edit(5, (t) => t.copyWith(estimateMin: 60, priority: 2));
  await tasks.complete(created[0].id);
  await tasks.setWaiting(created[3].id, waiting: true);

  // The page of the second task: many fields at once.
  final detail = created[1];
  await edit(
    1,
    (t) => t.copyWith(
      notes: 'Giriş ve yöntem bölümleri.\nKaynak: https://ornek.org/rehber',
      deadline: LogicalDateSample.deadline,
      plannedDate: LogicalDateSample.planned,
      energy: TaskEnergy.high,
      contextMask: TaskContext.toMask({TaskContext.computer, TaskContext.home}),
    ),
  );
  await checklist.add(detail.id, 'Giriş bölümünü bitir');
  final second = await checklist.add(detail.id, 'Yöntem bölümünü yaz');
  await checklist.add(detail.id, 'Şekilleri ekle');
  await checklist.setDone(second.id, done: true);
  final tag = await tags.getOrCreate('okul');
  await tags.getOrCreate('yazı');
  await tags.setTaskTags(detail.id, {tag.id});

  return SampleData(
    project: project,
    tasks: [for (final t in created) (await tasks.get(t.id))!],
    detailTask: (await tasks.get(detail.id))!,
  );
}

/// Dates used by the sample data (logical days around the fixed clock,
/// 2026-12-01).
abstract final class LogicalDateSample {
  static final deadline = LogicalDate(2026, 12, 20);
  static final planned = LogicalDate(2026, 12, 3);
}

/// The boundary around everything [pumpScreens] draws, for goldens.
final GlobalKey screensKey = GlobalKey(debugLabel: 'screens');

/// One screen of a screenshot: which theme and brightness, which location.
class ScreenSpec {
  const new({required this.dark, required this.location});

  final bool dark;

  /// Builds the location from the sample data.
  final String Function(SampleData data) location;
}

/// Renders every [specs] cell as a full app of [cellSize] — each with its
/// own database holding the sample data, [theme] and the brightness — laid
/// out as a grid of [columns], and returns the cells' sample data.
///
/// This is how the overview images of `docs/screenshots` are drawn: light
/// and dark side by side.
Future<void> pumpScreens(
  WidgetTester tester, {
  required String theme,
  required List<ScreenSpec> specs,
  required int columns,
  Size cellSize = const Size(400, 760),
  double textScale = 1,

  /// Adds attachments (files under the given documents folder) to the
  /// sample data of every cell.
  Future<void> Function(AttachmentRepository attachments, SampleData data)?
  withAttachments,

  /// More data for every cell, written right after the sample data.
  Future<void> Function(AppDatabase db, Clock clock)? extraSeed,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final rows = (specs.length / columns).ceil();
  tester.view
    ..physicalSize = Size(cellSize.width * columns, cellSize.height * rows)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final clock = FixedClock(DateTime(2026, 12, 1, 9, 30));
  final databases = <AppDatabase>[];
  final datas = <SampleData>[];
  final scopes = <Widget>[];
  for (final spec in specs) {
    final db = AppDatabase(NativeDatabase.memory());
    databases.add(db);
    final stored = <String, String>{
      AppSettings.theme.key: jsonEncode(theme),
      AppSettings.themeMode.key: jsonEncode(spec.dark ? 'dark' : 'light'),
    };
    final data = (await tester.runAsync(() => seedSample(db, clock)))!;
    if (extraSeed != null) await tester.runAsync(() => extraSeed(db, clock));
    final root = Directory.systemTemp.createTempSync('task_flow_shot_');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    if (withAttachments != null) {
      await tester.runAsync(
        () => withAttachments(
          AttachmentRepository(
            db,
            clock,
            UuidV7Generator(clock),
            () async => 'device-1',
            AttachmentStore(() async => root),
            FakeImageShrinker(),
            MemoryLogger(),
            () => false,
          ),
          data,
        ),
      );
    }
    await tester.runAsync(() async {
      final store = SettingsStore(db, clock, MemoryLogger());
      await store.write(AppSettings.theme, theme);
      await store.write(AppSettings.themeMode, spec.dark ? 'dark' : 'light');
    });
    datas.add(data);
    scopes.add(
      SizedBox(
        width: cellSize.width,
        height: cellSize.height,
        child: MediaQuery(
          data: MediaQueryData(
            size: cellSize,
            textScaler: TextScaler.linear(textScale),
          ),
          child: ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(clock),
              appLoggerProvider.overrideWithValue(MemoryLogger()),
              initialSettingsProvider.overrideWithValue(stored),
              // The timer display reads this instant; it does not tick here,
              // so a screenshot never waits for the next second.
              timerNowProvider.overrideWith(
                (ref) =>
                    Stream.value(clock.now().toUtc().millisecondsSinceEpoch),
              ),
              attachmentsRootProvider.overrideWithValue(() async => root),
            ],
            child: const TaskFlowApp(),
          ),
        ),
      ),
    );
  }
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
    await tester.runAsync(() async {
      for (final db in databases) {
        await db.close();
      }
    });
  });

  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: screensKey,
        child: Column(
          children: [
            for (var r = 0; r < rows; r++)
              Row(
                children: [
                  for (var c = 0; c < columns; c++)
                    if (r * columns + c < scopes.length)
                      scopes[r * columns + c],
                ],
              ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final containers = [
    for (final element in find.byType(TaskFlowApp).evaluate())
      ProviderScope.containerOf(element),
  ];
  for (final (i, container) in containers.indexed) {
    container.read(appRouterProvider).go(specs[i].location(datas[i]));
  }
  await tester.pumpAndSettle();
}
