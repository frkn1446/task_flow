import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';

/// A few deleted things (the trash screen) and finished tasks over three
/// days (the history), on the fixed clock's 2026-12-01.
Future<void> seedTrashAndHistory(AppDatabase db, Clock clock) async {
  final fixed = clock as FixedClock;
  final ids = UuidV7Generator(clock);
  Future<String> device() async => 'device-1';
  final projects = ProjectRepository(db, clock, ids, device);
  final tasks = TaskRepository(db, clock, ids, device);
  final start = clock.now();

  final tez = (await projects.getAll()).first;
  final a = await tasks.create(title: 'Giriş bölümünü yaz', projectId: tez.id);
  final b = await tasks.create(title: 'Fotoğrafları seç');
  final c = await tasks.create(title: 'Eski not', estimateMin: 10);
  final old = await projects.create(name: 'Vazgeçilen proje');

  fixed.jumpTo(start.subtract(const Duration(days: 2, hours: 1)));
  await tasks.complete(a.id);
  fixed.jumpTo(start.subtract(const Duration(days: 1)));
  await tasks.complete(b.id);
  fixed.jumpTo(start.subtract(const Duration(days: 5)));
  await tasks.softDelete(c.id);
  fixed.jumpTo(start.subtract(const Duration(days: 1)));
  await projects.softDelete(old.id);
  fixed.jumpTo(start);
}
