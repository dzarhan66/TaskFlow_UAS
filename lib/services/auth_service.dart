import 'package:firebase_auth/firebase_auth.dart';
import 'secure_storage_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SecureStorageService _storage = SecureStorageService();

  // Pengguna yang sedang login
  User? get currentUser => _auth.currentUser;

  // Memantau perubahan pengguna dan token
  Stream<User?> get authStateChanges =>
      _auth.idTokenChanges();

  // Menyimpan atau menghapus token
  Future<void> syncToken(User? user) async {
    if (user == null) {
      await _storage.deleteToken();
      return;
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw StateError('Token tidak tersedia');
    }

    await _storage.saveToken(token);
  }

  // Register
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential =
        await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(name.trim());

    await syncToken(credential.user);

    return credential;
  }

  // Login
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final credential =
        await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await syncToken(credential.user);

    return credential;
  }

  // Membaca token tersimpan
  Future<String?> getToken() async {
    return await _storage.getToken();
  }

  // Logout
  Future<void> logout() async {
    await _storage.deleteToken();
    await _auth.signOut();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }
}