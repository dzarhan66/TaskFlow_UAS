import 'package:cloud_firestore/cloud_firestore.dart';

class TeamModel {
  final String teamId;
  final String name;
  final String description;
  final String leaderId;
  final String joinCode;
  final DateTime createdAt;

  TeamModel({
    required this.teamId,
    required this.name,
    required this.description,
    required this.leaderId,
    required this.joinCode,
    required this.createdAt,
  });

  factory TeamModel.fromMap(Map<String, dynamic> map) {
    return TeamModel(
      teamId: map['teamId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      leaderId: map['leaderId'] ?? '',
      joinCode: map['joinCode'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'teamId': teamId,
      'name': name,
      'description': description,
      'leaderId': leaderId,
      'joinCode': joinCode,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
