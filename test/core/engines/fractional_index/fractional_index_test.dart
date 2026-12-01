import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/fractional_index/fractional_index.dart';

void _expectAscending(List<String> keys) {
  for (var i = 1; i < keys.length; i++) {
    expect(
      keys[i - 1].compareTo(keys[i]),
      lessThan(0),
      reason: '${keys[i - 1]} !< ${keys[i]} at $i',
    );
  }
}

void main() {
  group('keyBetween', () {
    test('first key of an empty list', () {
      expect(keyBetween(null, null), 'a0');
    });

    test('appending counts up', () {
      var key = keyBetween(null, null);
      final keys = [key];
      for (var i = 0; i < 200; i++) {
        key = keyBetween(key, null);
        keys.add(key);
      }
      _expectAscending(keys);
      expect(keys.take(4), ['a0', 'a1', 'a2', 'a3']);
      expect(keys[62], 'b00'); // integer part grows in length at 'az'
    });

    test('prepending counts down', () {
      var key = keyBetween(null, null);
      final keys = [key];
      for (var i = 0; i < 200; i++) {
        key = keyBetween(null, key);
        keys.add(key);
      }
      _expectAscending(keys.reversed.toList());
      expect(keys.take(3), ['a0', 'Zz', 'Zy']);
    });

    test('between two neighbours', () {
      expect(keyBetween('a0', 'a1'), 'a0V');
      expect(keyBetween('a0', 'a0V'), 'a0G');
      expect(keyBetween('a0', 'a2'), 'a1');
      expect(keyBetween('a0V', 'a1'), 'a0l');
      // Neighbouring digits: the result extends the shared prefix.
      expect(keyBetween('a0V', 'a0W'), 'a0VV');
    });

    test('integer part boundaries', () {
      expect(keyBetween('az', null), 'b00');
      expect(keyBetween(null, 'b00'), 'az');
      expect(keyBetween('Zz', null), 'a0');
      expect(keyBetween(null, 'a0'), 'Zz');
      expect(keyBetween(null, 'Z0'), 'Yzz');
      expect(keyBetween('Yzz', null), 'Z0');
      expect(keyBetween(null, 'B${'0' * 25}'), 'A${'z' * 26}');
      expect(keyBetween('a0', 'b00'), 'a1');
      expect(keyBetween('Zz', 'a0'), 'ZzV');
    });

    test('smallest integer keeps room below it', () {
      final low = 'A${'0' * 26}1';
      final below = keyBetween(null, low);
      expect(below.compareTo(low), lessThan(0));
      expect(below.startsWith('A${'0' * 26}'), isTrue);
      expect(keyBetween(null, below).compareTo(below), lessThan(0));
    });

    test('largest integer keeps room above it', () {
      final top = 'z${'z' * 26}';
      final above = keyBetween(top, null);
      expect(above.compareTo(top), greaterThan(0));
      expect(above.startsWith(top), isTrue);
    });

    test('keys with a fraction below an integer', () {
      expect(keyBetween(null, 'a0V'), 'a0');
      expect(keyBetween('a0V', null), 'a1');
      expect(keyBetween('a1', 'a1V'), 'a1G');
    });

    test('rejects invalid input', () {
      expect(() => keyBetween('a1', 'a0'), throwsArgumentError);
      expect(() => keyBetween('a1', 'a1'), throwsArgumentError);
      expect(() => keyBetween('', null), throwsArgumentError);
      expect(() => keyBetween('A${'0' * 26}', null), throwsArgumentError);
      expect(() => keyBetween('a', null), throwsArgumentError);
      expect(() => keyBetween('1abc', null), throwsArgumentError);
      expect(() => keyBetween('a00', null), throwsArgumentError);
      expect(() => keyBetween('a0!', null), throwsArgumentError);
      expect(() => keyBetween(null, 'a0!'), throwsArgumentError);
    });
  });

  group('keysBetween / rebalance', () {
    test('counts', () {
      expect(keysBetween(null, null, 0), isEmpty);
      expect(keysBetween(null, null, 1), ['a0']);
      expect(() => keysBetween(null, null, -1), throwsRangeError);
    });

    test('append, prepend and middle are ascending and inside the bounds', () {
      final appended = keysBetween('a5', null, 70);
      _expectAscending(['a5', ...appended]);
      expect(appended, hasLength(70));

      final prepended = keysBetween(null, 'a5', 70);
      _expectAscending([...prepended, 'a5']);
      expect(prepended, hasLength(70));

      final inner = keysBetween('a0', 'a1', 40);
      _expectAscending(['a0', ...inner, 'a1']);
      expect(inner, hasLength(40));
    });

    test('rebalance gives short, unique, ascending keys', () {
      expect(rebalance(0), isEmpty);
      final keys = rebalance(1000);
      expect(keys, hasLength(1000));
      expect(keys.toSet(), hasLength(1000));
      _expectAscending(keys);
      expect(keys.map((k) => k.length).reduce(max), lessThanOrEqualTo(4));
    });
  });

  group('needsRebalance', () {
    test('triggers when keys grow beyond the limit', () {
      var upper = 'a1';
      const lower = 'a0';
      var guard = 0;
      while (!needsRebalance(upper) && guard++ < 1000) {
        upper = keyBetween(lower, upper);
      }
      expect(needsRebalance(upper), isTrue);
      expect(upper.length, maxKeyLength + 1);
      expect(needsRebalance('a0'), isFalse);
      expect(needsRebalance('a' * maxKeyLength), isFalse);
      expect(rebalance(3).any(needsRebalance), isFalse);
    });
  });

  group('compareOrder', () {
    test('orders by key, then by id', () {
      expect(compareOrder('a0', 'z', 'a1', 'a'), lessThan(0));
      expect(compareOrder('a1', 'a', 'a0', 'z'), greaterThan(0));
      expect(compareOrder('a0', 'a', 'a0', 'b'), lessThan(0));
      expect(compareOrder('a0', 'b', 'a0', 'a'), greaterThan(0));
      expect(compareOrder('a0', 'a', 'a0', 'a'), 0);
    });

    test('equal keys sort identically whatever the input order', () {
      final rows = [
        ('a0', 'id-3'),
        ('a1', 'id-1'),
        ('a0', 'id-1'),
        ('a0', 'id-2'),
        ('a1', 'id-0'),
      ];
      int cmp((String, String) x, (String, String) y) =>
          compareOrder(x.$1, x.$2, y.$1, y.$2);
      final expected = [...rows]..sort(cmp);
      final random = Random(7);
      for (var i = 0; i < 20; i++) {
        final shuffled = [...rows]..shuffle(random);
        expect(shuffled..sort(cmp), expected);
      }
      expect(expected.map((r) => '${r.$1}/${r.$2}'), [
        'a0/id-1',
        'a0/id-2',
        'a0/id-3',
        'a1/id-0',
        'a1/id-1',
      ]);
    });
  });

  test('10,000 random insertions keep the order (fixed seed)', () {
    final random = Random(20261201);
    final keys = <String>[];
    var longest = 0;
    for (var i = 0; i < 10000; i++) {
      final index = random.nextInt(keys.length + 1);
      final lower = index == 0 ? null : keys[index - 1];
      final upper = index == keys.length ? null : keys[index];
      final key = keyBetween(lower, upper);
      if (lower != null) expect(lower.compareTo(key), lessThan(0));
      if (upper != null) expect(key.compareTo(upper), lessThan(0));
      keys.insert(index, key);
      longest = max(longest, key.length);
    }
    _expectAscending(keys);
    expect(keys.toSet(), hasLength(10000));
    expect(longest, lessThan(maxKeyLength));
  });

  test('worst case: always inserting at the same spot stays correct', () {
    var upper = keyBetween(null, null);
    const lower = 'Zz';
    final keys = <String>[];
    for (var i = 0; i < 300; i++) {
      upper = keyBetween(lower, upper);
      keys.add(upper);
    }
    _expectAscending(keys.reversed.toList());
    expect(keys.last.compareTo(lower), greaterThan(0));
  });
}
