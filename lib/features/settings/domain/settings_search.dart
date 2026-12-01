/// Lower-cases [text] for forgiving Turkish search: `İ`/`I`/`ı` all become
/// `i`, and the letters ç ğ ö ş ü match their plain Latin forms, so "gun"
/// finds "Gün" and "ISIK" finds "ışık".
String normalizeForSearch(String text) {
  const map = {
    'İ': 'i',
    'I': 'i',
    'ı': 'i',
    'Ç': 'c',
    'ç': 'c',
    'Ğ': 'g',
    'ğ': 'g',
    'Ö': 'o',
    'ö': 'o',
    'Ş': 's',
    'ş': 's',
    'Ü': 'u',
    'ü': 'u',
  };
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(map[char] ?? char.toLowerCase());
  }
  return buffer.toString();
}

/// True when every word of [query] occurs in at least one of [fields]
/// (after [normalizeForSearch]). An empty query matches everything.
bool matchesSearch(Iterable<String> fields, String query) {
  final words = normalizeForSearch(query)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return true;
  final haystack = fields.map(normalizeForSearch).toList();
  return words.every((word) => haystack.any((field) => field.contains(word)));
}
