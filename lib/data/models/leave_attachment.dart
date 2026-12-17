import 'dart:typed_data';

const maxAttachmentBytes = 2 * 1024 * 1024;

const attachmentMimeTypes = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'pdf': 'application/pdf',
};

String? attachmentMimeFor(String fileName) {
  final dot = fileName.lastIndexOf('.');
  if (dot < 0 || dot == fileName.length - 1) {
    return null;
  }
  return attachmentMimeTypes[fileName.substring(dot + 1).toLowerCase()];
}

String safeAttachmentName(String fileName) {
  final cleaned = fileName
      .replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_')
      .replaceAll(RegExp(r'_+'), '_');
  final trimmed = cleaned.length > 80
      ? cleaned.substring(cleaned.length - 80)
      : cleaned;
  return trimmed.isEmpty || trimmed.startsWith('.') ? 'file$trimmed' : trimmed;
}

class LeaveAttachment {
  const LeaveAttachment({
    required this.name,
    required this.bytes,
    required this.mimeType,
  });

  final String name;
  final Uint8List bytes;
  final String mimeType;

  int get size => bytes.length;

  bool get isImage => mimeType.startsWith('image/');
}
