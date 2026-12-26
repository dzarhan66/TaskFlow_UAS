import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/task_controller.dart';
import '../models/task_model.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final task = Get.find<TaskController>();

  final search = ''.obs;
  final filter = 'all'.obs;

  late final bool onlyMine;

  @override
  void initState() {
    super.initState();
    onlyMine = Get.arguments == 'mine';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        task.loadTasks();
      }
    });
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

  Color statusColor(String status) {
    switch (status) {
      case 'completed':
        return AppColors.success;
      case 'in_progress':
        return AppColors.primary;
      default:
        return AppColors.warning;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(onlyMine ? 'Tugas Saya' : 'Daftar Tugas'),
        actions: [
          Obx(
            () => task.isAdmin
                ? IconButton(
                    onPressed: () => Get.toNamed(AppRoutes.addTask),
                    icon: const Icon(Icons.add),
                    tooltip: 'Tambah Tugas',
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    onChanged: (value) {
                      search.value = value.toLowerCase().trim();
                    },
                    decoration: const InputDecoration(
                      hintText: 'Cari tugas...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Obx(
                    () => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          filterChip('Semua', 'all'),
                          filterChip('Belum Selesai', 'pending'),
                          filterChip('Dalam Proses', 'in_progress'),
                          filterChip('Selesai', 'completed'),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: Obx(() {
                      if (task.isLoadingTasks.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (task.loadError.value.isNotEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline, size: 48),
                              const SizedBox(height: 12),
                              Text(
                                task.loadError.value,
                                textAlign: TextAlign.center,
                              ),
                              TextButton(
                                onPressed: task.loadTasks,
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        );
                      }

                      final keyword = search.value;
                      final selectedFilter = filter.value;

                      final items = task.tasks.where((item) {
                        final matchUser =
                            !onlyMine || item.assignedTo == task.currentUid;

                        final matchStatus =
                            selectedFilter == 'all' ||
                            item.status == selectedFilter;

                        final matchSearch =
                            item.title.toLowerCase().contains(keyword) ||
                            item.assignedName.toLowerCase().contains(keyword);

                        return matchUser && matchStatus && matchSearch;
                      }).toList();

                      if (items.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.assignment_outlined,
                                size: 70,
                                color: AppColors.grey,
                              ),
                              SizedBox(height: 12),
                              Text('Tidak ada tugas'),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          return taskCard(items[index]);
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget filterChip(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: filter.value == value,
        selectedColor: AppColors.secondary,
        onSelected: (_) => filter.value = value,
      ),
    );
  }

  Widget taskCard(TaskModel item) {
    final color = statusColor(item.status);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Get.toNamed(AppRoutes.detailTask, arguments: item.taskId),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Obx(() {
                    final isAdmin = task.isAdmin;
                    final loading = task.isLoading.value;
                    return isAdmin
                        ? IconButton(
                            tooltip: 'Hapus Tugas',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.danger,
                            ),
                            onPressed: loading
                                ? null
                                : () => confirmDelete(item),
                          )
                        : const SizedBox.shrink();
                  }),
                  const Icon(Icons.chevron_right),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(Icons.person_outline, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(item.assignedName)),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: item.isOverdue ? AppColors.danger : AppColors.grey,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dateText(item.deadline),
                      style: TextStyle(
                        color: item.isOverdue
                            ? AppColors.danger
                            : AppColors.text,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  taskLabel(statusText(item.status), color),
                  taskLabel(
                    'Prioritas ${priorityText(item.priority)}',
                    item.priority == 'high'
                        ? AppColors.danger
                        : AppColors.primary,
                  ),
                  if (item.isOverdue) taskLabel('Terlambat', AppColors.danger),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> confirmDelete(TaskModel item) async {
    if (!task.isAdmin || task.isLoading.value) return;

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
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted && task.isAdmin) {
      await task.deleteTask(item);
    }
  }

  Widget taskLabel(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Color.alphaBlend(Colors.black.withValues(alpha: 0.35), color),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
