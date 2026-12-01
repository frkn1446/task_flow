import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/db/db.dart';

void main() {
  late AppDatabase db;
  late AppMetaStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = AppMetaStore(db);
  });
  tearDown(() => db.close());

  test('get returns null for a missing key', () async {
    expect(await store.get('nope'), isNull);
  });

  test('set inserts then overwrites', () async {
    await store.set(AppMetaKeys.onboardingDone, 'false');
    expect(await store.get(AppMetaKeys.onboardingDone), 'false');
    await store.set(AppMetaKeys.onboardingDone, 'true');
    expect(await store.get(AppMetaKeys.onboardingDone), 'true');
  });

  test('remove deletes only that key', () async {
    await store.set('a', '1');
    await store.set('b', '2');
    await store.remove('a');
    expect(await store.get('a'), isNull);
    expect(await store.get('b'), '2');
  });
}
