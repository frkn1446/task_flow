import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/ids/ids.dart';

void main() {
  final start = DateTime.utc(2026, 12, 1, 9, 30, 15, 123);

  test('format, version and variant', () {
    final id = UuidV7Generator(FixedClock(start), random: Random(1)).newId();
    expect(isUuidV7(id), isTrue, reason: id);
    expect(id[14], '7');
    expect('89ab'.contains(id[19]), isTrue);
    expect(id, hasLength(36));
  });

  test('embeds the clock time', () {
    final id = UuidV7Generator(FixedClock(start), random: Random(1)).newId();
    expect(uuidV7Millis(id), start.millisecondsSinceEpoch);
  });

  test('is strictly increasing in one millisecond (burst of 3000)', () {
    final generator = UuidV7Generator(FixedClock(start), random: Random(2));
    final ids = List.generate(3000, (_) => generator.newId());
    for (var i = 1; i < ids.length; i++) {
      expect(ids[i - 1].compareTo(ids[i]), lessThan(0), reason: '$i');
    }
    expect(ids.toSet(), hasLength(3000));
  });

  test('borrows the next millisecond when the sequence overflows', () {
    final clock = FixedClock(start);
    final generator = UuidV7Generator(clock, random: Random(3));
    final ids = List.generate(5000, (_) => generator.newId());
    for (var i = 1; i < ids.length; i++) {
      expect(ids[i - 1].compareTo(ids[i]), lessThan(0));
    }
    expect(uuidV7Millis(ids.last), greaterThan(start.millisecondsSinceEpoch));
  });

  test('stays increasing when the clock moves forward and backwards', () {
    final clock = FixedClock(start);
    final generator = UuidV7Generator(clock, random: Random(4));
    final first = generator.newId();
    clock.advance(const Duration(milliseconds: 5));
    final second = generator.newId();
    clock.advance(const Duration(seconds: -10)); // clock stepped back
    final third = generator.newId();
    expect(first.compareTo(second), lessThan(0));
    expect(second.compareTo(third), lessThan(0));
    expect(uuidV7Millis(third), uuidV7Millis(second));
  });

  test('ids sort by creation time across generators', () {
    final clock = FixedClock(start);
    final a = UuidV7Generator(clock).newId();
    clock.advance(const Duration(milliseconds: 1));
    final b = UuidV7Generator(clock).newId();
    expect(a.compareTo(b), lessThan(0));
  });

  test('the default random source works', () {
    final generator = UuidV7Generator(const SystemClock());
    expect(isUuidV7(generator.newId()), isTrue);
  });

  test('uuidV7Millis rejects other ids', () {
    expect(() => uuidV7Millis('not-an-id'), throwsFormatException);
    expect(
      () => uuidV7Millis('123e4567-e89b-12d3-a456-426614174000'),
      throwsFormatException,
    );
  });
}
