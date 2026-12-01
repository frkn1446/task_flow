import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/db/ui_state_store.dart';

import '../../support/harness.dart';

void main() {
  late UiStateStore store;

  setUp(() => store = UiStateStore(AppHarness().db));

  test('values are stored, replaced and removed', () async {
    expect(await store.get('k'), isNull);
    await store.set('k', 'a');
    expect(await store.get('k'), 'a');
    await store.set('k', 'b');
    expect(await store.get('k'), 'b');
    await store.set('k', null);
    expect(await store.get('k'), isNull);
    // Removing what is not there is fine.
    await store.set('k', null);
  });

  test('a flag is on only while it is set', () async {
    final key = UiStateStore.projectCollapsedKey('p1');
    expect(key, 'project_collapsed:p1');
    expect(await store.watchFlag(key).first, isFalse);
    await store.setFlag(key, value: true);
    expect(await store.watchFlag(key).first, isTrue);
    expect(await store.get(key), '1');
    await store.setFlag(key, value: false);
    expect(await store.watchFlag(key).first, isFalse);
    expect(await store.get(key), isNull);
  });

  test('watch emits the current value', () async {
    await store.set('x', 'y');
    expect(await store.watch('x').first, 'y');
    expect(await store.watch('none').first, isNull);
  });
}
