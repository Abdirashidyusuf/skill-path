import 'package:flutter/material.dart';

class LearnerProgress {
  const LearnerProgress({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.courseName,
    required this.status,
    required this.statusColor,
    required this.progressPercent,
    required this.skillPathId,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String courseName;
  final String status; // ACTIVE, IDLE, AT RISK, COMPLETED
  final String statusColor; // green, yellow, red
  final int progressPercent;
  final String skillPathId;
  final DateTime updatedAt;

  factory LearnerProgress.fromJson(Map<String, dynamic> json) {
    return LearnerProgress(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName'] as String? ?? '',
      userEmail: json['userEmail'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      statusColor: json['statusColor'] as String? ?? 'green',
      progressPercent: json['progressPercent'] as int? ?? 0,
      skillPathId: json['skillPathId']?.toString() ?? '',
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  Color get statusColorValue {
    switch (statusColor.toLowerCase()) {
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.orange;
      case 'red':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

