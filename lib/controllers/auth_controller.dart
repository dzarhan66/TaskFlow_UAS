import 'dart:async';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final isLoading = false.obs;
  final firebaseUser = Rxn<User>();

  StreamSubscription<User?>? _authSubscription;

  bool get isLoggedIn => firebaseUser.value != null;

  @override
  void onInit() {
    super.onInit();

    firebaseUser.value = _authService.currentUser;

    _authSubscription =
        _authService.authStateChanges.asyncMap((user) async {
      await _authService.syncToken(user);
      return user;
    }).listen((user) {
      firebaseUser.value = user;
    }, onError: (Object error) {
      firebaseUser.value = _authService.currentUser;
      Get.snackbar('Gagal', 'Sinkronisasi token gagal');
    });
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      await _authService.register(
        name: name,
        email: email,
        password: password,
      );

      firebaseUser.value = _authService.currentUser;

      Get.snackbar(
        'Berhasil',
        'Pendaftaran akun berhasil',
      );

      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Gagal', errorMessage(e.code));
      return false;
    } catch (_) {
      Get.snackbar('Gagal', 'Penyimpanan token gagal');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      await _authService.login(
        email: email,
        password: password,
      );

      firebaseUser.value = _authService.currentUser;

      Get.snackbar(
        'Berhasil',
        'Login berhasil',
      );

      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Gagal', errorMessage(e.code));
      return false;
    } catch (_) {
      Get.snackbar('Gagal', 'Penyimpanan token gagal');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Logout
  Future<bool> logout() async {
    try {
      await _authService.logout();

      firebaseUser.value = null;

      Get.snackbar(
        'Berhasil',
        'Anda telah keluar',
      );

      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Gagal', errorMessage(e.code));
      return false;
    } catch (_) {
      Get.snackbar('Gagal', 'Logout gagal');
      return false;
    }
  }

  // Pesan error Firebase
  String errorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar';

      case 'invalid-email':
        return 'Format email tidak valid';

      case 'weak-password':
        return 'Password terlalu lemah';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah';

      case 'network-request-failed':
        return 'Periksa koneksi internet';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti';

      default:
        return 'Terjadi kesalahan. Silakan coba lagi';
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}