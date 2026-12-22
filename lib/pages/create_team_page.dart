import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/team_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';

class CreateTeamPage extends StatefulWidget {
  const CreateTeamPage({super.key});

  @override
  State<CreateTeamPage> createState() =>
      _CreateTeamPageState();
}

class _CreateTeamPageState extends State<CreateTeamPage> {
  final team = Get.find<TeamController>();
  final formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final description = TextEditingController();

  Future<void> createTeam() async {
    if (team.isLoading.value) return;
    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final success = await team.createTeam(
      name.text.trim(),
      description.text.trim(),
    );

    if (success && mounted) {
      Get.offAllNamed(AppRoutes.dashboard);
    }
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Kelompok'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const Icon(
                Icons.admin_panel_settings,
                size: 80,
                color: AppColors.primary,
              ),
              const SizedBox(height: 15),
              const Text(
                'Buat Kelompok Baru',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Kamu akan menjadi ketua kelompok.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: name,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama Kelompok',
                  prefixIcon: Icon(Icons.groups),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nama kelompok wajib diisi'
                        : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: description,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Kelompok',
                  prefixIcon: Icon(Icons.description),
                ),
              ),
              const SizedBox(height: 25),
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: team.isLoading.value
                          ? null
                          : createTeam,
                      child: Text(
                        team.isLoading.value
                            ? 'Memproses...'
                            : 'Buat Kelompok',
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}