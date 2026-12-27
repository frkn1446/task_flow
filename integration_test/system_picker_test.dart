import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachments_section.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import 'app_support.dart';

// DNT-22: the REAL system pickers. No fake picker: the system photo picker
// (Galeri) and the document picker (SAF, Dosya) are driven on the emulator.
// Before the run, tool/patrol.ps1 runs tool/picker_fixtures.ps1, which pushes
// tf_secici_test.jpg to Pictures and Download and triggers a media scan.
Future<void> _openTaskAttachments(
  PatrolIntegrationTester $,
  String name,
) async {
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
  await $(EditableText).enterText('Seçici görevi');
  await $('Ekle').tap();
  await $.pumpAndSettle();
  await $('Seçici görevi').tap();
  await $.pumpAndSettle();
  await $('Gelişmiş').tap();
  await $.pumpAndSettle();
  await $('Ek').tap();
  await $.pumpAndSettle();
  await $('Ek ekle').tap();
  await $.pumpAndSettle();
}

/// Photo picker (Compose, no accessibility labels): the only photo is the
/// first thumbnail; "Done" sits in the bottom bar. Normalised coordinates.
const _firstThumb = Offset(0.17, 0.585);
const _doneButton = Offset(0.84, 0.89);

void main() {
  patrolTest('real system photo picker: gallery attaches the chosen photo', (
    $,
  ) async {
    final name = 'Seçici ${DateTime.now().millisecondsSinceEpoch}';
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    await _openTaskAttachments($, name);
    await $('Galeri').tap();
    await Future<void>.delayed(const Duration(seconds: 4));
    await $.platform.android.tapAt(_firstThumb);
    await Future<void>.delayed(const Duration(seconds: 1));
    await $.platform.android.tapAt(_doneButton);
    await $.pump(const Duration(seconds: 3));
    await $.pumpAndSettle();
    expect($(AttachmentTile), findsOneWidget);

    final container = ProviderScope.containerOf(
      $.tester.element($(AppIcon).first),
    );
    final repo = container.read(attachmentRepositoryProvider);
    final taskId =
        (await container.read(taskRepositoryProvider).watchAll().first)
            .firstWhere((t) => t.title == 'Seçici görevi')
            .id;
    final stored = (await repo.getFor(AttachmentOwnerType.task, taskId)).single;
    expect(stored.kind, AttachmentKind.image);
    expect(await repo.fileOf(stored), isNotNull);
    await repo.purge(stored.id);
  });

  patrolTest('real document picker (SAF): the chosen file is attached', (
    $,
  ) async {
    final name = 'Dosya ${DateTime.now().millisecondsSinceEpoch}';
    await $.pumpWidgetAndSettle(await bootstrapForTest());
    await _openTaskAttachments($, name);
    await $('Dosya seç').tap();
    await Future<void>.delayed(const Duration(seconds: 4));
    // The pushed file is in "Recent" and in Downloads, whichever opens.
    await $.platform.android.tap(
      const AndroidSelector(text: 'tf_secici_test.jpg'),
      timeout: const Duration(seconds: 20),
    );
    await $.pump(const Duration(seconds: 3));
    await $.pumpAndSettle();
    expect($(AttachmentTile), findsOneWidget);

    final container = ProviderScope.containerOf(
      $.tester.element($(AppIcon).first),
    );
    final repo = container.read(attachmentRepositoryProvider);
    final taskId =
        (await container.read(taskRepositoryProvider).watchAll().first)
            .firstWhere((t) => t.title == 'Seçici görevi')
            .id;
    final stored = (await repo.getFor(AttachmentOwnerType.task, taskId)).single;
    expect(stored.fileName, 'tf_secici_test.jpg');
    expect(await repo.fileOf(stored), isNotNull);
    await repo.purge(stored.id);
  });
}
