
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class UserService {
  final _db = FirebaseFirestore.instance;

  // Menyimpan data pengguna
  Future<void> saveUser() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('Pengguna belum login');
    }

    final data = UserModel(
      uid: user.uid,
      name: user.displayName ?? 'Pengguna',
      email: user.email ?? '',
    );

    await _db.collection('users').doc(user.uid).set(
      data.toMap(),
      SetOptions(merge: true),
    );
  }

  // Menyimpan foto profil
  Future<void> savePhoto(String uid, Uint8List photo) async {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Akses ditolak');
    }

    if (photo.lengthInBytes > 500 * 1024) {
      throw Exception('Ukuran foto maksimal 500 KB');
    }

    await _db.collection('users').doc(uid).set({
      'photoBase64': base64Encode(photo),
      'photoUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Memantau foto profil
  Stream<Uint8List?> watchPhoto(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
      (doc) {
        final data = doc.data()?['photoBase64'];

        if (data is! String || data.isEmpty) {
          return null;
        }

        return base64Decode(data);
      },
    );
  }

  // Menghapus foto profil
  Future<void> deletePhoto(String uid) async {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Akses ditolak');
    }

    await _db.collection('users').doc(uid).update({
      'photoBase64': FieldValue.delete(),
      'photoUpdatedAt': FieldValue.delete(),
    });
  }
}
