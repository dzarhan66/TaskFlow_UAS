
import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../services/user_service.dart';
import 'media_controller.dart';

class ProfileController extends GetxController {
  final media = Get.find<MediaController>();
  final _service = UserService();

  final photo = Rxn<Uint8List>();
  final isSaving = false.obs;

  StreamSubscription<User?>? _subscription;
  StreamSubscription<Uint8List?>? _photoSubscription;

  String? _uid;

  @override
  void onInit() {
    super.onInit();

    _subscription = FirebaseAuth.instance
        .authStateChanges()
        .listen((user) {
      loadPhoto(user?.uid);
    });
  }

  // Memuat foto sesuai akun
  void loadPhoto(String? uid) {
    _photoSubscription?.cancel();

    _uid = uid;
    photo.value = null;

    if (uid == null) return;

    _photoSubscription = _service.watchPhoto(uid).listen(
      (data) {
        if (_uid == uid &&
            FirebaseAuth.instance.currentUser?.uid == uid) {
          photo.value = data;
        }
      },
      onError: (Object error) {
        if (_uid == uid &&
            FirebaseAuth.instance.currentUser?.uid == uid) {
          Get.snackbar('Gagal', 'Foto profil gagal dimuat');
        }
      },
    );
  }

  // Mengubah foto profil
  Future<void> changePhoto(ImageSource source) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null || isSaving.value) return;

    try {
      isSaving.value = true;

      final result = await media.pickPhoto(source);

      if (result == null ||
          FirebaseAuth.instance.currentUser?.uid != uid) {
        return;
      }

      if (result.lengthInBytes > 500 * 1024) {
        Get.snackbar(
          'Gagal',
          'Ukuran foto maksimal 500 KB',
        );
        return;
      }

      await _service.savePhoto(uid, result);

      if (FirebaseAuth.instance.currentUser?.uid == uid) {
        photo.value = result;

        Get.snackbar(
          'Berhasil',
          'Foto profil berhasil disimpan',
        );
      }
    } catch (e) {
      if (FirebaseAuth.instance.currentUser?.uid == uid) {
        Get.snackbar('Gagal', 'Foto profil gagal disimpan');
      }
    } finally {
      isSaving.value = false;
    }
  }

  // Menghapus foto profil
  Future<void> removePhoto() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null || isSaving.value) return;

    try {
      isSaving.value = true;

      await _service.deletePhoto(uid);

      if (FirebaseAuth.instance.currentUser?.uid == uid) {
        photo.value = null;

        Get.snackbar(
          'Berhasil',
          'Foto profil berhasil dihapus',
        );
      }
    } catch (e) {
      if (FirebaseAuth.instance.currentUser?.uid == uid) {
        Get.snackbar('Gagal', 'Foto profil gagal dihapus');
      }
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _photoSubscription?.cancel();
    super.onClose();
  }
}
