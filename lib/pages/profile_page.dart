import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/auth_controller.dart';
import '../controllers/team_controller.dart';
import '../controllers/profile_controller.dart';

import '../routes/app_routes.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../widgets/profile_avatar.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void showPhotoOptions() {
    final profile = Get.find<ProfileController>();

    Get.bottomSheet(
      SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Ubah Foto Profil',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),

                  const SizedBox(height: 15),

                  ListTile(
                    leading: const Icon(
                      Icons.camera_alt,
                      color: AppColors.primary,
                    ),
                    title: const Text('Ambil Foto'),
                    onTap: () {
                      Get.back();
                      profile.changePhoto(ImageSource.camera);
                    },
                  ),

                  ListTile(
                    leading: const Icon(
                      Icons.photo_library,
                      color: AppColors.primary,
                    ),
                    title: const Text('Pilih dari Galeri'),
                    onTap: () {
                      Get.back();
                      profile.changePhoto(ImageSource.gallery);
                    },
                  ),

                  if (profile.photo.value != null)
                    ListTile(
                      leading: const Icon(
                        Icons.delete_outline,
                        color: AppColors.danger,
                      ),
                      title: const Text('Hapus Foto'),
                      onTap: () {
                        Get.back();
                        profile.removePhoto();
                      },
                    ),

                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Batal'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final team = Get.find<TeamController>();
    final profile = Get.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
      ),

      body: Obx(() {
        final user = auth.firebaseUser.value;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.formWidth(context),
            ),

            child: ListView(
              padding: EdgeInsets.all(
                Responsive.padding(context),
              ),

              children: [
                Center(
                  child: Stack(
                    children: [
                      const ProfileAvatar(radius: 50),

                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 19,
                            ),
                            onPressed:
                                profile.media.isLoading.value
                                    ? null
                                    : showPhotoOptions,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                TextButton(
                  onPressed: profile.media.isLoading.value
                      ? null
                      : showPhotoOptions,
                  child: const Text('Ubah Foto Profil'),
                ),

                if (profile.media.isLoading.value)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),

                const SizedBox(height: 8),

                Text(
                  user?.displayName ?? 'Pengguna',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),

                const Text(
                  'Akun TaskFlow',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                Card(
                  color: Colors.white,
                  child: Column(
                    children: [
                      info(
                        Icons.person_outline,
                        'Nama Lengkap',
                        user?.displayName ?? '-',
                      ),

                      const Divider(),

                      info(
                        Icons.email_outlined,
                        'Email',
                        user?.email ?? '-',
                      ),

                      const Divider(),

                      info(
                        Icons.admin_panel_settings_outlined,
                        'Role Kelompok',
                        team.isAdmin
                            ? 'Admin - Ketua'
                            : team.isUser
                                ? 'User - Anggota'
                                : 'Belum memilih kelompok',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text('Keluar Akun'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    onPressed: () => Get.defaultDialog(
                      title: 'Konfirmasi Logout',
                      middleText: 'Yakin ingin keluar?',
                      textCancel: 'Batal',
                      textConfirm: 'Keluar',
                      buttonColor: AppColors.primary,
                      confirmTextColor: Colors.white,
                      onConfirm: () async {
                        Get.back();

                        if (await auth.logout()) {
                          team.clearTeam();
                          profile.photo.value = null;

                          Get.offAllNamed(AppRoutes.login);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget info(
    IconData icon,
    String title,
    String value,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: AppColors.primary,
      ),
      title: Text(title),
      subtitle: Text(value),
    );
  }
}