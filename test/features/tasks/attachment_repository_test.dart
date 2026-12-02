import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_repository.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_store.dart';
import 'package:task_flow/features/tasks/data/attachments/file_kinds.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';

import '../../support/harness.dart';

void main() {
  late AppHarness harness;
  late AttachmentRepository repo;
  late TaskRepository tasks;
  late Directory sources;
  var shrink = true;

  File source(String name, List<int> bytes) =>
      File('${sources.path}${Platform.pathSeparator}$name')
        ..writeAsBytesSync(bytes);

  Future<Attachment> addTo(
    String ownerId,
    File file, {
    String? name,
    AttachmentOwnerType type = AttachmentOwnerType.task,
  }) => repo.add(
    ownerType: type,
    ownerId: ownerId,
    sourcePath: file.path,
    fileName: name ?? file.uri.pathSegments.last,
  );

  setUp(() {
    harness = AppHarness();
    sources = Directory.systemTemp.createTempSync('task_flow_src_');
    addTearDown(() => sources.deleteSync(recursive: true));
    shrink = true;
    final ids = UuidV7Generator(harness.clock);
    repo = AttachmentRepository(
      harness.db,
      harness.clock,
      ids,
      () async => 'device-1',
      AttachmentStore(() async => harness.root),
      harness.shrinker,
      harness.logger,
      () => shrink,
    );
    tasks = TaskRepository(
      harness.db,
      harness.clock,
      ids,
      () async => 'device-1',
    );
  });

  group('add', () {
    test('copies the file into attachments/<id>.<ext> with its hash', () async {
      final bytes = utf8.encode('plan v1');
      final added = await addTo('t1', source('plan.PDF', bytes));
      expect(added.relPath, 'attachments/${added.id}.pdf');
      expect(added.fileName, 'plan.PDF');
      expect(added.mime, 'application/pdf');
      expect(added.kind, AttachmentKind.file);
      expect(added.sizeBytes, bytes.length);
      expect(added.sha256, sha256.convert(bytes).toString());
      expect(added.ownerType, AttachmentOwnerType.task);
      expect(added.deletedAt, isNull);
      final stored = File('${harness.root.path}/${added.relPath}');
      expect(stored.readAsBytesSync(), bytes);
      expect(await repo.fileOf(added), isNotNull);
    });

    test('keeps the order and separates owners and owner types', () async {
      final a = await addTo('t1', source('a.txt', [1]));
      final b = await addTo('t1', source('b.txt', [2]));
      await addTo('t2', source('c.txt', [3]));
      await addTo(
        't1',
        source('d.txt', [4]),
        type: AttachmentOwnerType.project,
      );
      final mine = await repo.getFor(AttachmentOwnerType.task, 't1');
      expect([for (final x in mine) x.id], [a.id, b.id]);
      expect(await repo.getFor(AttachmentOwnerType.task, 't2'), hasLength(1));
      expect(
        await repo.getFor(AttachmentOwnerType.project, 't1'),
        hasLength(1),
      );
      expect(await repo.getFor(AttachmentOwnerType.routine, 't1'), isEmpty);
      expect(
        await repo.watchFor(AttachmentOwnerType.task, 't1').first,
        hasLength(2),
      );
    });

    test('a file without extension or name is still stored', () async {
      final noExt = await addTo('t1', source('README', [1, 2]));
      expect(noExt.relPath, 'attachments/${noExt.id}');
      expect(noExt.mime, 'application/octet-stream');
      final blank = await addTo('t1', source('x.bin', [1]), name: '  ');
      expect(blank.fileName, 'file');
    });

    test('no size limit: a few megabytes go through', () async {
      final big = List<int>.filled(5 * 1024 * 1024, 7);
      final added = await addTo('t1', source('big.zip', big));
      expect(added.sizeBytes, big.length);
    });

    test('a missing source leaves no row and no file behind', () async {
      await expectLater(
        addTo('t1', File('${sources.path}/nope.pdf')),
        throwsA(isA<FileSystemException>()),
      );
      expect(await repo.getFor(AttachmentOwnerType.task, 't1'), isEmpty);
      final folder = Directory('${harness.root.path}/attachments');
      expect(
        folder.existsSync() ? folder.listSync() : <FileSystemEntity>[],
        isEmpty,
      );
    });
  });

  group('photo shrinking', () {
    test('a photo is stored smaller when the setting is on', () async {
      harness.shrinker.bytes = [9, 9];
      final original = source('shot.jpg', List<int>.filled(100, 1));
      final added = await addTo('t1', original);
      expect(added.kind, AttachmentKind.image);
      expect(added.mime, 'image/jpeg');
      expect(added.sizeBytes, 2);
      expect(harness.shrinker.calls, [original.path]);
      // The temporary shrunk copy is gone, the original is untouched.
      expect(File('${original.path}.shrunk.jpg').existsSync(), isFalse);
      expect(original.lengthSync(), 100);
    });

    test('the setting off stores the original', () async {
      shrink = false;
      final added = await addTo('t1', source('shot.jpg', [1, 2, 3, 4]));
      expect(added.sizeBytes, 4);
      expect(harness.shrinker.calls, isEmpty);
    });

    test('files that are not photos are never shrunk', () async {
      await addTo('t1', source('doc.pdf', [1, 2, 3]));
      expect(harness.shrinker.calls, isEmpty);
    });

    test('a shrinker with no gain keeps the original', () async {
      harness.shrinker.bytes = null;
      final added = await addTo('t1', source('a.png', [1, 2, 3, 4, 5]));
      expect(added.sizeBytes, 5);
      expect(harness.shrinker.calls, hasLength(1));
    });

    test('a shrinker that fails is logged and the original is kept', () async {
      harness.shrinker.failWith = Exception('encoder died');
      final added = await addTo('t1', source('a.webp', [1, 2, 3]));
      expect(added.sizeBytes, 3);
      expect(harness.logger.records.any((e) => e.tag == 'attachments'), isTrue);
    });
  });

  group('delete, restore, purge (trash consistency)', () {
    test(
      'delete hides the row, keeps the file; restore brings it back',
      () async {
        final added = await addTo('t1', source('a.txt', [1]));
        await repo.delete(added.id);
        expect(await repo.getFor(AttachmentOwnerType.task, 't1'), isEmpty);
        expect(await repo.watch(added.id).first, isNull);
        final trashed = await repo.getDeletedFor(
          AttachmentOwnerType.task,
          't1',
        );
        expect(trashed.single.deletedAt, isNotNull);
        expect(await repo.fileOf(trashed.single), isNotNull);

        await repo.restore(added.id);
        final back = await repo.getFor(AttachmentOwnerType.task, 't1');
        expect(back.single.id, added.id);
        expect(back.single.deletedAt, isNull);
        expect(back.single.sha256, added.sha256);
        expect(
          await repo.getDeletedFor(AttachmentOwnerType.task, 't1'),
          isEmpty,
        );
      },
    );

    test('deleting twice or an unknown id is an error', () async {
      final added = await addTo('t1', source('a.txt', [1]));
      await repo.delete(added.id);
      await expectLater(repo.delete(added.id), throwsStateError);
      await expectLater(repo.restore('nope'), throwsStateError);
    });

    test('purge removes the row and the file for good', () async {
      final added = await addTo('t1', source('a.txt', [1]));
      final file = File('${harness.root.path}/${added.relPath}');
      await repo.delete(added.id);
      await repo.purge(added.id);
      expect(await repo.get(added.id), isNull);
      expect(file.existsSync(), isFalse);
      await repo.purge(added.id); // already gone: fine
    });

    test('a lost file is reported as missing, the row stays', () async {
      final added = await addTo('t1', source('a.txt', [1]));
      File('${harness.root.path}/${added.relPath}').deleteSync();
      expect(await repo.fileOf(added), isNull);
      expect(await repo.getFor(AttachmentOwnerType.task, 't1'), hasLength(1));
    });

    test('attachments come back with their task from the trash', () async {
      final task = await tasks.create(title: 'Rapor');
      final added = await addTo(task.id, source('a.txt', [1, 2]));
      await tasks.softDelete(task.id);
      // The task is in the trash; its attachment is untouched and intact.
      expect(await tasks.get(task.id), isNull);
      final during = await repo.getFor(AttachmentOwnerType.task, task.id);
      expect(during.single.id, added.id);
      expect(await repo.fileOf(during.single), isNotNull);

      await tasks.restore(task.id);
      expect((await tasks.get(task.id))!.title, 'Rapor');
      final after = await repo.getFor(AttachmentOwnerType.task, task.id);
      expect(after.single.id, added.id);
      expect(after.single.sha256, added.sha256);
      expect(await repo.fileOf(after.single), isNotNull);
    });

    test('an attachment deleted on its own stays in the trash', () async {
      final task = await tasks.create(title: 'Rapor');
      final added = await addTo(task.id, source('a.txt', [1]));
      await repo.delete(added.id);
      await tasks.softDelete(task.id);
      await tasks.restore(task.id);
      expect(await repo.getFor(AttachmentOwnerType.task, task.id), isEmpty);
      expect(
        await repo.getDeletedFor(AttachmentOwnerType.task, task.id),
        hasLength(1),
      );
    });
  });

  group('file kinds', () {
    test('extension, mime, kind', () {
      expect(extensionOf('Foto.JPG'), 'jpg');
      expect(extensionOf('noext'), '');
      expect(mimeOf('a.heic'), 'image/heic');
      expect(mimeOf('a.unknown'), 'application/octet-stream');
      expect(kindOf('image/heic'), AttachmentKind.image);
      expect(kindOf('application/pdf'), AttachmentKind.file);
      expect(isDrawableImage('image/png'), isTrue);
      expect(isDrawableImage('image/heic'), isFalse);
    });

    test('sizes read in Turkish decimals', () {
      expect(formatBytes(512), '512 B');
      expect(formatBytes(1536), '1,5 KB');
      expect(formatBytes(150 * 1024), '150 KB');
      expect(formatBytes(3 * 1024 * 1024 + 300 * 1024), '3,3 MB');
      expect(formatBytes(5 * 1024 * 1024 * 1024), '5,0 GB');
    });

    test('unknown storage names are rejected', () {
      expect(
        () => AttachmentOwnerType.fromStorage('alien'),
        throwsFormatException,
      );
      expect(() => AttachmentKind.fromStorage('alien'), throwsFormatException);
      expect(
        AttachmentOwnerType.fromStorage('routine_step'),
        AttachmentOwnerType.routineStep,
      );
    });
  });
}
