import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart' show Scrollable;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_picker.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';

import '../projects/projects_support.dart';
import 'tasks_support.dart';

/// Lets real file work (copy, hash) finish: file calls complete in real
/// time, their continuations run in the test's fake time, so the two take
/// turns until the flow is done.
Future<void> _io(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

void _removeDir(Directory dir) {
  try {
    dir.deleteSync(recursive: true);
  } on FileSystemException {
    // Windows may still hold a file the test left half-read; the OS cleans
    // the temp folder.
  }
}

PickedFile _file(Directory dir, String name, List<int> bytes) {
  final file = File('${dir.path}${Platform.pathSeparator}$name')
    ..writeAsBytesSync(bytes);
  return PickedFile(path: file.path, name: name);
}

Future<(TasksApp, Task, Directory)> _open(WidgetTester tester) async {
  final app = await TasksApp.open(
    tester,
    titles: const ['Kaynak tara'],
    openPage: false,
  );
  final task = (await app.all()).single;
  final dir = Directory.systemTemp.createTempSync('task_flow_pick_');
  addTearDown(() => _removeDir(dir));
  unawaited(app.app.router.push<void>(taskPage(task)));
  await tester.pumpAndSettle();
  await unfold(tester, 'Gelişmiş');
  return (app, task, dir);
}

AttachmentRepositoryHandle _repo(TasksApp app) =>
    AttachmentRepositoryHandle(app.container);

/// Short access to the attachment repository of a running app.
class AttachmentRepositoryHandle {
  const new(this.container);

  final ProviderContainer container;

  Future<List<Attachment>> of(WidgetTester tester, String taskId) async =>
      (await tester.runAsync(
        () => container
            .read(attachmentRepositoryProvider)
            .getFor(AttachmentOwnerType.task, taskId),
      ))!;
}

Future<void> _addVia(WidgetTester tester, String source) async {
  await tester.tap(find.text('Ek ekle'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(source));
  await _io(tester);
}

void main() {
  group('attachments on the task page (ROADMAP 1.3.2–1.3.4)', () {
    testWidgets('the "Ek" chip shows a card with the add button', (
      tester,
    ) async {
      await _open(tester);
      expect(find.text('Ek'), findsOneWidget); // the chip
      await tester.tap(find.text('Ek'));
      await tester.pumpAndSettle();
      expect(find.text('Ek ekle'), findsOneWidget);
      // Empty card: it can be hidden again.
      expect(bySpokenLabel('Ek alanını kaldır'), findsOneWidget);
      await tester.tap(bySpokenLabel('Ek alanını kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Ek ekle'), findsNothing);
    });

    testWidgets('the source sheet offers camera, gallery and file', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text('Ek'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ek ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Kamera'), findsOneWidget);
      expect(find.text('Galeri'), findsOneWidget);
      expect(find.text('Dosya seç'), findsOneWidget);
    });

    testWidgets('a file from the chooser becomes a tile on the task', (
      tester,
    ) async {
      final (app, task, dir) = await _open(tester);
      app.app.harness.picker.filesQueue.add([
        _file(dir, 'plan.pdf', [1, 2, 3]),
      ]);
      await tester.tap(find.text('Ek'));
      await tester.pumpAndSettle();
      await _addVia(tester, 'Dosya seç');

      expect(bySpokenLabel('Ek: plan.pdf'), findsOneWidget);
      expect(find.text('PDF'), findsOneWidget);
      final stored = await _repo(app).of(tester, task.id);
      expect(stored.single.fileName, 'plan.pdf');
      expect(stored.single.sizeBytes, 3);
      // With a file on it the card cannot be cleared away by accident.
      expect(bySpokenLabel('Ek alanını kaldır'), findsNothing);
    });

    testWidgets('camera and gallery photos are attached and shrunk', (
      tester,
    ) async {
      final (app, task, dir) = await _open(tester);
      final picker = app.app.harness.picker;
      picker.cameraQueue.add([
        _file(dir, 'cekim.jpg', List<int>.filled(50, 1)),
      ]);
      picker.galleryQueue.add([
        _file(dir, 'a.png', List<int>.filled(40, 2)),
        _file(dir, 'b.png', List<int>.filled(30, 3)),
      ]);
      await tester.tap(find.text('Ek'));
      await tester.pumpAndSettle();
      await _addVia(tester, 'Kamera');
      await _addVia(tester, 'Galeri');

      final stored = await _repo(app).of(tester, task.id);
      expect(
        [for (final a in stored) a.fileName],
        ['cekim.jpg', 'a.png', 'b.png'],
      );
      expect(stored.every((a) => a.kind == AttachmentKind.image), isTrue);
      expect(stored.every((a) => a.sizeBytes == 3), isTrue, reason: 'shrunk');
      expect(bySpokenLabel('Ek: cekim.jpg'), findsOneWidget);
    });

    testWidgets('a cancelled picker changes nothing', (tester) async {
      final (app, task, _) = await _open(tester);
      await tester.tap(find.text('Ek'));
      await tester.pumpAndSettle();
      await _addVia(tester, 'Galeri'); // nothing queued = cancelled
      expect(await _repo(app).of(tester, task.id), isEmpty);
      expect(find.text('Ek eklenemedi'), findsNothing);
    });

    testWidgets('a failing picker is logged and reported', (tester) async {
      final (app, _, _) = await _open(tester);
      app.app.harness.picker.failWith = Exception('camera busy');
      await tester.tap(find.text('Ek'));
      await tester.pumpAndSettle();
      await _addVia(tester, 'Kamera');
      expect(find.text('Ek eklenemedi'), findsOneWidget);
      expect(
        app.app.harness.logger.records.any((r) => r.tag == 'attachments'),
        isTrue,
      );
    });

    testWidgets('a task with attachments shows its card without the chip', (
      tester,
    ) async {
      final app = await TasksApp.open(
        tester,
        titles: const ['Kaynak tara'],
        openPage: false,
      );
      final task = (await app.all()).single;
      final dir = Directory.systemTemp.createTempSync('task_flow_pick_');
      addTearDown(() => _removeDir(dir));
      final file = _file(dir, 'not.txt', [1]);
      await app.app.run(
        () => app.container
            .read(attachmentRepositoryProvider)
            .add(
              ownerType: AttachmentOwnerType.task,
              ownerId: task.id,
              sourcePath: file.path,
              fileName: file.name,
            ),
      );
      unawaited(app.app.router.push<void>(taskPage(task)));
      await tester.pumpAndSettle();
      expect(find.text('Ek'), findsOneWidget); // the line of the closed part
      await unfold(tester, 'Gelişmiş');
      expect(bySpokenLabel('Ek: not.txt'), findsOneWidget);
      expect(find.text('Ek ekle'), findsOneWidget);
    });
  });

  group('the viewer (ROADMAP 1.3.3)', () {
    Future<(TasksApp, Attachment)> openViewer(
      WidgetTester tester, {
      String name = 'plan.pdf',
    }) async {
      final (app, task, dir) = await _open(tester);
      app.app.harness.picker.filesQueue.add([
        _file(dir, name, [1, 2, 3, 4]),
      ]);
      await tester.tap(find.text('Ek'));
      await tester.pumpAndSettle();
      await _addVia(tester, 'Dosya seç');
      final stored = (await _repo(app).of(tester, task.id)).single;
      await tester.tap(bySpokenLabel('Ek: $name'));
      await tester.pumpAndSettle();
      return (app, stored);
    }

    testWidgets('a tap opens the page of the file', (tester) async {
      await openViewer(tester);
      expect(find.text('plan.pdf'), findsWidgets);
      expect(find.text('4 B'), findsOneWidget);
      expect(find.text('Başka uygulamada aç'), findsOneWidget);
      expect(find.text('Eki sil'), findsOneWidget);
    });

    testWidgets('"Başka uygulamada aç" hands the file to another app', (
      tester,
    ) async {
      final (app, stored) = await openViewer(tester);
      await tester.tap(find.text('Başka uygulamada aç'));
      await tester.pumpAndSettle();
      final opener = app.app.harness.opener;
      expect(opener.openedFiles, hasLength(1));
      expect(opener.openedFiles.single.$1, endsWith('${stored.id}.pdf'));
      expect(opener.openedFiles.single.$2, 'application/pdf');
      expect(find.text('Bu dosyayı açabilecek bir uygulama yok'), findsNothing);
    });

    testWidgets('no app to open it says so', (tester) async {
      final (app, _) = await openViewer(tester);
      app.app.harness.opener.result = false;
      await tester.tap(find.text('Başka uygulamada aç'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bu dosyayı açabilecek bir uygulama yok'),
        findsOneWidget,
      );
    });

    testWidgets('an opener that throws is logged and reported', (tester) async {
      final (app, _) = await openViewer(tester);
      app.app.harness.opener.throwOnOpen = true;
      await tester.tap(find.text('Başka uygulamada aç'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bu dosyayı açabilecek bir uygulama yok'),
        findsOneWidget,
      );
      expect(
        app.app.harness.logger.records.any((r) => r.tag == 'attachments'),
        isTrue,
      );
    });

    testWidgets('delete goes back to the task; "Geri al" restores it', (
      tester,
    ) async {
      final (app, stored) = await openViewer(tester);
      await tester.tap(find.text('Eki sil'));
      await tester.pumpAndSettle();
      expect(find.text('Eki sil'), findsNothing);
      expect(find.text('Ek ekle'), findsOneWidget);
      expect(bySpokenLabel('Ek: plan.pdf'), findsNothing);
      expect(find.text('Ek silindi'), findsOneWidget);

      await tester.tap(find.text('Geri al'));
      await _io(tester);
      expect(bySpokenLabel('Ek: plan.pdf'), findsOneWidget);
      final back = await _repo(app).of(tester, stored.ownerId);
      expect(back.single.id, stored.id);
    });

    testWidgets('a lost file shows a placeholder; "Yeniden ekle" replaces it', (
      tester,
    ) async {
      final (app, stored) = await openViewer(tester);
      File('${app.app.harness.root.path}/${stored.relPath}').deleteSync();
      // Reopen the page so the file check runs again.
      app.container.invalidate(attachmentFileProvider);
      await tester.tap(bySpokenLabel('Geri'));
      await tester.pumpAndSettle();
      final dir = Directory.systemTemp.createTempSync('task_flow_pick_');
      addTearDown(() => _removeDir(dir));
      unawaited(app.app.router.push<void>('/attachment/${stored.id}'));
      await tester.pumpAndSettle();
      expect(find.text('Dosya bulunamadı'), findsOneWidget);
      expect(find.text('Başka uygulamada aç'), findsNothing);

      app.app.harness.picker.filesQueue.add([
        _file(dir, 'yeni.pdf', [9, 9]),
      ]);
      await tester.tap(find.text('Yeniden ekle'));
      await _io(tester);
      final now = await _repo(app).of(tester, stored.ownerId);
      expect([for (final a in now) a.fileName], ['yeni.pdf']);
      expect(find.text('Eki sil'), findsNothing);
    });

    testWidgets('"Yeniden ekle" with a cancelled chooser keeps the old one', (
      tester,
    ) async {
      final (app, stored) = await openViewer(tester);
      File('${app.app.harness.root.path}/${stored.relPath}').deleteSync();
      app.container.invalidate(attachmentFileProvider);
      await tester.tap(bySpokenLabel('Geri'));
      await tester.pumpAndSettle();
      unawaited(app.app.router.push<void>('/attachment/${stored.id}'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeniden ekle'));
      await _io(tester);
      expect(find.text('Yeniden ekle'), findsOneWidget);
      final now = await _repo(app).of(tester, stored.ownerId);
      expect(now.single.id, stored.id);
    });

    testWidgets('an unknown attachment says so', (tester) async {
      final (app, _, _) = await _open(tester);
      unawaited(app.app.router.push<void>('/attachment/yok'));
      await tester.pumpAndSettle();
      expect(find.text('Bu ek bulunamadı'), findsOneWidget);
    });
  });

  group('attachments on a project (ROADMAP 1.3.4)', () {
    testWidgets('the edit page lists and adds attachments', (tester) async {
      final app = await TasksApp.open(
        tester,
        titles: const ['Kaynak tara'],
        openPage: false,
      );
      final dir = Directory.systemTemp.createTempSync('task_flow_pick_');
      addTearDown(() => _removeDir(dir));
      app.app.harness.picker.filesQueue.add([
        _file(dir, 'brief.docx', [1]),
      ]);
      unawaited(app.app.router.push<void>('/projects/${app.project.id}/edit'));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Ek ekle'),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await _addVia(tester, 'Dosya seç');
      expect(bySpokenLabel('Ek: brief.docx'), findsOneWidget);
      final stored = (await tester.runAsync(
        () => app.container
            .read(attachmentRepositoryProvider)
            .getFor(AttachmentOwnerType.project, app.project.id),
      ))!;
      expect(stored.single.fileName, 'brief.docx');
    });
  });
}
