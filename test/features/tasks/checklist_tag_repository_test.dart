import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/tag_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';

import '../../support/harness.dart';

void main() {
  late AppHarness harness;
  late TaskRepository tasks;
  late ChecklistRepository checklist;
  late TagRepository tags;
  late String taskId;

  setUp(() async {
    harness = AppHarness();
    final ids = UuidV7Generator(harness.clock);
    Future<String> device() async => 'device-1';
    tasks = TaskRepository(harness.db, harness.clock, ids, device);
    checklist = ChecklistRepository(harness.db, harness.clock, ids, device);
    tags = TagRepository(harness.db, harness.clock, ids, device);
    taskId = (await tasks.create(title: 'Görev')).id;
  });

  Future<List<String>> steps() async =>
      (await checklist.getAll(taskId)).map((i) => i.title).toList();

  group('checklist', () {
    test('adds sub-steps at the end, trimmed', () async {
      await checklist.add(taskId, 'bir');
      await checklist.add(taskId, '  iki ');
      expect(await steps(), ['bir', 'iki']);
      await expectLater(checklist.add(taskId, ' '), throwsArgumentError);
    });

    test('ticks, unticks and renames', () async {
      final item = await checklist.add(taskId, 'bir');
      await checklist.setDone(item.id, done: true);
      var saved = (await checklist.getAll(taskId)).single;
      expect(saved.done, isTrue);
      expect(saved.doneAt, harness.clock.now().toUtc());
      await checklist.setDone(item.id, done: false);
      saved = (await checklist.getAll(taskId)).single;
      expect(saved.done, isFalse);
      expect(saved.doneAt, isNull);
      await checklist.rename(item.id, ' yeni ');
      expect(await steps(), ['yeni']);
      await expectLater(checklist.rename(item.id, ''), throwsArgumentError);
    });

    test('deletes softly and refuses unknown ids', () async {
      final item = await checklist.add(taskId, 'bir');
      await checklist.delete(item.id);
      expect(await steps(), isEmpty);
      await expectLater(checklist.delete(item.id), throwsStateError);
      expect(
        await harness.db.select(harness.db.checklistItems).get(),
        hasLength(1),
      );
    });

    test('reorders with neighbours and keeps keys short', () async {
      final a = await checklist.add(taskId, 'a');
      final b = await checklist.add(taskId, 'b');
      final c = await checklist.add(taskId, 'c');
      await checklist.move(c.id, afterId: a.id, beforeId: b.id);
      expect(await steps(), ['a', 'c', 'b']);
      await checklist.move(c.id, beforeId: a.id);
      expect(await steps(), ['c', 'a', 'b']);
      for (var i = 0; i < 80; i++) {
        await checklist.move(c.id, afterId: a.id, beforeId: b.id);
        await checklist.move(a.id, beforeId: c.id);
        await checklist.move(a.id, afterId: c.id, beforeId: b.id);
        await checklist.move(c.id, beforeId: a.id);
      }
      expect(await steps(), ['c', 'a', 'b']);
      final keys = (await checklist.getAll(taskId)).map((i) => i.sortKey);
      expect(keys.every((k) => k.length <= 50), isTrue);
    });

    test('streams follow the data', () async {
      expect(await checklist.watch(taskId).first, isEmpty);
      await checklist.add(taskId, 'a');
      expect(await checklist.watch(taskId).first, hasLength(1));
      expect(await checklist.watchEvery().first, hasLength(1));
    });
  });

  group('tags', () {
    test('creates a tag once, whatever the letter case', () async {
      final a = await tags.getOrCreate(' Okul ', color: 2);
      final b = await tags.getOrCreate('okul');
      expect(b.id, a.id);
      expect(a.name, 'Okul');
      expect(a.color, 2);
      await expectLater(tags.getOrCreate('  '), throwsArgumentError);
      expect((await tags.getAll()).map((t) => t.name), ['Okul']);
      expect(await tags.watchAll().first, hasLength(1));
    });

    test('sets the tags of a task, adds and removes', () async {
      final a = await tags.getOrCreate('a');
      final b = await tags.getOrCreate('b');
      await tags.setTaskTags(taskId, {a.id, b.id});
      expect(await tags.getTagIds(taskId), {a.id, b.id});
      await tags.setTaskTags(taskId, {b.id});
      expect(await tags.getTagIds(taskId), {b.id});
      await tags.setTaskTags(taskId, {a.id, b.id});
      expect(await tags.getTagIds(taskId), {a.id, b.id});
      expect(await tags.watchTagIds(taskId).first, {a.id, b.id});
      // The links stay in the table as soft-deleted rows, not duplicated.
      expect(await harness.db.select(harness.db.taskTags).get(), hasLength(2));
    });

    test('links of all tasks can be watched', () async {
      final other = (await tasks.create(title: 'Öteki')).id;
      final a = await tags.getOrCreate('a');
      await tags.setTaskTags(taskId, {a.id});
      await tags.setTaskTags(other, {a.id});
      final links = await tags.watchLinks().first;
      expect(links[taskId], {a.id});
      expect(links[other], {a.id});
    });

    test('deleting a tag takes it off every task', () async {
      final a = await tags.getOrCreate('a');
      final b = await tags.getOrCreate('b');
      await tags.setTaskTags(taskId, {a.id, b.id});
      await tags.delete(a.id);
      expect((await tags.getAll()).map((t) => t.id), [b.id]);
      expect(await tags.getTagIds(taskId), {b.id});
      // The name is free again.
      expect((await tags.getOrCreate('a')).id, isNot(a.id));
    });
  });
}
