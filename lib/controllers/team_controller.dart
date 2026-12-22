
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/team_service.dart';
import '../models/member_model.dart';

class TeamController extends GetxController {
  final TeamService _service = TeamService();

  final isLoading = false.obs;
  final isLoadingTeams = false.obs;

  final teamId = ''.obs;
  final teamName = ''.obs;
  final joinCode = ''.obs;
  final role = ''.obs;
  final loadError = ''.obs;

  final myTeams = <Map<String, dynamic>>[].obs;

  bool get isAdmin => role.value == 'admin';
  bool get isUser => role.value == 'user';

  // Memuat daftar kelompok
  Future<void> loadMyTeams() async {
    if (isLoadingTeams.value) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    try {
      isLoadingTeams.value = true;
      loadError.value = '';
      myTeams.clear();

      final data = await _service.getMyTeams();

      if (FirebaseAuth.instance.currentUser?.uid == uid) {
        myTeams.assignAll(data);
      }
    } catch (e) {
      loadError.value = 'Gagal memuat kelompok: $e';
    } finally {
      isLoadingTeams.value = false;
    }
  }

  // Membuat kelompok
  Future<bool> createTeam(
    String name,
    String description,
  ) async {
    if (isLoading.value) return false;

    try {
      isLoading.value = true;

      joinCode.value = await _service.createTeam(
        name: name,
        description: description,
      );

      teamId.value = await _service.getTeamId(
        joinCode.value,
      );

      teamName.value = name.trim();
      role.value =
          await _service.getRole(teamId.value) ?? '';

      Get.snackbar(
        'Berhasil',
        'Kelompok berhasil dibuat',
      );

      return isAdmin;
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Bergabung dengan kelompok
  Future<bool> joinTeam(String code) async {
    if (isLoading.value) return false;

    try {
      isLoading.value = true;

      teamId.value = await _service.joinTeam(code);
      joinCode.value = code.trim();

      role.value =
          await _service.getRole(teamId.value) ?? '';

      teamName.value = '';

      Get.snackbar(
        'Berhasil',
        'Berhasil masuk kelompok',
      );

      return isAdmin || isUser;
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Memilih kelompok
  Future<bool> selectTeam(
    Map<String, dynamic> team,
  ) async {
    if (isLoading.value) return false;

    try {
      isLoading.value = true;

      final id = team['teamId'].toString();
      final currentRole = await _service.getRole(id);

      if (currentRole != 'admin' &&
          currentRole != 'user') {
        throw Exception('Keanggotaan tidak tersedia');
      }

      teamId.value = id;
      teamName.value = team['name'] ?? '';
      joinCode.value = team['joinCode'] ?? '';
      role.value = currentRole!;

      return true;
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Memuat role
  Future<void> loadRole(String id) async {
    teamId.value = id;
    role.value = await _service.getRole(id) ?? '';
  }

  // Membubarkan kelompok
  Future<bool> deleteTeam() async {
    if (isLoading.value) return false;

    if (!isAdmin || teamId.value.isEmpty) {
      Get.snackbar(
        'Akses Ditolak',
        'Hanya ketua yang dapat membubarkan kelompok',
      );
      return false;
    }

    try {
      isLoading.value = true;

      await _service.deleteTeam(teamId.value);

      clearTeam();

      Get.snackbar(
        'Berhasil',
        'Kelompok berhasil dibubarkan',
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Gagal membubarkan kelompok: $e',
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Memantau daftar anggota
  Stream<List<MemberModel>> watchMembers(String id) {
    return _service.watchMembers(id);
  }

  // Mengeluarkan anggota
  Future<bool> removeMember(String uid) async {
    if (isLoading.value) return false;

    if (!isAdmin || teamId.value.isEmpty) {
      Get.snackbar(
        'Akses Ditolak',
        'Hanya ketua yang dapat mengeluarkan anggota',
      );
      return false;
    }

    try {
      isLoading.value = true;

      await _service.removeMember(teamId.value, uid);

      Get.snackbar(
        'Berhasil',
        'Anggota berhasil dikeluarkan',
      );

      return true;
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Mengosongkan kelompok aktif
  void clearTeam() {
    teamId.value = '';
    teamName.value = '';
    joinCode.value = '';
    role.value = '';
    myTeams.clear();
    loadError.value = '';
  }
}
