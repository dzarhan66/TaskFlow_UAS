import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../models/task_model.dart';
import '../models/task_evidence_model.dart';
import '../services/task_evidence_service.dart';
import 'media_controller.dart';
import 'team_controller.dart';
import 'task_controller.dart';

class TaskEvidenceController extends GetxController {
  final _service = TaskEvidenceService();
  final _media = Get.find<MediaController>();
  final _team = Get.find<TeamController>();
  final _task = Get.find<TaskController>();

  final isLoading = false.obs;

  bool canManage(TaskModel item) {
    return _team.teamId.value.isNotEmpty &&
        _task.currentUid.isNotEmpty &&
        _task.tasks.any((t) => t.taskId == item.taskId) &&
        (_team.isAdmin || item.assignedTo == _task.currentUid);
  }

  Stream<TaskEvidenceModel?> watchEvidence(String teamId, String taskId) {
    return _service.watchEvidence(teamId, taskId);
  }

  Future<void> uploadEvidence(TaskModel item, ImageSource source) async {
    if (!canManage(item) || isLoading.value) return;

    final teamId = _team.teamId.value;
    final uid = _task.currentUid;

    try {
      isLoading.value = true;

      final bytes = await _media.pickPhoto(source);

      if (bytes == null) return;

      if (_team.teamId.value != teamId ||
          _task.currentUid != uid ||
          !canManage(item)) {
        return;
      }

      await _service.saveEvidence(teamId, item.taskId, bytes);

      Get.snackbar('Berhasil', 'Foto bukti tugas berhasil disimpan');
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteEvidence(TaskModel item) async {
    if (!canManage(item) || isLoading.value) return;

    try {
      isLoading.value = true;

      await _service.deleteEvidence(_team.teamId.value, item.taskId);

      Get.snackbar('Berhasil', 'Foto bukti berhasil dihapus');
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
