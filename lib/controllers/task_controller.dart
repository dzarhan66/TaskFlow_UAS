import 'dart:async';

import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import 'team_controller.dart';

import 'package:flutter/foundation.dart';

class TaskController extends GetxController {
  final TaskService _service = TaskService();
  final TeamController _team = Get.find<TeamController>();

  final isLoading = false.obs;
  final isLoadingTasks = false.obs;
  final loadError = ''.obs;
  final tasks = <TaskModel>[].obs;

  StreamSubscription<List<TaskModel>>? _subscription;
  late Worker _teamWorker;

  String get currentUid => FirebaseAuth.instance.currentUser?.uid ?? '';

  bool get isAdmin => _team.isAdmin;

  void loadTasks() {
    _subscription?.cancel();

    tasks.clear();
    loadError.value = '';
    isLoadingTasks.value = false;

    final id = _team.teamId.value;

    if (id.isEmpty || currentUid.isEmpty) return;

    isLoadingTasks.value = true;

    _subscription = _service
        .watchTasks(id)
        .listen(
          (data) {
            if (_team.teamId.value != id) return;

            tasks.assignAll(data);
            isLoadingTasks.value = false;
          },
          onError: (error) {
            if (_team.teamId.value != id) return;

            tasks.clear();
            isLoadingTasks.value = false;
            loadError.value = 'Gagal memuat tugas: $error';
          },
        );
  }

  Future<bool> createTask({
    required String title,
    required String description,
    required String assignedTo,
    required String assignedName,
    required DateTime deadline,
    required String priority,
  }) async {
    if (!isAdmin || _team.teamId.value.isEmpty) {
      Get.snackbar('Akses Ditolak', 'Hanya Admin dapat membuat tugas');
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
    } catch (e, stackTrace) {
      debugPrint('ERROR SIMPAN TUGAS: $e');
      debugPrintStack(stackTrace: stackTrace);

      Get.snackbar('Gagal', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeStatus(TaskModel task, String status) async {
    if (!isAdmin && task.assignedTo != currentUid) {
      Get.snackbar('Akses Ditolak', 'Bukan tugas milikmu');
      return;
    }

    if (isLoading.value ||
        _team.teamId.value.isEmpty ||
        !tasks.any((t) => t.taskId == task.taskId)) {
      return;
    }

    try {
      isLoading.value = true;

      await _service.updateStatus(_team.teamId.value, task.taskId, status);

      Get.snackbar('Berhasil', 'Status tugas diperbarui');
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> editTask(TaskModel task, Map<String, dynamic> data) async {
    if (!isAdmin ||
        isLoading.value ||
        !tasks.any((t) => t.taskId == task.taskId)) {
      return false;
    }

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

  Future<bool> deleteTask(TaskModel task) async {
    if (!isAdmin ||
        isLoading.value ||
        !tasks.any((t) => t.taskId == task.taskId)) {
      return false;
    }

    try {
      isLoading.value = true;

      await _service.deleteTask(_team.teamId.value, task.taskId);

      Get.snackbar('Berhasil', 'Tugas berhasil dihapus');
      return true;
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  int get totalTasks => tasks.length;

  int get completedTasks => tasks.where((t) => t.status == 'completed').length;

  int get inProgressTasks =>
      tasks.where((t) => t.status == 'in_progress').length;

  int get pendingTasks => tasks.where((t) => t.status == 'pending').length;

  @override
  void onInit() {
    super.onInit();
    _teamWorker = ever(_team.teamId, (_) => loadTasks());
    loadTasks();
  }

  @override
  void onClose() {
    _teamWorker.dispose();
    _subscription?.cancel();
    super.onClose();
  }
}
