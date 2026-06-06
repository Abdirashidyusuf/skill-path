/// Resource model for learning resources within modules
class Resource {
  const Resource({
    required this.id,
    required this.title,
    required this.resourceType,
    required this.url,
    this.description,
    this.displayOrder,
    this.estimatedMinutes,
    this.status = 'not_started',
    this.isBookmarked = false,
    this.completedAt,
    this.lastUpdated,
    this.moduleId,
    this.moduleTitle,
    this.skillPathId,
  });

  final String id;
  final String title;
  final String? description;
  final String resourceType; // 'documentation', 'video', 'article', 'other'
  final String url;
  final int? displayOrder;
  final int? estimatedMinutes;
  final String status; // 'not_started', 'in_progress', 'completed'
  final bool isBookmarked;
  final DateTime? completedAt;
  final DateTime? lastUpdated;
  final String? moduleId; // Module ID from embedded moduleId object
  final String? moduleTitle; // Module title from embedded moduleId object
  final String? skillPathId; // Skill path ID from embedded moduleId.skillPathId

  factory Resource.fromJson(Map<String, dynamic> json) {
    // Handle moduleId: API may return it as a string (e.g. after create) or populated object
    String? moduleId;
    String? moduleTitle;
    String? skillPathId;

    final moduleIdValue = json['moduleId'];
    if (moduleIdValue != null) {
      if (moduleIdValue is String) {
        moduleId = moduleIdValue;
      } else if (moduleIdValue is Map<String, dynamic>) {
        moduleId =
            moduleIdValue['_id']?.toString() ?? moduleIdValue['id']?.toString();
        moduleTitle = moduleIdValue['title'] as String?;
        final skillPathIdValue = moduleIdValue['skillPathId'];
        if (skillPathIdValue != null) {
          if (skillPathIdValue is String) {
            skillPathId = skillPathIdValue;
          } else if (skillPathIdValue is Map) {
            skillPathId =
                skillPathIdValue['_id']?.toString() ??
                skillPathIdValue['id']?.toString();
          }
        }
      }
    }

    return Resource(
      id: json['_id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      resourceType: json['resourceType'] as String? ?? 'other',
      url: json['url'] as String? ?? '',
      displayOrder: json['displayOrder'] as int?,
      estimatedMinutes: json['estimatedMinutes'] as int?,
      status: json['status'] as String? ?? 'not_started',
      isBookmarked: json['isBookmarked'] as bool? ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : null,
      moduleId: moduleId,
      moduleTitle: moduleTitle,
      skillPathId: skillPathId,
    );
  }

  bool get isCompleted => status == 'completed';
  bool get isInProgress => status == 'in_progress';
  bool get isLocked => status == 'not_started';
}
