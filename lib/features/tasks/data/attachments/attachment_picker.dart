import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// A file the user chose, still in the picker's temporary place.
class PickedFile {
  const new({required this.path, required this.name});

  final String path;
  final String name;
}

/// Where new attachments come from (ROADMAP 1.3.2). The real thing opens the
/// camera, the gallery and the system file chooser; tests use a fake. A
/// cancelled picker returns an empty list.
abstract interface class AttachmentPicker {
  Future<List<PickedFile>> camera();

  Future<List<PickedFile>> gallery();

  Future<List<PickedFile>> files();
}

/// The Android implementation: `image_picker` for camera and gallery,
/// `file_picker` for any file. None of them needs a permission: the system
/// pickers hand over only what the user chose.
class SystemAttachmentPicker implements AttachmentPicker {
  new([ImagePicker? images]) : _images = images ?? ImagePicker();

  final ImagePicker _images;

  @override
  Future<List<PickedFile>> camera() async {
    final shot = await _images.pickImage(source: ImageSource.camera);
    return shot == null ? [] : [_fromXFile(shot)];
  }

  @override
  Future<List<PickedFile>> gallery() async => [
    for (final image in await _images.pickMultiImage()) _fromXFile(image),
  ];

  @override
  Future<List<PickedFile>> files() async => [
    for (final file in await FilePicker.pickFiles())
      if (file.path != null) PickedFile(path: file.path!, name: file.name),
  ];

  PickedFile _fromXFile(XFile file) => PickedFile(
    path: file.path,
    name: file.name.isEmpty ? file.path.split('/').last : file.name,
  );
}
