import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'models/leave_attachment.dart';

sealed class PickResult {
  const PickResult();
}

final class PickCancelled extends PickResult {
  const PickCancelled();
}

final class PickTooLarge extends PickResult {
  const PickTooLarge();
}

final class PickUnsupported extends PickResult {
  const PickUnsupported();
}

final class Picked extends PickResult {
  const Picked(this.attachment);

  final LeaveAttachment attachment;
}

abstract interface class AttachmentPicker {
  Future<PickResult> takePhoto();
  Future<PickResult> chooseFile();
}

class DeviceAttachmentPicker implements AttachmentPicker {
  DeviceAttachmentPicker({ImagePicker? images})
    : _images = images ?? ImagePicker();

  final ImagePicker _images;

  @override
  Future<PickResult> takePhoto() async {
    final photo = await _images.pickImage(
      source: ImageSource.camera,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 75,
    );
    if (photo == null) {
      return const PickCancelled();
    }
    final name = photo.name.contains('.') ? photo.name : '${photo.name}.jpg';
    return _accept(
      name,
      await photo.length(),
      photo.readAsBytes,
      photo.mimeType ?? attachmentMimeFor(name) ?? 'image/jpeg',
    );
  }

  @override
  Future<PickResult> chooseFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: attachmentMimeTypes.keys.toList(),
    );
    if (file == null) {
      return const PickCancelled();
    }
    final mime = attachmentMimeFor(file.name);
    if (mime == null) {
      return const PickUnsupported();
    }
    return _accept(
      file.name,
      file.lengthSync() ?? await file.length(),
      file.readAsBytes,
      mime,
    );
  }

  Future<PickResult> _accept(
    String name,
    int? length,
    Future<List<int>> Function() read,
    String mime,
  ) async {
    if (!attachmentMimeTypes.containsValue(mime)) {
      return const PickUnsupported();
    }
    if (length != null && length > maxAttachmentBytes) {
      return const PickTooLarge();
    }
    final bytes = await read();
    if (bytes.length > maxAttachmentBytes) {
      return const PickTooLarge();
    }
    return Picked(
      LeaveAttachment(
        name: name,
        bytes: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
        mimeType: mime,
      ),
    );
  }
}

final attachmentPickerProvider = Provider<AttachmentPicker>((ref) {
  return DeviceAttachmentPicker();
});
