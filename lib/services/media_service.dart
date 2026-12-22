
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();

  Future<Uint8List?> pickImage(ImageSource source) async {
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        source == ImageSource.camera) {
      final status = await Permission.camera.request();

      if (status.isPermanentlyDenied) {
        throw Exception('camera_permanently_denied');
      }

      if (!status.isGranted) {
        throw Exception('camera_denied');
      }
    }

    final image = await _picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 65,
    );

    if (image == null) return null;

    return await image.readAsBytes();
  }
}
