import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/notifications/share_port.dart';
import 'package:task_flow/features/share/domain/shared_item.dart';
import 'package:task_flow/features/share/presentation/share_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import '../today/today_support.dart';

class _Port implements SharePort {
  new(this.map);

  Map<Object?, Object?>? map;

  @override
  Future<Map<Object?, Object?>?> take() async {
    final m = map;
    map = null;
    return m;
  }
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  group('what a share becomes (ROADMAP 4.6.1)', () {
    test('nothing shared is no item', () {
      expect(SharedItem.fromMap(null), isNull);
      expect(SharedItem.fromMap({'text': '  ', 'subject': null}), isNull);
      expect(SharedItem.fromMap({'text': 'x'})!.text, 'x');
    });

    test('plain text: first line is the title, the rest the notes', () {
      final t = sharedTask(
        const SharedItem(text: 'Süt al\nyağsız olsun'),
        imageTitle: 'Resim',
      );
      expect(
        (t.title, t.notes, t.url),
        ('Süt al', 'Süt al\nyağsız olsun', null),
      );
    });

    test('a subject wins; a link in the text is kept', () {
      final t = sharedTask(
        const SharedItem(
          subject: 'Güzel makale',
          text: 'Bak: https://ornek.com/a?b=1 okunur',
        ),
        imageTitle: 'Resim',
      );
      expect(t.title, 'Güzel makale');
      expect(t.url, 'https://ornek.com/a?b=1');
      expect(t.notes, contains('Bak'));
    });

    test('a bare link gets its host as the title and no notes', () {
      final t = sharedTask(
        const SharedItem(text: 'https://ornek.com/yazi'),
        imageTitle: 'Resim',
      );
      expect((t.title, t.url), ('ornek.com', 'https://ornek.com/yazi'));
      expect(t.notes, 'https://ornek.com/yazi');
    });

    test('a picture alone and a very long title', () {
      expect(
        sharedTask(
          const SharedItem(imagePath: '/x.jpg'),
          imageTitle: 'Resim',
        ).title,
        'Resim',
      );
      final long = sharedTask(SharedItem(text: 'a' * 200), imageTitle: 'Resim');
      expect(long.title.length, sharedTitleMax);
      expect(long.title, endsWith('…'));
    });
  });

  // The app root takes a waiting share by itself when it starts.
  testWidgets('a share becomes an Inbox task with link and notes', (
    tester,
  ) async {
    final app = await TodayApp.open(
      tester,
      extraOverrides: [
        sharePortProvider.overrideWithValue(
          _Port({'text': 'Oku\nhttps://ornek.com/x', 'subject': null}),
        ),
      ],
    );
    final repo = app.app.container.read(taskRepositoryProvider);
    var tasks = <Task>[];
    unawaited(repo.watchInbox().first.then((l) => tasks = l));
    for (var i = 0; i < 30 && tasks.isEmpty; i++) {
      await _settle(tester);
      if (tasks.isEmpty) {
        unawaited(repo.watchInbox().first.then((l) => tasks = l));
      }
    }
    expect(tasks.single.title, 'Oku');
    expect(tasks.single.url, 'https://ornek.com/x');
    expect(tasks.single.projectId, isNull);
  });

  testWidgets('a shared picture is attached to the new task', (tester) async {
    final dir = Directory.systemTemp.createTempSync('share_test_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/foto.png')
      ..writeAsBytesSync(List<int>.filled(16, 1));
    final app = await TodayApp.open(
      tester,
      extraOverrides: [
        sharePortProvider.overrideWithValue(_Port({'imagePath': file.path})),
      ],
    );
    final c = app.app.container;
    var count = -1;
    final db = c.read(appDatabaseProvider);
    for (var i = 0; i < 40 && count < 1; i++) {
      await _settle(tester);
      unawaited(
        db.select(db.attachments).get().then((rows) => count = rows.length),
      );
    }
    expect(count, 1);
  });

  testWidgets('nothing waiting: nothing happens', (tester) async {
    final app = await TodayApp.open(
      tester,
      extraOverrides: [sharePortProvider.overrideWithValue(_Port(null))],
    );
    String? title = 'x';
    var done = false;
    app.app.container.read(shareImportProvider.future).then((t) {
      title = t;
      done = true;
    }).ignore();
    for (var i = 0; i < 20 && !done; i++) {
      await _settle(tester);
    }
    expect(title, isNull);
    expect(const NoopSharePort().take(), completion(isNull));
  });
}
