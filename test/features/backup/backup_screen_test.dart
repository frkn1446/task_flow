import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/backup/backup.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../../support/fake_timer_port.dart';
import '../today/today_support.dart';

class _FakeFiles implements BackupFiles {
  final saved = <(String, Uint8List)>[];
  Uint8List? toPick;
  String? folder;
  bool cancel = false;

  @override
  Future<bool> save(
    String fileName,
    Uint8List bytes, {
    String? mimeType,
  }) async {
    if (cancel) return false;
    saved.add((fileName, bytes));
    return true;
  }

  @override
  Future<Uint8List?> pickBackup() async => toPick;

  @override
  Future<String?> pickDirectory() async => folder;
}

void main() {
  late _FakeFiles files;
  late Directory defaultDir;
  late Directory logs;

  setUp(() {
    files = _FakeFiles();
    defaultDir = Directory.systemTemp.createTempSync('task_flow_bk_');
    logs = Directory.systemTemp.createTempSync('task_flow_logs_');
    addTearDown(() {
      defaultDir.deleteSync(recursive: true);
      logs.deleteSync(recursive: true);
    });
  });

  Future<TodayApp> open(
    WidgetTester tester, {
    String location = '/backup',
    Future<void> Function(TodayApp app)? seed,
    FakeTimerNotificationPort? port,
  }) => TodayApp.open(
    tester,
    location: location,
    seed: seed,
    extraOverrides: [
      backupFilesProvider.overrideWithValue(files),
      defaultBackupDirProvider.overrideWithValue(() async => defaultDir),
      logDirectoryProvider.overrideWithValue(() async => logs),
      if (port != null) timerNotificationPortProvider.overrideWithValue(port),
    ],
  );

  Future<Uint8List> backupOf(WidgetTester tester, TodayApp app) async =>
      (await tester.runAsync(
        () => app.app.container.read(backupServiceProvider).create(),
      ))!;

  group('backup screen (ROADMAP 1.11)', () {
    testWidgets('"Yedek al" saves a zip with the date in its name', (
      tester,
    ) async {
      await open(tester, seed: (a) => a.tasks.create(title: 'Görev'));
      await tester.tap(find.text('Yedek al').last);
      await tester.pumpAndSettle();
      expect(files.saved, hasLength(1));
      expect(
        files.saved.single.$1,
        matches(RegExp(r'^task_flow_backup_\d{8}_\d{4}\.zip$')),
      );
      expect(files.saved.single.$2.length, greaterThan(100));
      expect(find.text('Yedek kaydedildi'), findsOneWidget);
    });

    testWidgets('a cancelled save says nothing', (tester) async {
      await open(tester);
      files.cancel = true;
      await tester.tap(find.text('Yedek al').last);
      await tester.pumpAndSettle();
      expect(find.text('Yedek kaydedildi'), findsNothing);
    });

    testWidgets('an invalid file is refused', (tester) async {
      await open(tester);
      files.toPick = Uint8List.fromList([1, 2, 3]);
      await tester.tap(find.text('Yedekten geri yükle').last);
      await tester.pumpAndSettle();
      expect(find.text('Bu dosya geçerli bir yedek değil'), findsOneWidget);
    });

    testWidgets('nothing picked: nothing happens', (tester) async {
      await open(tester);
      await tester.tap(find.text('Yedekten geri yükle').last);
      await tester.pumpAndSettle();
      expect(find.text('Yedek bulundu'), findsNothing);
    });

    testWidgets('merge adds the backup to what is there', (tester) async {
      final app = await open(
        tester,
        seed: (a) => a.tasks.create(title: 'Yedekteki'),
      );
      files.toPick = await backupOf(tester, app);
      await app.app.run(() async {
        final t = (await app.tasks.watchAll().first).single;
        await app.tasks.softDelete(t.id);
        await app.tasks.create(title: 'Sonradan');
      });
      await tester.tap(find.text('Yedekten geri yükle').last);
      await tester.pumpAndSettle();
      expect(find.text('Yedek bulundu'), findsOneWidget);
      await tester.tap(find.text('Birleştir'));
      await tester.pumpAndSettle();
      expect(find.textContaining('kayıt,'), findsWidgets);
      final titles = (await tester.runAsync(() => app.tasks.watchAll().first))!
          .map((t) => t.title);
      expect(titles, containsAll(['Sonradan']));
    });

    testWidgets('"Tam değiştir" asks, then replaces everything', (
      tester,
    ) async {
      final app = await open(
        tester,
        seed: (a) => a.tasks.create(title: 'Yedekteki'),
      );
      files.toPick = await backupOf(tester, app);
      await app.app.run(() => app.tasks.create(title: 'Sonradan'));
      await tester.tap(find.text('Yedekten geri yükle').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tam değiştir'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Bu cihazdaki tüm veri silinip yedekle değiştirilecek. '
          'Devam edilsin mi?',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Tam değiştir').last);
      await tester.pumpAndSettle();
      final titles = (await tester.runAsync(() => app.tasks.watchAll().first))!
          .map((t) => t.title);
      expect(titles, ['Yedekteki']);
    });

    testWidgets('timers of an old backup do not run on, the old one is gone', (
      tester,
    ) async {
      final port = FakeTimerNotificationPort();
      final app = await open(tester, port: port);
      files.toPick = File('test/fixtures/backup/backup_schema_v14.zip')
          .readAsBytesSync();
      final sessions = app.app.container.read(timerRepositoryProvider);
      await app.app.run(
        () => app.app.container
            .read(timerServiceProvider)
            .start(TimerTargetType.free, plannedMin: 10),
      );
      final clears = port.clears;
      await tester.tap(find.text('Yedekten geri yükle').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tam değiştir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tam değiştir').last);
      await tester.pumpAndSettle();
      // The restore goes on in the database after the last frame.
      for (var i = 0; i < 40 && port.clears == clears; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      expect(await app.app.run(sessions.open), isEmpty);
      expect(port.clears, greaterThan(clears));
    });

    testWidgets('declining the replace keeps the data', (tester) async {
      final app = await open(
        tester,
        seed: (a) => a.tasks.create(title: 'Yedekteki'),
      );
      files.toPick = await backupOf(tester, app);
      await app.app.run(() => app.tasks.create(title: 'Sonradan'));
      await tester.tap(find.text('Yedekten geri yükle').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tam değiştir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      final titles = (await tester.runAsync(() => app.tasks.watchAll().first))!
          .map((t) => t.title);
      expect(titles, hasLength(2));
    });

    testWidgets(
      'a backup the database refuses: a message, and nothing changes (DNT-33)',
      (tester) async {
        final app = await open(
          tester,
          seed: (a) => a.tasks.create(title: 'Burada kalır'),
        );
        final good = ZipDecoder().decodeBytes(await backupOf(tester, app));
        final bad = Archive();
        for (final f in good.files) {
          final content = f.name == 'data/tasks.json'
              ? utf8.encode(
                  jsonEncode([
                    {'id': null, 'title': null},
                  ]),
                )
              : f.content as List<int>;
          bad.addFile(ArchiveFile(f.name, content.length, content));
        }
        files.toPick = Uint8List.fromList(ZipEncoder().encode(bad));
        await tester.tap(find.text('Yedekten geri yükle').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tam değiştir'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tam değiştir').last);
        await tester.pumpAndSettle();
        expect(find.text('Bu dosya geçerli bir yedek değil'), findsOneWidget);
        final titles = (await tester.runAsync(
          () => app.tasks.watchAll().first,
        ))!.map((t) => t.title);
        expect(titles, ['Burada kalır']);
      },
    );

    testWidgets('the daily backup: status, now, folder', (tester) async {
      await open(tester);
      expect(find.textContaining('Henüz yedek alınmadı'), findsOneWidget);
      // The app's own folder has no path worth reading, nor a way back to it.
      expect(find.textContaining(defaultDir.path), findsNothing);
      expect(
        find.textContaining('Klasör: uygulamanın kendi klasörü'),
        findsOneWidget,
      );
      expect(find.text('Varsayılan klasöre dön'), findsNothing);
      await tester.tap(find.text('Şimdi yedekle'));
      // The zip is written with real file access: let real time pass and the
      // widgets catch up, twice (write, then the status read).
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(defaultDir.listSync(), hasLength(1));

      final other = Directory.systemTemp.createTempSync('task_flow_bk2_');
      addTearDown(() => other.deleteSync(recursive: true));
      files.folder = other.path;
      await tester.tap(find.text('Klasör seç'));
      await tester.pumpAndSettle();
      expect(find.textContaining(other.path), findsOneWidget);
      await tester.tap(find.text('Varsayılan klasöre dön'));
      await tester.pumpAndSettle();
      expect(find.textContaining('uygulamanın kendi klasörü'), findsOneWidget);
      expect(find.text('Varsayılan klasöre dön'), findsNothing);
    });

    testWidgets('CSV export saves a zip', (tester) async {
      await open(tester);
      await tester.tap(find.text('CSV dışa aktar').last);
      await tester.pumpAndSettle();
      expect(files.saved.single.$1, startsWith('task_flow_csv_'));
    });

    testWidgets('the error log opens from here', (tester) async {
      final app = await open(tester);
      await tester.tap(find.text('Hata günlüğü'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/logs');
    });

    testWidgets('Ayarlar → Yedekleme opens it', (tester) async {
      final app = await open(tester, location: '/settings');
      app.app.router.go('/settings');
      await tester.pumpAndSettle();
      expect(app.topLocation, '/settings');
    });
  });

  group('error log (ROADMAP 1.11.5)', () {
    testWidgets('empty log', (tester) async {
      await open(tester, location: '/logs');
      expect(find.text('Günlük boş'), findsOneWidget);
      expect(find.text('Dışa aktar'), findsNothing);
    });

    testWidgets('shows the lines and exports them', (tester) async {
      File(
        '${logs.path}/app_2026-12-01.log',
      ).writeAsStringSync('2026-12-01T09:00:00.000 E [timer] Bir hata oldu\n');
      await open(tester, location: '/logs');
      expect(find.textContaining('Bir hata oldu'), findsOneWidget);
      await tester.tap(find.text('Dışa aktar'));
      await tester.pumpAndSettle();
      expect(files.saved.single.$1, 'task_flow_log.txt');
      expect(
        String.fromCharCodes(files.saved.single.$2),
        contains('Bir hata oldu'),
      );
      expect(find.text('Günlük kaydedildi'), findsOneWidget);
    });

    testWidgets('only the newest lines are shown', (tester) async {
      File('${logs.path}/app_2026-12-01.log').writeAsStringSync(
        [for (var i = 0; i < 400; i++) 'satir $i'].join('\n'),
      );
      await open(tester, location: '/logs');
      expect(find.text('satir 0'), findsNothing);
    });
  });
}
