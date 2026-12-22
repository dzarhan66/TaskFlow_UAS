import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/media_service.dart';

class MediaController extends GetxController {
  final MediaService _service = MediaService();

  final isLoading = false.obs;

  Future<Uint8List?> pickPhoto(ImageSource source) async {
    if (isLoading.value) return null;

    try {
      isLoading.value = true;

      return await _service.pickImage(source);
    } on PlatformException catch (e) {
      Get.snackbar(
        'Akses Foto Gagal',
        'Periksa izin kamera atau galeri: ${e.message ?? e.code}',
      );

      return null;
    } catch (e) {
      if (e.toString().contains('camera_permanently_denied')) {
        Get.defaultDialog(
          title: 'Izin Kamera',
          middleText:
              'Izin kamera dinonaktifkan. Aktifkan melalui pengaturan perangkat.',
          textCancel: 'Batal',
          textConfirm: 'Pengaturan',
          onConfirm: () async {
            Get.back();
            await openAppSettings();
          },
        );
      } else if (e.toString().contains('camera_denied')) {
        Get.snackbar(
          'Izin Ditolak',
          'Izinkan akses kamera untuk mengambil foto.',
        );
      } else {
        Get.snackbar(
          'Gagal',
          'Foto tidak dapat dibuka.',
        );
      }

      return null;
    } finally {
      isLoading.value = false;
    }
  }
}