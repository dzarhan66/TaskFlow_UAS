
import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String taskId;
  final String title;
  final String description;
  final String assignedTo;
  final String assignedName;
  final String priority;
  final String status;
  final String createdBy;

  final DateTime deadline;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskModel({
    required this.taskId,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.assignedName,
    required this.deadline,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.priority = 'medium',
    this.status = 'pending',
  });

  bool get isCompleted => status == 'completed';

  bool get isOverdue =>
      !isCompleted && deadline.isBefore(DateTime.now());

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      taskId: map['taskId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      assignedTo: map['assignedTo'] ?? '',
      assignedName: map['assignedName'] ?? '',
      priority: map['priority'] ?? 'medium',
      status: map['status'] ?? 'pending',
      createdBy: map['createdBy'] ?? '',
      deadline: (map['deadline'] as Timestamp).toDate(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'taskId': taskId,
      'title': title,
      'description': description,
      'assignedTo': assignedTo,
      'assignedName': assignedName,
      'priority': priority,
      'status': status,
      'createdBy': createdBy,
      'deadline': Timestamp.fromDate(deadline),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
