/// A piece of a text: plain, or a web address that is shown as a link.
typedef TextPart = ({String text, bool isLink});

final _address = RegExp(r'(?:https?://|www\.)[^\s<>"]+', caseSensitive: false);

/// Characters a sentence puts after an address without meaning them as
/// part of it.
const _trailing = '.,;:!?)]}\'"”’';

/// Splits [text] into plain parts and web addresses (DESIGN §3.9: URLs in a
/// note become links). Punctuation that ends a sentence stays outside the
/// link; a bracket stays inside only when the address opened it.
List<TextPart> linkify(String text) {
  final parts = <TextPart>[];
  var cursor = 0;
  for (final match in _address.allMatches(text)) {
    var end = match.end;
    while (_trailing.contains(text[end - 1])) {
      final char = text[end - 1];
      final opener = switch (char) {
        ')' => '(',
        ']' => '[',
        '}' => '{',
        _ => null,
      };
      if (opener != null) {
        final inside = text.substring(match.start, end);
        if (opener.allMatches(inside).length >=
            char.allMatches(inside).length) {
          break;
        }
      }
      end--;
    }
    if (match.start > cursor) {
      parts.add((text: text.substring(cursor, match.start), isLink: false));
    }
    parts.add((text: text.substring(match.start, end), isLink: true));
    cursor = end;
  }
  if (cursor < text.length) {
    parts.add((text: text.substring(cursor), isLink: false));
  }
  return parts;
}

/// The address to open for a link part: `www.` gets `https://`.
String linkTarget(String address) =>
    address.toLowerCase().startsWith('www.') ? 'https://$address' : address;
