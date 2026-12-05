/// What another app shared with task_flow (ROADMAP 4.6.1).
class SharedItem {
  const new({this.text, this.subject, this.imagePath});

  final String? text;
  final String? subject;

  /// A copy of the shared picture in the app's cache.
  final String? imagePath;

  static SharedItem? fromMap(Map<Object?, Object?>? map) {
    if (map == null) return null;
    String? clean(Object? v) {
      final s = v is String ? v.trim() : '';
      return s.isEmpty ? null : s;
    }

    final item = SharedItem(
      text: clean(map['text']),
      subject: clean(map['subject']),
      imagePath: clean(map['imagePath']),
    );
    return item.text == null && item.subject == null && item.imagePath == null
        ? null
        : item;
  }
}

/// The Inbox task a shared item becomes.
class SharedTask {
  const new({required this.title, this.notes, this.url});

  final String title;
  final String? notes;
  final String? url;
}

/// Longest title taken from shared text.
const sharedTitleMax = 80;

final _urlPattern = RegExp(r'https?://\S+', caseSensitive: false);

/// Title, notes and link of a shared item: a subject wins as title, else the
/// first line of the text (a bare link gets its host); the rest of the text
/// goes to the notes; a link in the text is kept as the task's link.
SharedTask sharedTask(SharedItem item, {required String imageTitle}) {
  final text = item.text ?? '';
  final url = _urlPattern.firstMatch(text)?.group(0);
  final firstLine = text.split(RegExp(r'\r?\n')).first.trim();
  var title = item.subject ?? firstLine;
  if (title.isEmpty || (item.subject == null && title == url)) {
    final host = url == null ? null : Uri.tryParse(url)?.host;
    title = host != null && host.isNotEmpty ? host : imageTitle;
  }
  if (title.length > sharedTitleMax) {
    title = '${title.substring(0, sharedTitleMax - 1).trimRight()}…';
  }
  final notes = text.isEmpty || text == title ? null : text;
  return SharedTask(title: title, notes: notes, url: url);
}
