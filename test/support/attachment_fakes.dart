import 'dart:io';

import 'package:task_flow/features/tasks/data/attachments/attachment_picker.dart';
import 'package:task_flow/features/tasks/data/attachments/external_opener.dart';
import 'package:task_flow/features/tasks/data/attachments/image_shrinker.dart';

/// A picker that returns what the test queued, once per call.
class FakeAttachmentPicker implements AttachmentPicker {
  final List<List<PickedFile>> cameraQueue = [];
  final List<List<PickedFile>> galleryQueue = [];
  final List<List<PickedFile>> filesQueue = [];

  /// When set, every pick throws it.
  Exception? failWith;

  Future<List<PickedFile>> _next(List<List<PickedFile>> queue) async {
    if (failWith != null) throw failWith!;
    return queue.isEmpty ? [] : queue.removeAt(0);
  }

  @override
  Future<List<PickedFile>> camera() => _next(cameraQueue);

  @override
  Future<List<PickedFile>> gallery() => _next(galleryQueue);

  @override
  Future<List<PickedFile>> files() => _next(filesQueue);
}

/// Records what was handed to other apps; each call answers [result].
class FakeExternalOpener implements ExternalOpener {
  bool result = true;
  bool throwOnOpen = false;
  final List<(String path, String mime)> openedFiles = [];
  final List<Uri> openedUrls = [];

  @override
  Future<bool> openFile(String path, {required String mime}) async {
    if (throwOnOpen) throw StateError('no handler');
    openedFiles.add((path, mime));
    return result;
  }

  @override
  Future<bool> openUrl(Uri uri) async {
    if (throwOnOpen) throw StateError('no browser');
    openedUrls.add(uri);
    return result;
  }
}

/// A shrinker that "shrinks" by writing [bytes] to a new file (or returns
/// `null` when [bytes] is null, like a format it cannot shrink).
class FakeImageShrinker implements ImageShrinker {
  List<int>? bytes = const [1, 2, 3];
  Exception? failWith;
  final List<String> calls = [];

  @override
  Future<File?> shrink(String path, {required String extension}) async {
    calls.add(path);
    if (failWith != null) throw failWith!;
    final data = bytes;
    if (data == null) return null;
    final out = File('$path.shrunk.$extension');
    await out.writeAsBytes(data);
    return out;
  }
}
