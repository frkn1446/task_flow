/// Identifiers: UUID v7 generator (DATA_MODEL §1, ENGINES §0). Ordering keys
/// live in `core/engines/fractional_index`.
library;

import 'dart:math';

import 'package:task_flow/core/clock/clock.dart';

/// Source of new record ids.
abstract interface class IdGenerator {
  /// A new, globally unique id.
  String newId();
}

/// UUID version 7 generator (RFC 9562): 48-bit Unix millisecond timestamp,
/// version, 12 + 62 random bits. Ids sort by creation time, which keeps
/// SQLite primary keys append-friendly.
///
/// Ids from one generator are strictly increasing even when several are
/// created in the same millisecond or the clock steps backwards: the
/// timestamp never moves back and a 12-bit sequence (the `rand_a` field,
/// RFC 9562 §6.2 method 1) orders ids within a millisecond.
class UuidV7Generator implements IdGenerator {
  new(this._clock, {Random? random}) : _random = random ?? Random.secure();

  final Clock _clock;
  final Random _random;
  int _lastMs = -1;
  int _sequence = 0;

  @override
  String newId() {
    final now = _clock.now().millisecondsSinceEpoch;
    if (now > _lastMs) {
      _lastMs = now;
      // Start below half the range so a burst has room to count up.
      _sequence = _random.nextInt(0x800);
    } else {
      _sequence++;
      if (_sequence > 0xFFF) {
        // More than 4096 ids in one millisecond: borrow the next one.
        _lastMs++;
        _sequence = 0;
      }
    }
    return _format(_lastMs, _sequence);
  }

  String _format(int ms, int sequence) {
    final bytes = List<int>.filled(16, 0);
    for (var i = 0; i < 6; i++) {
      bytes[i] = (ms >> (8 * (5 - i))) & 0xFF;
    }
    bytes[6] = 0x70 | (sequence >> 8);
    bytes[7] = sequence & 0xFF;
    for (var i = 8; i < 16; i++) {
      bytes[i] = _random.nextInt(256);
    }
    bytes[8] = 0x80 | (bytes[8] & 0x3F);
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}

final _uuidV7 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

/// True when [id] has the canonical UUID v7 form.
bool isUuidV7(String id) => _uuidV7.hasMatch(id);

/// Milliseconds since the Unix epoch encoded in a UUID v7 [id].
int uuidV7Millis(String id) {
  if (!isUuidV7(id)) throw FormatException('Not a UUID v7', id);
  final hex = id.replaceAll('-', '').substring(0, 12);
  return int.parse(hex, radix: 16);
}
