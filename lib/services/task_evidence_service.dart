import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_evidence_model.dart';

class TaskEvidenceService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> evidenceRef(
    String teamId,
    String taskId,
  ) {
    return _db
        .collection('teams')
        .doc(teamId)
        .collection('tasks')
        .doc(taskId)
        .collection('evidence')
        .doc('photo');
  }

  Stream<TaskEvidenceModel?> watchEvidence(String teamId, String taskId) {
    return evidenceRef(teamId, taskId).snapshots().map((doc) {
      final data = doc.data();

      return data == null ? null : TaskEvidenceModel.fromMap(data);
    });
  }

  Future<void> saveEvidence(
    String teamId,
    String taskId,
    Uint8List bytes,
  ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    if (bytes.isEmpty || bytes.length > 500 * 1024) {
      throw Exception('Ukuran foto maksimal 500 KB');
    }

    final evidence = TaskEvidenceModel(
      photo: base64Encode(bytes),
      uploadedBy: user.uid,
      uploadedAt: DateTime.now(),
    );

    await evidenceRef(teamId, taskId).set(evidence.toMap());
  }

  Future<void> deleteEvidence(String teamId, String taskId) async {
    await evidenceRef(teamId, taskId).delete();
  }
}
