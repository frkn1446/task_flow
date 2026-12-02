import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;

/// Longest side photos are scaled down to, and the JPEG quality (DECISIONS
/// X7: photos are shrunk automatically, the setting turns it off).
const shrinkMaxEdge = 1920;
const shrinkQuality = 85;

/// Makes photos smaller before they are stored (ROADMAP 1.3.2).
abstract interface class ImageShrinker {
  /// A smaller copy of the image at [path] written to a new temporary file,
  /// or `null` when shrinking does not help (not a shrinkable format, no
  /// saving, or the encoder failed): the caller then keeps the original.
  Future<File?> shrink(String path, {required String extension});
}

/// Shrinks with `flutter_image_compress` (Android's own encoders).
class SystemImageShrinker implements ImageShrinker {
  const new();

  static const Map<String, CompressFormat> _formats = {
    'jpg': CompressFormat.jpeg,
    'jpeg': CompressFormat.jpeg,
    'png': CompressFormat.png,
    'webp': CompressFormat.webp,
    'heic': CompressFormat.jpeg,
    'heif': CompressFormat.jpeg,
  };

  @override
  Future<File?> shrink(String path, {required String extension}) async {
    final format = _formats[extension];
    if (format == null) return null;
    final bytes = await FlutterImageCompress.compressWithFile(
      path,
      minHeight: shrinkMaxEdge,
      quality: shrinkQuality,
      format: format,
    );
    if (bytes == null) return null;
    if (bytes.length >= await File(path).length()) return null;
    final out = File(
      p.join(
        Directory.systemTemp.path,
        'shrunk_${DateTime.now().microsecondsSinceEpoch}.$extension',
      ),
    );
    await out.writeAsBytes(bytes);
    return out;
  }
}
