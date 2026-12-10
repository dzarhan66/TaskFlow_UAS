import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: Obx(() {
        final user = auth.firebaseUser.value;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const CircleAvatar(
                  radius: 45,
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.person,
                      size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  user?.displayName ?? 'Pengguna',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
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
                      info(Icons.person_outline,
                          'Nama Lengkap',
                          user?.displayName ?? '-'),
                      const Divider(),
                      info(Icons.email_outlined,
                          'Email', user?.email ?? '-'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                OutlinedButton.icon(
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
                        Get.offAllNamed(AppRoutes.login);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget info(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(value),
    );
  }
}