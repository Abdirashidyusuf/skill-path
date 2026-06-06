class Enrollment {
  const Enrollment({
    required this.id,
    required this.userId,
    required this.skillPathId,
    required this.skillPathName,
    required this.progressPercent,
    required this.status,
    this.startedAt,
    this.completedAt,
  });

  final String id;
  final String userId;
  final String skillPathId;
  final String skillPathName;
  final int progressPercent;
  final String status; // 'active', 'completed', 'abandoned'
  final DateTime? startedAt;
  final DateTime? completedAt;

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    // Handle populated skillPathId
    final skillPath = json['skillPathId'];
    String skillPathName = '';
    String skillPathId = '';
    
    if (skillPath is Map<String, dynamic>) {
      skillPathName = skillPath['name'] as String? ?? '';
      skillPathId = skillPath['_id']?.toString() ?? skillPath['id']?.toString() ?? '';
    } else {
      skillPathId = skillPath?.toString() ?? '';
    }

    return Enrollment(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      skillPathId: skillPathId,
      skillPathName: skillPathName,
      progressPercent: json['progressPercent'] as int? ?? 0,
      status: json['status'] as String? ?? 'active',
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}

