import 'dart:async';

import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import 'team_controller.dart';

class TaskController extends GetxController {
  final TaskService _service = TaskService();
  final TeamController _team = Get.find<TeamController>();

  final isLoading = false.obs;
  final tasks = <TaskModel>[].obs;

  StreamSubscription<List<TaskModel>>? _subscription;

  String get currentUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  bool get isAdmin => _team.isAdmin;

  // Memuat tugas kelompok secara realtime
  void loadTasks() {
    final id = _team.teamId.value;

    if (id.isEmpty) return;

    _subscription?.cancel();

    _subscription = _service
        .watchTasks(id)
        .listen(
          (data) {
            tasks.assignAll(data);
          },
          onError: (error) {
            Get.snackbar('Gagal', 'Tidak dapat memuat tugas: $error');
          },
        );
  }

  // Membuat tugas khusus Admin
  Future<bool> createTask({
    required String title,
    required String description,
    required String assignedTo,
    required String assignedName,
    required DateTime deadline,
    required String priority,
  }) async {
    if (!isAdmin) {
      Get.snackbar('Akses Ditolak', 'Hanya Admin yang dapat membuat tugas');
      return false;
    }

    if (isLoading.value) return false;

    try {
      isLoading.value = true;

      await _service.createTask(
        teamId: _team.teamId.value,
        title: title,
        description: description,
        assignedTo: assignedTo,
        assignedName: assignedName,
        deadline: deadline,
        priority: priority,
      );

      Get.snackbar('Berhasil', 'Tugas berhasil ditambahkan');

      return true;
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Mengubah status tugas
  Future<void> changeStatus(TaskModel task, String status) async {
    if (!isAdmin && task.assignedTo != currentUid) {
      Get.snackbar(
        'Akses Ditolak',
        'Kamu hanya dapat mengubah status tugas sendiri',
      );
      return;
    }

    try {
      await _service.updateStatus(_team.teamId.value, task.taskId, status);

      Get.snackbar('Berhasil', 'Status tugas diperbarui');
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
    }
  }

  // Mengedit tugas khusus Admin
  Future<bool> editTask(TaskModel task, Map<String, dynamic> data) async {
    if (!isAdmin) return false;

    try {
      isLoading.value = true;

      await _service.updateTask(_team.teamId.value, task.taskId, data);

      Get.snackbar('Berhasil', 'Tugas berhasil diperbarui');

      return true;
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Menghapus tugas khusus Admin
  Future<bool> deleteTask(TaskModel task) async {
    if (!isAdmin) return false;

    try {
      await _service.deleteTask(_team.teamId.value, task.taskId);

      Get.snackbar('Berhasil', 'Tugas berhasil dihapus');

      return true;
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
      return false;
    }
  }

  // Ringkasan tugas
  int get totalTasks => tasks.length;

  int get completedTasks =>
      tasks.where((task) => task.status == 'completed').length;

  int get inProgressTasks =>
      tasks.where((task) => task.status == 'in_progress').length;

  int get pendingTasks =>
      tasks.where((task) => task.status == 'pending').length;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
