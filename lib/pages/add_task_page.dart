
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/task_controller.dart';
import '../controllers/team_controller.dart';
import '../models/member_model.dart';
import '../utils/app_colors.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final task = Get.find<TaskController>();
  final team = Get.find<TeamController>();

  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  late final String activeTeamId;
  late final Stream<List<MemberModel>> membersStream;

  List<MemberModel> members = [];

  String? assignedTo;
  String priority = 'medium';
  DateTime? deadline;

  @override
  void initState() {
    super.initState();

    activeTeamId = team.teamId.value;

    membersStream = activeTeamId.isEmpty
        ? Stream.value(<MemberModel>[])
        : team.watchMembers(activeTeamId);
  }

  // Memilih tanggal dan waktu deadline
  Future<void> pickDeadline() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: deadline ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null || !mounted) return;

    setState(() {
      deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  // Menampilkan format deadline
  String get deadlineText {
    final date = deadline;

    if (date == null) {
      return 'Pilih tanggal dan waktu';
    }

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day}/${date.month}/${date.year}'
        ' - $hour:$minute';
  }

  // Menyimpan tugas
  Future<void> saveTask() async {
    if (task.isLoading.value) return;

    if (!team.isAdmin ||
        team.teamId.value != activeTeamId ||
        activeTeamId.isEmpty) {
      Get.snackbar('Akses Ditolak', 'Hanya Admin yang dapat membuat tugas');
      return;
    }

    if (!formKey.currentState!.validate()) return;

    if (deadline == null) {
      Get.snackbar('Peringatan', 'Deadline wajib dipilih');
      return;
    }

    if (!deadline!.isAfter(DateTime.now())) {
      Get.snackbar('Peringatan', 'Deadline harus setelah waktu sekarang');
      return;
    }

    final selected = members.where(
      (member) => member.uid == assignedTo,
    );

    if (selected.isEmpty) {
      Get.snackbar('Peringatan', 'Pilih penanggung jawab yang valid');
      return;
    }

    final member = selected.first;

    FocusScope.of(context).unfocus();

    final success = await task.createTask(
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      assignedTo: member.uid,
      assignedName: member.name,
      deadline: deadline!,
      priority: priority,
    );

    if (success && mounted) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final allowed = team.isAdmin &&
          activeTeamId.isNotEmpty &&
          team.teamId.value == activeTeamId;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Tambah Tugas'),
        ),
        body: !allowed
            ? const Center(
                child: Text('Akses ditolak'),
              )
            : SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 550),
                    child: Form(
                      key: formKey,
                      child: ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          const Text(
                            'Buat Tugas Baru',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text,
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Text(
                            'Lengkapi informasi tugas kelompok.',
                            style: TextStyle(color: AppColors.grey),
                          ),

                          const SizedBox(height: 25),

                          fieldLabel('Judul Tugas'),

                          TextFormField(
                            controller: titleController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              hintText: 'Masukkan judul tugas',
                              prefixIcon: Icon(Icons.assignment_outlined),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Judul tugas wajib diisi'
                                    : null,
                          ),

                          const SizedBox(height: 18),

                          fieldLabel('Deskripsi'),

                          TextFormField(
                            controller: descriptionController,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              hintText: 'Masukkan deskripsi tugas',
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Deskripsi wajib diisi'
                                    : null,
                          ),

                          const SizedBox(height: 18),

                          fieldLabel('Penanggung Jawab'),

                          StreamBuilder<List<MemberModel>>(
                            stream: membersStream,
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                members = [];
                                return const Text(
                                  'Gagal memuat anggota kelompok',
                                  style: TextStyle(color: AppColors.danger),
                                );
                              }

                              if (!snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              members = snapshot.data!;

                              final valid = members.any(
                                (member) => member.uid == assignedTo,
                              );

                              return DropdownButtonFormField<String>(
                                key: ValueKey(
                                  members.map((m) => m.uid).join(','),
                                ),
                                initialValue: valid ? assignedTo : null,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.groups_outlined),
                                  hintText: 'Pilih anggota kelompok',
                                ),
                                items: members.map((member) {
                                  return DropdownMenuItem(
                                    value: member.uid,
                                    child: Text(
                                      '${member.name}'
                                      '${member.isAdmin ? " (Ketua)" : ""}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() => assignedTo = value);
                                },
                                validator: (value) =>
                                    value == null
                                        ? 'Penanggung jawab wajib dipilih'
                                        : null,
                              );
                            },
                          ),

                          const SizedBox(height: 18),

                          fieldLabel('Deadline'),

                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: pickDeadline,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.calendar_month),
                                suffixIcon: Icon(Icons.arrow_drop_down),
                              ),
                              child: Text(deadlineText),
                            ),
                          ),

                          const SizedBox(height: 18),

                          fieldLabel('Prioritas'),

                          DropdownButtonFormField<String>(
                            initialValue: priority,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.flag_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'low',
                                child: Text('Rendah'),
                              ),
                              DropdownMenuItem(
                                value: 'medium',
                                child: Text('Sedang'),
                              ),
                              DropdownMenuItem(
                                value: 'high',
                                child: Text('Tinggi'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => priority = value);
                              }
                            },
                          ),

                          const SizedBox(height: 18),

                          fieldLabel('Status Awal'),

                          const InputDecorator(
                            decoration: InputDecoration(
                              prefixIcon: Icon(Icons.pending_actions),
                            ),
                            child: Text('Belum Selesai'),
                          ),

                          const SizedBox(height: 28),

                          Obx(
                            () => SizedBox(
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: task.isLoading.value
                                    ? null
                                    : saveTask,
                                icon: task.isLoading.value
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.save_outlined),
                                label: Text(
                                  task.isLoading.value
                                      ? 'Menyimpan...'
                                      : 'Simpan Tugas',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      );
    });
  }

  Widget fieldLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
