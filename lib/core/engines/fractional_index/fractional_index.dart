/// Fractional ordering keys (ENGINES §12, DNT-4).
///
/// A key is a base62 string: a variable-length integer part (its first
/// letter encodes the length) followed by a fractional part that never ends
/// in `0`. Keys compare correctly as plain strings, and [keyBetween] can
/// always produce a key between two neighbours, so reordering a list only
/// rewrites the moved item's key.
///
/// Algorithm after David Greenspan's "Implementing Fractional Indexing",
/// adapted to Dart. Sorting must always use [compareOrder] — `(key, id)` —
/// so equal keys from two devices still sort deterministically.
library;

const _digits =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
const _zero = '0';
const _smallestInteger = 'A00000000000000000000000000';
const _integerZero = 'a0';

/// Keys longer than this make the owning list a candidate for [rebalance]
/// (DNT-4: only that list is re-keyed).
const maxKeyLength = 50;

/// A key strictly between [lower] and [upper]. `null` means "no neighbour":
/// `keyBetween(null, null)` is the first key of an empty list,
/// `keyBetween(last, null)` appends, `keyBetween(null, first)` prepends.
///
/// Throws [ArgumentError] for invalid keys or when `lower >= upper`.
String keyBetween(String? lower, String? upper) {
  if (lower != null) _validateKey(lower);
  if (upper != null) _validateKey(upper);
  if (lower != null && upper != null && lower.compareTo(upper) >= 0) {
    throw ArgumentError('$lower >= $upper');
  }
  if (lower == null) {
    if (upper == null) return _integerZero;
    final integer = _integerPart(upper);
    final fraction = upper.substring(integer.length);
    if (integer == _smallestInteger) {
      return integer + _midpoint('', fraction);
    }
    if (integer.compareTo(upper) < 0) return integer;
    // Only the (invalid) smallest integer cannot be decremented.
    return _decrement(integer)!;
  }
  if (upper == null) {
    final integer = _integerPart(lower);
    final fraction = lower.substring(integer.length);
    final raised = _increment(integer);
    return raised ?? integer + _midpoint(fraction, null);
  }
  final lowerInteger = _integerPart(lower);
  final lowerFraction = lower.substring(lowerInteger.length);
  final upperInteger = _integerPart(upper);
  final upperFraction = upper.substring(upperInteger.length);
  if (lowerInteger == upperInteger) {
    return lowerInteger + _midpoint(lowerFraction, upperFraction);
  }
  final raised = _increment(lowerInteger);
  // lower < upper with different integer parts: lowerInteger is not the
  // largest integer, so it can be incremented.
  if (raised!.compareTo(upper) < 0) return raised;
  return lowerInteger + _midpoint(lowerFraction, null);
}

/// [count] ascending keys strictly between [lower] and [upper].
List<String> keysBetween(String? lower, String? upper, int count) {
  if (count < 0) throw RangeError.value(count, 'count');
  if (count == 0) return [];
  if (count == 1) return [keyBetween(lower, upper)];
  if (upper == null) {
    var key = keyBetween(lower, upper);
    final keys = [key];
    for (var i = 1; i < count; i++) {
      key = keyBetween(key, upper);
      keys.add(key);
    }
    return keys;
  }
  if (lower == null) {
    var key = keyBetween(lower, upper);
    final keys = [key];
    for (var i = 1; i < count; i++) {
      key = keyBetween(lower, key);
      keys.add(key);
    }
    return keys.reversed.toList();
  }
  final half = count ~/ 2;
  final middle = keyBetween(lower, upper);
  return [
    ...keysBetween(lower, middle, half),
    middle,
    ...keysBetween(middle, upper, count - half - 1),
  ];
}

/// Fresh, short, evenly spread keys for a whole list of [count] items — the
/// per-list re-keying of DNT-4.
List<String> rebalance(int count) => keysBetween(null, null, count);

/// True when [key] is long enough that its list should be re-keyed.
bool needsRebalance(String key) => key.length > maxKeyLength;

/// The only ordering used for sorted lists: `(sortKey, id)` (DNT-4). Equal
/// keys fall back to the id so the order is stable on every device and
/// independent of input order.
int compareOrder(String keyA, String idA, String keyB, String idB) {
  final byKey = keyA.compareTo(keyB);
  return byKey != 0 ? byKey : idA.compareTo(idB);
}

/// Midpoint of two fractional parts; [upper] `null` means 1.0. Neither may
/// end in `0` and `lower < upper` must hold.
String _midpoint(String lower, String? upper) {
  // Callers guarantee these; checked in debug runs only.
  assert(upper == null || lower.compareTo(upper) < 0, 'lower >= upper');
  assert(!lower.endsWith(_zero), 'lower ends in zero');
  assert(upper == null || !upper.endsWith(_zero), 'upper ends in zero');
  if (upper != null) {
    // Skip the common prefix (padding `lower` with zeros).
    var n = 0;
    while ((n < lower.length ? lower[n] : _zero) == upper[n]) {
      n++;
    }
    if (n > 0) {
      return upper.substring(0, n) +
          _midpoint(
            lower.length > n ? lower.substring(n) : '',
            upper.substring(n),
          );
    }
  }
  final digitLower = lower.isEmpty ? 0 : _digits.indexOf(lower[0]);
  final digitUpper = upper == null ? _digits.length : _digits.indexOf(upper[0]);
  if (digitUpper - digitLower > 1) {
    return _digits[((digitLower + digitUpper) / 2).round()];
  }
  if (upper != null && upper.length > 1) return upper.substring(0, 1);
  return _digits[digitLower] +
      _midpoint(lower.isEmpty ? '' : lower.substring(1), null);
}

int _integerLength(String head) {
  final code = head.codeUnitAt(0);
  if (head.compareTo('a') >= 0 && head.compareTo('z') <= 0) {
    return code - 'a'.codeUnitAt(0) + 2;
  }
  if (head.compareTo('A') >= 0 && head.compareTo('Z') <= 0) {
    return 'Z'.codeUnitAt(0) - code + 2;
  }
  throw ArgumentError('Invalid order key head: $head');
}

String _integerPart(String key) {
  final length = _integerLength(key[0]);
  if (length > key.length) throw ArgumentError('Invalid order key: $key');
  return key.substring(0, length);
}

void _validateKey(String key) {
  if (key.isEmpty) throw ArgumentError('Empty order key');
  if (key == _smallestInteger) throw ArgumentError('Invalid order key: $key');
  final integer = _integerPart(key);
  final fraction = key.substring(integer.length);
  if (fraction.endsWith(_zero)) throw ArgumentError('Invalid order key: $key');
  for (final char in key.split('')) {
    if (!_digits.contains(char)) {
      throw ArgumentError('Invalid character in order key: $key');
    }
  }
}

/// The next integer part, or `null` at the very top of the range.
String? _increment(String integer) {
  final head = integer[0];
  final digits = integer.substring(1).split('');
  var carry = true;
  for (var i = digits.length - 1; carry && i >= 0; i--) {
    final next = _digits.indexOf(digits[i]) + 1;
    if (next == _digits.length) {
      digits[i] = _zero;
    } else {
      digits[i] = _digits[next];
      carry = false;
    }
  }
  if (!carry) return head + digits.join();
  if (head == 'Z') return _integerZero;
  if (head == 'z') return null;
  final newHead = String.fromCharCode(head.codeUnitAt(0) + 1);
  if (newHead.compareTo('a') > 0) {
    digits.add(_zero);
  } else {
    digits.removeLast();
  }
  return newHead + digits.join();
}

/// The previous integer part, or `null` at the very bottom of the range.
String? _decrement(String integer) {
  final head = integer[0];
  final digits = integer.substring(1).split('');
  var borrow = true;
  for (var i = digits.length - 1; borrow && i >= 0; i--) {
    final previous = _digits.indexOf(digits[i]) - 1;
    if (previous == -1) {
      digits[i] = _digits[_digits.length - 1];
    } else {
      digits[i] = _digits[previous];
      borrow = false;
    }
  }
  if (!borrow) return head + digits.join();
  if (head == 'a') return 'Z${_digits[_digits.length - 1]}';
  if (head == 'A') return null;
  final newHead = String.fromCharCode(head.codeUnitAt(0) - 1);
  if (newHead.compareTo('Z') < 0) {
    digits.add(_digits[_digits.length - 1]);
  } else {
    digits.removeLast();
  }
  return newHead + digits.join();
}
