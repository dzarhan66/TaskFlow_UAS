import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/team_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';
import '../widgets/profile_avatar.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final team = Get.find<TeamController>();

    return Obx(() {
      final name =
          auth.firebaseUser.value?.displayName ?? 'Pengguna';

      final isAdmin = team.isAdmin;
      final hasTeam = team.teamId.value.isNotEmpty &&
          (team.isAdmin || team.isUser);

      return Scaffold(
        appBar: AppBar(
          title: const Text('TaskFlow'),
          centerTitle: true,

          // Menu dan undangan
          leadingWidth: isAdmin && hasTeam ? 100 : 56,
          leading: Builder(
            builder: (context) => Row(
              children: [
                IconButton(
                  tooltip: 'Menu',
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                ),

                if (isAdmin && hasTeam)
                  IconButton(
                    tooltip: 'Undang Anggota',
                    icon: const Icon(Icons.person_add_alt_1),
                    onPressed: () => showInvite(team),
                  ),
              ],
            ),
          ),

          // Foto profil
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                tooltip: 'Profil Saya',
                icon: const ProfileAvatar(radius: 18),
                onPressed: () {
                  Get.toNamed(AppRoutes.profile);
                },
              ),
            ),
          ],
        ),

        // Menu tiga garis
        drawer: buildDrawer(auth, team),

        body: !hasTeam
            ? Center(
                child: ElevatedButton(
                  onPressed: () {
                    Get.offAllNamed(AppRoutes.selectTeam);
                  },
                  child: const Text('Pilih Kelompok'),
                ),
              )
            : SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1000,
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          'Halo, $name!',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Icon(
                              isAdmin
                                  ? Icons.admin_panel_settings
                                  : Icons.person,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isAdmin
                                  ? 'Admin - Ketua Kelompok'
                                  : 'User - Anggota Kelompok',
                              style: const TextStyle(
                                color: AppColors.text,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        const Text(
                          'Ringkasan Tugas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),

                        const SizedBox(height: 12),

                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 150,
                          children: [
                            summaryCard(
                              'Total Tugas',
                              Icons.assignment,
                              AppColors.primary,
                            ),
                            summaryCard(
                              'Selesai',
                              Icons.check_circle,
                              AppColors.success,
                            ),
                            summaryCard(
                              'Dalam Proses',
                              Icons.schedule,
                              AppColors.warning,
                            ),
                            summaryCard(
                              'Belum Selesai',
                              Icons.pending_actions,
                              AppColors.danger,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      );
    });
  }

  // Navigation Drawer
  Widget buildDrawer(
    AuthController auth,
    TeamController team,
  ) {
    final isAdmin = team.isAdmin;
    final hasTeam = team.teamId.value.isNotEmpty &&
        (team.isAdmin || team.isUser);

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              color: AppColors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ProfileAvatar(radius: 32),

                  const SizedBox(height: 12),

                  Text(
                    auth.firebaseUser.value?.displayName ??
                        'Pengguna',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    !hasTeam
                        ? 'Belum memilih kelompok'
                        : isAdmin
                            ? 'Admin - Ketua Kelompok'
                            : 'User - Anggota Kelompok',
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            menuItem(
              'Dashboard',
              Icons.dashboard_outlined,
              () => Get.back(),
            ),

            if (hasTeam) ...[
              if (isAdmin)
              menuItem(
                'Tambah Tugas',
                Icons.add_task,
                () {
                  Get.back();
                  Get.toNamed(AppRoutes.addTask);
                },
              ),

              menuItem(
                'Daftar Tugas',
                Icons.assignment_outlined,
                () => comingSoon('Daftar Tugas'),
              ),

              if (!isAdmin)
                menuItem(
                  'Tugas Saya',
                  Icons.task_alt,
                  () => comingSoon('Tugas Saya'),
                ),

              menuItem(
              isAdmin ? 'Kelola Anggota' : 'Anggota Kelompok',
              Icons.groups_outlined,
              () {
                Get.back();
                Get.toNamed(AppRoutes.team);
              },
            ),
            ],

            const Divider(),

            menuItem(
              'Ganti Kelompok',
              Icons.swap_horiz,
              () {
                Get.back();
                team.clearTeam();
                Get.offAllNamed(AppRoutes.selectTeam);
              },
            ),

            const Divider(),

            // Hapus kelompok khusus Admin
            if (isAdmin && hasTeam)
              menuItem(
                'Hapus Kelompok',
                Icons.delete_outline,
                () {
                  Get.back();
                  confirmDelete(team);
                },
                color: AppColors.danger,
              ),

            menuItem(
              'Keluar Akun',
              Icons.logout,
              () {
                Get.back();
                confirmLogout(auth, team);
              },
              color: AppColors.danger,
            ),
          ],
        ),
      ),
    );
  }

  // Dialog kode undangan
  void showInvite(TeamController team) {
    if (!team.isAdmin) return;

    final code = team.joinCode.value;

    if (code.isEmpty) {
      Get.snackbar(
        'Informasi',
        'Kode undangan belum tersedia',
      );
      return;
    }

    Get.defaultDialog(
      title: 'Undang Anggota',
      titleStyle: const TextStyle(
        color: AppColors.text,
        fontWeight: FontWeight.bold,
      ),
      content: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            const Text(
              'Bagikan kode ini kepada anggota kelompok.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      code,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                  ),

                  IconButton(
                    tooltip: 'Salin Kode',
                    icon: const Icon(
                      Icons.copy,
                      color: AppColors.primary,
                    ),
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: code),
                      );

                      Get.back();

                      Get.snackbar(
                        'Berhasil',
                        'Kode undangan disalin',
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      textCancel: 'Tutup',
      cancelTextColor: AppColors.primary,
    );
  }

  // Konfirmasi pembubaran kelompok
  
void confirmDelete(TeamController team) {
  if (!team.isAdmin ||
      team.teamId.value.isEmpty ||
      team.isLoading.value) {
    return;
  }

  Get.defaultDialog(
    title: 'Hapus Kelompok',
    titleStyle: const TextStyle(
      color: AppColors.text,
      fontWeight: FontWeight.bold,
    ),
    content: const Padding(
      padding: EdgeInsets.all(10),
      child: Column(
        children: [
          Icon(
            Icons.delete_forever_outlined,
            size: 60,
            color: AppColors.danger,
          ),
          SizedBox(height: 15),
          Text(
            'Yakin mau membubarkan kelompok ini?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Data kelompok dan keanggotaan akan '
            'dihapus secara permanen.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.grey,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ),
    textCancel: 'Batal',
    textConfirm: 'Bubarkan',
    cancelTextColor: AppColors.primary,
    confirmTextColor: Colors.white,
    buttonColor: AppColors.danger,
    barrierDismissible: false,
    onConfirm: () async {
      Get.back();

      final success = await team.deleteTeam();

      if (success) {
        Get.offAllNamed(AppRoutes.selectTeam);
      }
    },
  );
}


  // Konfirmasi Logout
  void confirmLogout(
    AuthController auth,
    TeamController team,
  ) {
    Get.defaultDialog(
      title: 'Konfirmasi Logout',
      middleText: 'Yakin ingin keluar akun?',
      textCancel: 'Batal',
      textConfirm: 'Keluar',
      buttonColor: AppColors.primary,
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back();

        if (await auth.logout()) {
          team.clearTeam();
          Get.offAllNamed(AppRoutes.login);
        }
      },
    );
  }

  // Kotak ringkasan tugas
  Widget summaryCard(
    String title,
    IconData icon,
    Color color,
  ) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),

            const SizedBox(height: 5),

            const Text(
              '0',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),

            Text(
              title,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Item menu
  Widget menuItem(
    String title,
    IconData icon,
    VoidCallback onTap, {
    Color color = AppColors.primary,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          color: color == AppColors.danger
              ? AppColors.danger
              : AppColors.text,
        ),
      ),
      onTap: onTap,
    );
  }

  void comingSoon(String title) {
    Get.back();

    Get.snackbar(
      'Informasi',
      'Fitur $title sedang dikembangkan',
    );
  }
}