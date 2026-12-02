import 'package:path/path.dart' as p;
import 'package:task_flow/features/tasks/domain/attachment.dart';

/// Media types of the extensions the app knows by name; everything else is
/// `application/octet-stream`. Enough for choosing a thumbnail and for the
/// "open with" hint, no network or package involved.
const _mimeByExtension = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'webp': 'image/webp',
  'gif': 'image/gif',
  'bmp': 'image/bmp',
  'heic': 'image/heic',
  'heif': 'image/heif',
  'pdf': 'application/pdf',
  'txt': 'text/plain',
  'md': 'text/markdown',
  'csv': 'text/csv',
  'json': 'application/json',
  'zip': 'application/zip',
  'doc': 'application/msword',
  'docx':
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xls': 'application/vnd.ms-excel',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'ppt': 'application/vnd.ms-powerpoint',
  'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'mp3': 'audio/mpeg',
  'mp4': 'video/mp4',
};

/// The lower-case extension of [fileName] without the dot ("" if none).
String extensionOf(String fileName) {
  final ext = p.extension(fileName);
  return ext.isEmpty ? '' : ext.substring(1).toLowerCase();
}

/// Media type guessed from the extension of [fileName].
String mimeOf(String fileName) =>
    _mimeByExtension[extensionOf(fileName)] ?? 'application/octet-stream';

/// Whether [mime] is a photo the app can draw itself.
bool isDrawableImage(String mime) => const {
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/gif',
  'image/bmp',
}.contains(mime);

/// [AttachmentKind.image] for any `image/*` type, else [AttachmentKind.file].
AttachmentKind kindOf(String mime) =>
    mime.startsWith('image/') ? AttachmentKind.image : AttachmentKind.file;

/// "1,2 MB" style size for the file tiles.
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${_one(kb)} KB';
  final mb = kb / 1024;
  if (mb < 1024) return '${_one(mb)} MB';
  return '${_one(mb / 1024)} GB';
}

String _one(double value) =>
    (value >= 100 ? value.round().toString() : value.toStringAsFixed(1))
        .replaceAll('.', ',');
