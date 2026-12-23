Future<void> saveTask() async {
  debugPrint('DEBUG: Tombol Simpan ditekan');
  debugPrint('DEBUG: Loading = ${task.isLoading.value}');
  debugPrint('DEBUG: Admin = ${team.isAdmin}');
  debugPrint('DEBUG: Team ID = ${team.teamId.value}');
  debugPrint('DEBUG: Active Team = $activeTeamId');

  if (task.isLoading.value) {
    debugPrint('DEBUG: Proses masih loading');
    return;
  }

  if (!team.isAdmin ||
      team.teamId.value != activeTeamId ||
      activeTeamId.isEmpty) {
    Get.snackbar('Gagal', 'Kelompok atau role Admin tidak valid');
    return;
  }

  if (!(formKey.currentState?.validate() ?? false)) {
    debugPrint('DEBUG: Validasi form gagal');
    Get.snackbar('Peringatan', 'Lengkapi semua kolom');
    return;
  }

  if (deadline == null) {
    Get.snackbar('Peringatan', 'Deadline wajib dipilih');
    return;
  }

  if (!deadline!.isAfter(DateTime.now())) {
    Get.snackbar('Peringatan', 'Deadline sudah lewat');
    return;
  }

  final selected = members.where(
    (member) => member.uid == assignedTo,
  );

  if (selected.isEmpty) {
    Get.snackbar('Peringatan', 'Pilih penanggung jawab');
    return;
  }

  final member = selected.first;

  FocusScope.of(context).unfocus();

  debugPrint('DEBUG: Memulai penyimpanan Firestore');

  final success = await task.createTask(
    title: titleController.text.trim(),
    description: descriptionController.text.trim(),
    assignedTo: member.uid,
    assignedName: member.name,
    deadline: deadline!,
    priority: priority,
  );

  debugPrint('DEBUG: Hasil penyimpanan = $success');

  if (success && mounted) {
    Get.back();
  }
}