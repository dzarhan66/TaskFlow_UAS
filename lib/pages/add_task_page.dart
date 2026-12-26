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

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> pickDeadline() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now,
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

  String get deadlineText {
    final date = deadline;

    if (date == null) return 'Pilih tanggal dan waktu';

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day}/${date.month}/${date.year} - $hour:$minute';
  }

  Future<void> saveTask() async {
    debugPrint('DEBUG: Tombol Simpan ditekan');
    debugPrint('DEBUG: Loading = ${task.isLoading.value}');
    debugPrint('DEBUG: Admin = ${team.isAdmin}');
    debugPrint('DEBUG: Team ID = ${team.teamId.value}');

    if (task.isLoading.value) return;

    if (!team.isAdmin ||
        activeTeamId.isEmpty ||
        team.teamId.value != activeTeamId) {
      showMessage('Kelompok atau role Admin tidak valid');
      return;
    }

    if (!(formKey.currentState?.validate() ?? false)) {
      showMessage('Lengkapi semua kolom');
      return;
    }

    if (deadline == null) {
      showMessage('Deadline wajib dipilih');
      return;
    }

    if (!deadline!.isAfter(DateTime.now())) {
      showMessage('Deadline harus setelah waktu sekarang');
      return;
    }

    final selected = members.where((member) => member.uid == assignedTo);

    if (selected.isEmpty) {
      showMessage('Pilih penanggung jawab');
      return;
    }

    final member = selected.first;

    FocusScope.of(context).unfocus();

    debugPrint('DEBUG: Memulai penyimpanan Firestore');

    try {
      final success = await task.createTask(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        assignedTo: member.uid,
        assignedName: member.name,
        deadline: deadline!,
        priority: priority,
      );

      debugPrint('DEBUG: Hasil penyimpanan = $success');

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop();
      } else {
        showMessage('Tugas gagal disimpan. Periksa terminal.');
      }
    } catch (e, stackTrace) {
      debugPrint('ERROR SIMPAN TUGAS: $e');
      debugPrintStack(stackTrace: stackTrace);

      showMessage('Gagal menyimpan tugas: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = task.isLoading.value;

      final allowed =
          team.isAdmin &&
          activeTeamId.isNotEmpty &&
          team.teamId.value == activeTeamId;

      return Scaffold(
        appBar: AppBar(title: const Text('Tambah Tugas')),
        body: !allowed
            ? const Center(child: Text('Akses ditolak'))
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
                          const Text('Lengkapi informasi tugas kelompok.'),
                          const SizedBox(height: 24),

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
                                ? 'Judul wajib diisi'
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
                                (m) => m.uid == assignedTo,
                              );

                              return DropdownButtonFormField<String>(
                                key: ValueKey(
                                  members.map((m) => m.uid).join(','),
                                ),
                                initialValue: valid ? assignedTo : null,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  hintText: 'Pilih anggota',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                items: members.map((member) {
                                  return DropdownMenuItem(
                                    value: member.uid,
                                    child: Text(
                                      member.isAdmin
                                          ? '${member.name} (Ketua)'
                                          : member.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: loading
                                    ? null
                                    : (value) {
                                        setState(() {
                                          assignedTo = value;
                                        });
                                      },
                                validator: (value) => value == null
                                    ? 'Pilih penanggung jawab'
                                    : null,
                              );
                            },
                          ),

                          const SizedBox(height: 18),
                          fieldLabel('Deadline'),

                          InkWell(
                            onTap: loading ? null : pickDeadline,
                            borderRadius: BorderRadius.circular(12),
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
                            onChanged: loading
                                ? null
                                : (value) {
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

                          SizedBox(
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: loading ? null : saveTask,
                              icon: loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                loading ? 'Menyimpan...' : 'Simpan Tugas',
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
