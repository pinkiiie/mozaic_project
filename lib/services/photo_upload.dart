import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

const String uploadedMediaPrefix = 'b64:';

/// Opens the device/browser gallery and returns a portable mediaId ('b64:<base64>')
/// that works identically on Web, Android, iOS, macOS, and Windows.
Future<String?> pickUserPhotoAsMediaId({
  double maxWidth = 720,
  int imageQuality = 76,
}) async {
  try {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxWidth,
      maxHeight: maxWidth,
      imageQuality: imageQuality,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;
    return '$uploadedMediaPrefix${base64Encode(bytes)}';
  } catch (_) {
    return null;
  }
}

bool isUploadedMedia(String mediaId) => mediaId.startsWith(uploadedMediaPrefix);

Uint8List? decodeUploadedMedia(String mediaId) {
  if (!isUploadedMedia(mediaId)) return null;
  try {
    return base64Decode(mediaId.substring(uploadedMediaPrefix.length));
  } catch (_) {
    return null;
  }
}
