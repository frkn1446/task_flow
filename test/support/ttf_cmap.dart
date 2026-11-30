import 'dart:typed_data';

/// Returns the Unicode code points mapped to a real glyph by a TrueType
/// font's `cmap` table (subtable formats 4 and 12, Windows platform).
///
/// Test helper only: enough to verify glyph coverage of embedded fonts.
Set<int> cmapCodePoints(ByteData font) {
  final cmap = _tableOffset(font, 'cmap');
  final subtableCount = font.getUint16(cmap + 2);
  int? format4;
  int? format12;
  for (var i = 0; i < subtableCount; i++) {
    final record = cmap + 4 + i * 8;
    final platform = font.getUint16(record);
    final encoding = font.getUint16(record + 2);
    final offset = cmap + font.getUint32(record + 4);
    if (platform != 3) continue;
    final format = font.getUint16(offset);
    if (encoding == 10 && format == 12) format12 = offset;
    if (encoding == 1 && format == 4) format4 = offset;
  }
  if (format12 != null) return _format12(font, format12);
  if (format4 != null) return _format4(font, format4);
  throw StateError('No Unicode cmap subtable (format 4/12) found');
}

int _tableOffset(ByteData font, String tag) {
  final tableCount = font.getUint16(4);
  for (var i = 0; i < tableCount; i++) {
    final record = 12 + i * 16;
    final name = String.fromCharCodes([
      for (var j = 0; j < 4; j++) font.getUint8(record + j),
    ]);
    if (name == tag) return font.getUint32(record + 8);
  }
  throw StateError('Table $tag not found');
}

Set<int> _format12(ByteData font, int offset) {
  final groups = font.getUint32(offset + 12);
  final result = <int>{};
  for (var i = 0; i < groups; i++) {
    final group = offset + 16 + i * 12;
    final start = font.getUint32(group);
    final end = font.getUint32(group + 4);
    final startGlyph = font.getUint32(group + 8);
    for (var c = start; c <= end; c++) {
      if (startGlyph + (c - start) != 0) result.add(c);
    }
  }
  return result;
}

Set<int> _format4(ByteData font, int offset) {
  final segCount = font.getUint16(offset + 6) ~/ 2;
  final endCodes = offset + 14;
  final startCodes = endCodes + segCount * 2 + 2;
  final idDeltas = startCodes + segCount * 2;
  final idRangeOffsets = idDeltas + segCount * 2;
  final result = <int>{};
  for (var s = 0; s < segCount; s++) {
    final end = font.getUint16(endCodes + s * 2);
    final start = font.getUint16(startCodes + s * 2);
    final delta = font.getUint16(idDeltas + s * 2);
    final rangeOffsetPos = idRangeOffsets + s * 2;
    final rangeOffset = font.getUint16(rangeOffsetPos);
    for (var c = start; c <= end && c != 0xFFFF; c++) {
      var glyph = 0;
      if (rangeOffset == 0) {
        glyph = (c + delta) & 0xFFFF;
      } else {
        final address = rangeOffsetPos + rangeOffset + 2 * (c - start);
        final raw = font.getUint16(address);
        if (raw != 0) glyph = (raw + delta) & 0xFFFF;
      }
      if (glyph != 0) result.add(c);
    }
  }
  return result;
}
