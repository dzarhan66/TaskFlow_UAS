import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

class TaskEvidenceModel {
  final String photo;
  final String uploadedBy;
  final DateTime uploadedAt;

  TaskEvidenceModel({
    required this.photo,
    required this.uploadedBy,
    required this.uploadedAt,
  });

  Uint8List get imageBytes => base64Decode(photo);

  factory TaskEvidenceModel.fromMap(Map<String, dynamic> map) {
    return TaskEvidenceModel(
      photo: map['photo'] as String,
      uploadedBy: map['uploadedBy'] as String,
      uploadedAt: (map['uploadedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'photo': photo,
      'uploadedBy': uploadedBy,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }
}
