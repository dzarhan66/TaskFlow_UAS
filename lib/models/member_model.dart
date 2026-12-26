import 'package:cloud_firestore/cloud_firestore.dart';

class MemberModel {
  final String uid;
  final String name;
  final String role;
  final DateTime joinedAt;

  MemberModel({
    required this.uid,
    required this.name,
    required this.role,
    required this.joinedAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';

  factory MemberModel.fromMap(Map<String, dynamic> map) {
    return MemberModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? 'user',
      joinedAt: (map['joinedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'role': role,
      'joinedAt': Timestamp.fromDate(joinedAt),
    };
  }
}
