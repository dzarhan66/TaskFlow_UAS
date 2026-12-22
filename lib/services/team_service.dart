
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/team_model.dart';
import '../models/member_model.dart';
import 'user_service.dart';

class TeamService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  User get currentUser {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Pengguna belum login');
    }

    return user;
  }

  // Membuat kelompok
  Future<String> createTeam({
    required String name,
    required String description,
  }) async {
    final user = currentUser;

    await UserService().saveUser();

    final teamRef = _db.collection('teams').doc();
    final inviteRef = _db.collection('team_invites').doc();

    final joinCode = inviteRef.id;

    final team = TeamModel(
      teamId: teamRef.id,
      name: name.trim(),
      description: description.trim(),
      leaderId: user.uid,
      joinCode: joinCode,
      createdAt: DateTime.now(),
    );

    final member = MemberModel(
      uid: user.uid,
      name: user.displayName ?? 'Ketua',
      role: 'admin',
      joinedAt: DateTime.now(),
    );

    final batch = _db.batch();

    batch.set(teamRef, team.toMap());

    batch.set(
      teamRef.collection('members').doc(user.uid),
      member.toMap(),
    );

    batch.set(inviteRef, {
      'teamId': teamRef.id,
    });

    await batch.commit();

    return joinCode;
  }

  // Bergabung dengan kelompok
  Future<String> joinTeam(String code) async {
    final user = currentUser;
    final cleanCode = code.trim();

    if (cleanCode.isEmpty) {
      throw Exception('Kode kelompok wajib diisi');
    }

    await UserService().saveUser();

    final invite = await _db
        .collection('team_invites')
        .doc(cleanCode)
        .get();

    if (!invite.exists) {
      throw Exception('Kode kelompok tidak ditemukan');
    }

    final teamId = invite.data()!['teamId'] as String;

    final memberRef = _db
        .collection('teams')
        .doc(teamId)
        .collection('members')
        .doc(user.uid);

    await _db.runTransaction((transaction) async {
      final existing = await transaction.get(memberRef);

      if (existing.exists) return;

      final member = MemberModel(
        uid: user.uid,
        name: user.displayName ?? 'Anggota',
        role: 'user',
        joinedAt: DateTime.now(),
      );

      transaction.set(memberRef, {
        ...member.toMap(),
        'joinCode': cleanCode,
      });
    });

    return teamId;
  }

  // Mengambil ID kelompok
  Future<String> getTeamId(String code) async {
    final doc = await _db
        .collection('team_invites')
        .doc(code.trim())
        .get();

    if (!doc.exists) {
      throw Exception('Kelompok tidak ditemukan');
    }

    return doc.data()!['teamId'] as String;
  }

  // Mengambil role
  Future<String?> getRole(String teamId) async {
    final teamRef = _db.collection('teams').doc(teamId);

    final member = await teamRef
        .collection('members')
        .doc(currentUser.uid)
        .get();

    if (!member.exists) return null;

    final team = await teamRef.get();

    if (!team.exists) return null;

    return member.data()?['role'] as String?;
  }

  Future<bool> isAdmin(String teamId) async {
    return await getRole(teamId) == 'admin';
  }

  // Mengambil daftar kelompok
  Future<List<Map<String, dynamic>>> getMyTeams() async {
    final uid = currentUser.uid;

    final snapshot = await _db
        .collectionGroup('members')
        .where('uid', isEqualTo: uid)
        .get();

    final teams = <Map<String, dynamic>>[];

    for (final member in snapshot.docs) {
      final teamRef = member.reference.parent.parent;

      if (teamRef == null) continue;

      final teamDoc = await teamRef.get();

      if (!teamDoc.exists) continue;

      teams.add({
        ...teamDoc.data()!,
        'teamId': teamDoc.id,
        'role': member.data()['role'],
      });
    }

    teams.sort(
      (a, b) => a['name'].toString().compareTo(
        b['name'].toString(),
      ),
    );

    return teams;
  }

  // Membubarkan kelompok
  Future<void> deleteTeam(String teamId) async {
    final user = currentUser;

    if (teamId.isEmpty) {
      throw Exception('Kelompok tidak tersedia');
    }

    final teamRef = _db.collection('teams').doc(teamId);
    final teamDoc = await teamRef.get(
      const GetOptions(source: Source.server),
    );

    if (!teamDoc.exists) {
      throw Exception('Kelompok tidak ditemukan');
    }

    final data = teamDoc.data()!;

    if (data['leaderId'] != user.uid ||
        !await isAdmin(teamId)) {
      throw Exception('Hanya ketua yang dapat membubarkan kelompok');
    }

    final members = await teamRef.collection('members').get(
      const GetOptions(source: Source.server),
    );

    if (members.docs.length > 498) {
      throw Exception('Jumlah anggota melebihi batas penghapusan batch');
    }

    final code = data['joinCode'] as String;
    final batch = _db.batch();

    for (final member in members.docs) {
      batch.delete(member.reference);
    }

    batch.delete(
      _db.collection('team_invites').doc(code),
    );

    batch.delete(teamRef);

    await batch.commit();
  }


  // Memantau daftar anggota secara real-time
  Stream<List<MemberModel>> watchMembers(String teamId) {
    return _db
        .collection('teams')
        .doc(teamId)
        .collection('members')
        .snapshots()
        .map((snapshot) {
      final members = snapshot.docs
          .map((doc) => MemberModel.fromMap(doc.data()))
          .toList();

      members.sort((a, b) {
        if (a.isAdmin != b.isAdmin) {
          return a.isAdmin ? -1 : 1;
        }

        return a.name.compareTo(b.name);
      });

      return members;
    });
  }

  // Mengeluarkan anggota kelompok
  Future<void> removeMember(String teamId, String uid) async {
    if (!await isAdmin(teamId)) {
      throw Exception('Hanya ketua yang dapat mengeluarkan anggota');
    }

    if (uid == currentUser.uid) {
      throw Exception('Ketua tidak dapat dikeluarkan');
    }

    final memberRef = _db
        .collection('teams')
        .doc(teamId)
        .collection('members')
        .doc(uid);

    final member = await memberRef.get();

    if (!member.exists) {
      throw Exception('Anggota tidak ditemukan');
    }

    if (member.data()?['role'] != 'user') {
      throw Exception('Ketua tidak dapat dikeluarkan');
    }

    await memberRef.delete();
  }
}
