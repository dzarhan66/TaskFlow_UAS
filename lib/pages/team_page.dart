
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/team_controller.dart';
import '../models/member_model.dart';
import '../utils/app_colors.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  final team = Get.find<TeamController>();

  late final String activeTeamId;
  late final Stream<List<MemberModel>> membersStream;

  @override
  void initState() {
    super.initState();

    activeTeamId = team.teamId.value;

    membersStream = activeTeamId.isEmpty
        ? Stream.value(<MemberModel>[])
        : team.watchMembers(activeTeamId);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasTeam = activeTeamId.isNotEmpty &&
          team.teamId.value == activeTeamId &&
          (team.isAdmin || team.isUser);

      final isAdmin = hasTeam && team.isAdmin;

      return Scaffold(
        appBar: AppBar(
          title: Text(
            isAdmin ? 'Kelola Anggota' : 'Anggota Kelompok',
          ),
          actions: [
            if (isAdmin)
              IconButton(
                tooltip: 'Undang Anggota',
                icon: const Icon(Icons.person_add_alt_1),
                onPressed: showInvite,
              ),
          ],
        ),
        body: !hasTeam
            ? const Center(
                child: Text('Kelompok tidak tersedia'),
              )
            : SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 650,
                    ),
                    child: StreamBuilder<List<MemberModel>>(
                      stream: membersStream,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Center(
                            child: Text(
                              'Gagal memuat anggota atau akses ditolak',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final members = snapshot.data ?? [];

                        return ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            Text(
                              team.teamName.value.isEmpty
                                  ? 'Anggota Kelompok'
                                  : team.teamName.value,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Total ${members.length} anggota',
                              style: const TextStyle(
                                color: AppColors.grey,
                              ),
                            ),
                            const SizedBox(height: 20),

                            if (members.isEmpty)
                              const Center(
                                child: Text('Belum ada anggota'),
                              ),

                            ...members.map(
                              (member) => memberCard(
                                member,
                                isAdmin,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
      );
    });
  }

  // Tampilan setiap anggota
  Widget memberCard(MemberModel member, bool isAdmin) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: AppColors.secondary,
          child: Icon(
            member.isAdmin
                ? Icons.admin_panel_settings
                : Icons.person,
            color: Colors.white,
          ),
        ),
        title: Text(
          member.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        subtitle: Text(
          member.isAdmin
              ? 'Admin - Ketua Kelompok'
              : 'User - Anggota Kelompok',
          style: const TextStyle(
            color: AppColors.grey,
          ),
        ),
        trailing: member.isAdmin
            ? const Icon(
                Icons.verified_user,
                color: AppColors.primary,
              )
            : isAdmin
                ? Obx(
                    () => IconButton(
                      tooltip: 'Keluarkan Anggota',
                      icon: const Icon(
                        Icons.person_remove_outlined,
                        color: AppColors.danger,
                      ),
                      onPressed: team.isLoading.value
                          ? null
                          : () => confirmRemove(member),
                    ),
                  )
                : null,
      ),
    );
  }

  // Dialog kode undangan
  void showInvite() {
    if (!team.isAdmin ||
        team.teamId.value != activeTeamId) {
      return;
    }

    final code = team.joinCode.value;

    if (code.isEmpty) {
      Get.snackbar(
        'Informasi',
        'Kode undangan tidak tersedia',
      );
      return;
    }

    Get.defaultDialog(
      title: 'Undang Anggota',
      content: Column(
        children: [
          const Text(
            'Bagikan kode ini kepada anggota kelompok.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 15),
          SelectableText(
            code,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('Salin Kode'),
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
      textCancel: 'Tutup',
      cancelTextColor: AppColors.primary,
    );
  }

  // Konfirmasi mengeluarkan anggota
  void confirmRemove(MemberModel member) {
    if (!team.isAdmin ||
        team.teamId.value != activeTeamId ||
        member.isAdmin) {
      return;
    }

    Get.defaultDialog(
      title: 'Keluarkan Anggota',
      content: Column(
        children: [
          const Icon(
            Icons.person_remove_outlined,
            size: 60,
            color: AppColors.danger,
          ),
          const SizedBox(height: 15),
          Text(
            'Yakin ingin mengeluarkan ${member.name} '
            'dari kelompok ini?',
            textAlign: TextAlign.center,
          ),
        ],
      ),
      textCancel: 'Batal',
      textConfirm: 'Keluarkan',
      cancelTextColor: AppColors.primary,
      confirmTextColor: Colors.white,
      buttonColor: AppColors.danger,
      barrierDismissible: false,
      onConfirm: () async {
        Get.back();

        if (team.teamId.value == activeTeamId) {
          await team.removeMember(member.uid);
        }
      },
    );
  }
}
