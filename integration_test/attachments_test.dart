import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_picker.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachments_section.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import 'app_support.dart';

// ROADMAP 1.3 on a real Android system: a photo is attached to a task (real
// file store, real hashing, the real Android photo shrinker), shown as a
// thumbnail, opened in the viewer, survives going to the background, and is
// deleted again. The system picker screens are replaced by a picker that
// hands over a photo the test draws itself; everything behind it is real.
class _OnePhotoPicker implements AttachmentPicker {
  new(this.path);

  final String path;

  @override
  Future<List<PickedFile>> camera() async => [
    PickedFile(path: path, name: 'foto.png'),
  ];

  @override
  Future<List<PickedFile>> gallery() => camera();

  @override
  Future<List<PickedFile>> files() => camera();
}

/// A 3000 x 2000 picture, bigger than the shrink limit.
Future<File> _drawPhoto() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  for (var i = 0; i < 30; i++) {
    canvas.drawRect(
      Rect.fromLTWH(i * 100.0, 0, 100, 2000),
      Paint()..color = Color(0xFF000000 | (i * 8 << 16) | (255 - i * 8)),
    );
  }
  final image = await recorder.endRecording().toImage(3000, 2000);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('${Directory.systemTemp.path}/patrol_foto.png');
  await file.writeAsBytes(data!.buffer.asUint8List());
  return file;
}

void main() {
  patrolTest('photo on a task: attach, shrink, view, background, delete', (
    $,
  ) async {
    final photo = await _drawPhoto();
    final originalSize = photo.lengthSync();
    final name = 'Patrol ${DateTime.now().millisecondsSinceEpoch}';
    await $.pumpWidgetAndSettle(
      await bootstrapForTest(
        overrides: [
          attachmentPickerProvider.overrideWithValue(
            _OnePhotoPicker(photo.path),
          ),
        ],
      ),
    );

    // A project with one task.
    await $('Projeler').tap();
    await $.pumpAndSettle();
    await $('Yeni proje').tap();
    await $.pumpAndSettle();
    await $(EditableText).enterText(name);
    await $.pumpAndSettle();
    await $('Oluştur').tap();
    await $.pumpAndSettle();
    await $(name).tap();
    await $.pumpAndSettle();
    await $(EditableText).enterText('Fotoğraflı görev');
    await $('Ekle').tap();
    await $.pumpAndSettle();

    // Attach the photo from the "gallery".
    await $('Fotoğraflı görev').tap();
    await $.pumpAndSettle();
    await $('Gelişmiş').tap();
    await $.pumpAndSettle();
    await $('Ek').tap();
    await $.pumpAndSettle();
    await $('Ek ekle').tap();
    await $.pumpAndSettle();
    await $('Galeri').tap();
    await $.pump(const Duration(seconds: 3));
    await $.pumpAndSettle();
    expect($(AttachmentTile), findsOneWidget);

    // The stored file is real and smaller than the original.
    final container = ProviderScope.containerOf(
      $.tester.element($(AppIcon).first),
    );
    final repo = container.read(attachmentRepositoryProvider);
    final taskId =
        (await container.read(taskRepositoryProvider).watchAll().first)
            .firstWhere((t) => t.title == 'Fotoğraflı görev')
            .id;
    final stored = (await repo.getFor(AttachmentOwnerType.task, taskId)).single;
    expect(stored.kind, AttachmentKind.image);
    expect(stored.sizeBytes, lessThan(originalSize));
    expect(await repo.fileOf(stored), isNotNull);

    // View it, go to the background and come back, then delete it.
    await $(AttachmentTile).tap();
    await $.pumpAndSettle();
    expect($('Başka uygulamada aç'), findsOneWidget);
    await $.platform.mobile.pressHome();
    await $.platform.mobile.openApp();
    await $.pumpAndSettle();
    expect($('Başka uygulamada aç'), findsOneWidget);
    await $('Eki sil').tap();
    await $.pumpAndSettle();
    expect($(AttachmentTile), findsNothing);
    await repo.purge(stored.id);

    // Clean up the project.
    await $(AppIcon).first.tap();
    await $.pumpAndSettle();
    await $(AppIcon).first.tap();
    await $.pumpAndSettle();
    await $.tester.longPress($(name).finder);
    await $.pumpAndSettle();
    await $('Projeyi sil').scrollTo();
    await $('Projeyi sil').tap();
    await $.pumpAndSettle();
    await $('Projeyi sil').last.tap();
    await $.pumpAndSettle();
    expect($(name), findsNothing);
    photo.deleteSync();
  });
}
