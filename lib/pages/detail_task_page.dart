import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/task_controller.dart';
import '../models/task_model.dart';
import '../utils/app_colors.dart';

class DetailTaskPage extends StatelessWidget {
  const DetailTaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    final task = Get.find<TaskController>();
    final taskId = Get.arguments?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Tugas')),
      body: Obx(() {
        if (task.isLoadingTasks.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (task.loadError.value.isNotEmpty) {
          return Center(child: Text(task.loadError.value));
        }

        final items = task.tasks.where((item) => item.taskId == taskId);

        if (items.isEmpty) {
          return const Center(child: Text('Tugas tidak ditemukan'));
        }

        final item = items.first;
        final isAdmin = task.isAdmin;
        final loading = task.isLoading.value;

        final canUpdate = isAdmin || item.assignedTo == task.currentUid;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),

                        const SizedBox(height: 20),

                        infoItem(
                          'Deskripsi',
                          item.description,
                          Icons.description_outlined,
                        ),

                        infoItem(
                          'Penanggung Jawab',
                          item.assignedName,
                          Icons.person_outline,
                        ),

                        infoItem(
                          'Deadline',
                          dateText(item.deadline),
                          Icons.calendar_month,
                        ),

                        infoItem(
                          'Prioritas',
                          priorityText(item.priority),
                          Icons.flag_outlined,
                        ),

                        infoItem(
                          'Status',
                          statusText(item.status),
                          Icons.assignment_outlined,
                        ),

                        if (item.isOverdue)
                          const Text(
                            'Tugas melewati deadline!',
                            style: TextStyle(
                              color: AppColors.danger,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (canUpdate)
                  ElevatedButton.icon(
                    onPressed: loading
                        ? null
                        : () => changeStatus(context, task, item),
                    icon: const Icon(Icons.update),
                    label: const Text('Ubah Status'),
                  ),

                if (isAdmin) ...[
                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: loading
                        ? null
                        : () => editTask(context, task, item),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Tugas'),
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: loading
                        ? null
                        : () => deleteTask(context, task, item),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus Tugas'),
                  ),
                ],

                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget infoItem(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(color: AppColors.text, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String statusText(String status) {
    switch (status) {
      case 'completed':
        return 'Selesai';
      case 'in_progress':
        return 'Dalam Proses';
      default:
        return 'Belum Selesai';
    }
  }

  String priorityText(String priority) {
    switch (priority) {
      case 'high':
        return 'Tinggi';
      case 'low':
        return 'Rendah';
      default:
        return 'Sedang';
    }
  }

  String dateText(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day}/${date.month}/${date.year} $hour:$minute';
  }

  Future<void> changeStatus(
    BuildContext context,
    TaskController task,
    TaskModel item,
  ) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Ubah Status Tugas'),
        children: [
          for (final status in ['pending', 'in_progress', 'completed'])
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(dialogContext, status);
              },
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(statusText(status)),
              ),
            ),
        ],
      ),
    );

    if (selected != null && selected != item.status) {
      await task.changeStatus(item, selected);
    }
  }

  Future<void> editTask(
    BuildContext context,
    TaskController task,
    TaskModel item,
  ) async {
    if (!task.isAdmin) return;

    final formKey = GlobalKey<FormState>();

    String title = item.title;
    String description = item.description;
    String priority = item.priority;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Tugas'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: title,
                  decoration: const InputDecoration(labelText: 'Judul Tugas'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Judul wajib diisi'
                      : null,
                  onSaved: (value) => title = value!.trim(),
                ),

                const SizedBox(height: 12),

                TextFormField(
                  initialValue: description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Deskripsi wajib diisi'
                      : null,
                  onSaved: (value) => description = value!.trim(),
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: priority,
                  decoration: const InputDecoration(labelText: 'Prioritas'),
                  items: const [
                    DropdownMenuItem(value: 'low', child: Text('Rendah')),
                    DropdownMenuItem(value: 'medium', child: Text('Sedang')),
                    DropdownMenuItem(value: 'high', child: Text('Tinggi')),
                  ],
                  onChanged: (value) {
                    if (value != null) priority = value;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;

              formKey.currentState!.save();

              Navigator.pop(dialogContext, {
                'title': title,
                'description': description,
                'priority': priority,
              });
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result != null) {
      await task.editTask(item, result);
    }
  }

  Future<void> deleteTask(
    BuildContext context,
    TaskController task,
    TaskModel item,
  ) async {
    if (!task.isAdmin) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tugas?'),
        content: Text(
          'Yakin ingin menghapus "${item.title}"? '
          'Tugas yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await task.deleteTask(item);

    if (success && context.mounted) {
      Navigator.of(context).pop();
    }
  }
}
