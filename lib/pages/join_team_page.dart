import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/team_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';

class JoinTeamPage extends StatefulWidget {
  const JoinTeamPage({super.key});

  @override
  State<JoinTeamPage> createState() =>
      _JoinTeamPageState();
}

class _JoinTeamPageState extends State<JoinTeamPage> {
  final team = Get.find<TeamController>();
  final formKey = GlobalKey<FormState>();
  final code = TextEditingController();

  Future<void> joinTeam() async {
    if (team.isLoading.value) return;
    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final success = await team.joinTeam(
      code.text.trim(),
    );

    if (success && mounted) {
      Get.offAllNamed(AppRoutes.dashboard);
    }
  }

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gabung Kelompok'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const Icon(
                Icons.group_add,
                size: 80,
                color: AppColors.primary,
              ),
              const SizedBox(height: 15),
              const Text(
                'Gabung Kelompok',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Masukkan kode kelompok yang diberikan oleh ketua.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: code,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => joinTeam(),
                decoration: const InputDecoration(
                  labelText: 'Kode Kelompok',
                  prefixIcon: Icon(Icons.key),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Kode kelompok wajib diisi'
                        : null,
              ),
              const SizedBox(height: 25),
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: team.isLoading.value
                          ? null
                          : joinTeam,
                      child: Text(
                        team.isLoading.value
                            ? 'Memproses...'
                            : 'Gabung Kelompok',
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