import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/team_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../widgets/profile_avatar.dart';

class SelectTeamPage extends StatefulWidget {
  const SelectTeamPage({super.key});

  @override
  State<SelectTeamPage> createState() => _SelectTeamPageState();
}

class _SelectTeamPageState extends State<SelectTeamPage> {
  final auth = Get.find<AuthController>();
  final team = Get.find<TeamController>();

  bool showAll = false;

  @override
  void initState() {
    super.initState();
    team.loadMyTeams();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        actions: [
          IconButton(
            tooltip: 'Refresh Kelompok',
            icon: const Icon(Icons.refresh),
            onPressed: team.loadMyTeams,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Profil Saya',
              icon: const ProfileAvatar(radius: 18),
              onPressed: () => Get.toNamed(AppRoutes.profile),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(
              Responsive.padding(context),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.formWidth(context),
              ),
              child: Obx(() {
                final total = team.myTeams.length;
                final hasMore = total > 5;
                final visible = showAll || !hasMore
                    ? total
                    : 5;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Halo, ${auth.firebaseUser.value?.displayName ?? "Pengguna"}!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Pilih kelompok untuk melanjutkan',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Daftar Kelompok',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),

                    const SizedBox(height: 18),

                    if (team.isLoadingTeams.value)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      )
                    else if (team.loadError.value.isNotEmpty)
                      Column(
                        children: [
                          Text(
                            team.loadError.value,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: team.loadMyTeams,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      )
                    else if (total == 0)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Belum memiliki kelompok',
                          style: TextStyle(
                            color: AppColors.grey,
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: visible + (hasMore ? 1 : 0),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.95,
                        ),
                        itemBuilder: (context, index) {
                          if (index == visible) {
                            return moreCard(total);
                          }

                          return teamCard(team.myTeams[index]);
                        },
                      ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.group_add),
                        label: const Text('Buat Kelompok'),
                        onPressed: () =>
                            Get.toNamed(AppRoutes.createTeam),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.person_add),
                        label: const Text('Gabung Kelompok'),
                        onPressed: () =>
                            Get.toNamed(AppRoutes.joinTeam),
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Keluar Akun'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger,
                      ),
                      onPressed: () async {
                        if (await auth.logout()) {
                          team.clearTeam();
                          Get.offAllNamed(AppRoutes.login);
                        }
                      },
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  // Kotak kelompok
  Widget teamCard(Map<String, dynamic> item) {
    final name = (item['name'] ?? 'Kelompok').toString();
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: () async {
          if (team.isLoading.value) return;

          final success = await team.selectTeam(item);

          if (success && mounted) {
            Get.offAllNamed(AppRoutes.dashboard);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: CircleAvatar(
                  radius: 23,
                  backgroundColor: AppColors.lavender,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),

              Text(
                item['role'] == 'admin' ? 'Admin' : 'User',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tombol tampilkan kelompok lainnya
  Widget moreCard(int total) {
    return Material(
      color: AppColors.lavender,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() {
            showAll = !showAll;
          });
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showAll ? Icons.remove : Icons.add,
              size: 38,
              color: AppColors.primary,
            ),
            Text(
              showAll ? 'Ringkas' : 'Lainnya (${total - 5})',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}