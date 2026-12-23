import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Referensi koleksi tugas berdasarkan kelompok
  CollectionReference<Map<String, dynamic>> taskCollection(String teamId) {
    return _db.collection('teams').doc(teamId).collection('tasks');
  }

  // Membuat tugas baru
  Future<void> createTask({
    required String teamId,
    required String title,
    required String description,
    required String assignedTo,
    required String assignedName,
    required DateTime deadline,
    required String priority,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final ref = taskCollection(teamId).doc();

    final now = DateTime.now();

    final task = TaskModel(
      taskId: ref.id,
      title: title.trim(),
      description: description.trim(),
      assignedTo: assignedTo,
      assignedName: assignedName,
      deadline: deadline,
      priority: priority,
      status: 'pending',
      createdBy: user.uid,
      createdAt: now,
      updatedAt: now,
    );

    await ref.set(task.toMap());
  }

  // Mengambil daftar tugas secara realtime
  Stream<List<TaskModel>> watchTasks(String teamId) {
    return taskCollection(teamId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return TaskModel.fromMap(doc.data());
          }).toList();
        });
  }

  // Mengubah status tugas
  Future<void> updateStatus(String teamId, String taskId, String status) async {
    await taskCollection(teamId)
        .doc(taskId)
        .update({'status': status, 'updatedAt': Timestamp.now()});
  }

  // Mengubah informasi tugas
  Future<void> updateTask(
    String teamId,
    String taskId,
    Map<String, dynamic> data,
  ) async {
    await taskCollection(teamId)
        .doc(taskId)
        .update({...data, 'updatedAt': Timestamp.now()});
  }

  // Menghapus tugas
  Future<void> deleteTask(String teamId, String taskId) async {
    await taskCollection(teamId).doc(taskId).delete();
  }
}
