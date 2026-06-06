import 'skill_path.dart';

/// Module model returned by the API
class Module {
  const Module({
    required this.id,
    required this.title,
    this.description,
    this.displayOrder,
    this.skillPathId,
    this.skillPath,
  });

  final String id;
  final String title;
  final String? description;
  final int? displayOrder;
  final String? skillPathId; // Skill path ID from embedded skillPathId object
  final SkillPath? skillPath; // Full skill path object from embedded skillPathId

  factory Module.fromJson(Map<String, dynamic> json) {
    // Handle embedded skillPathId object or string
    String? skillPathId;
    SkillPath? skillPath;
    
    if (json['skillPathId'] != null) {
      final skillPathIdValue = json['skillPathId'];
      if (skillPathIdValue is String) {
        // skillPathId is a string (ObjectId as string)
        skillPathId = skillPathIdValue;
      } else if (skillPathIdValue is Map<String, dynamic>) {
        // skillPathId is an embedded object (populated reference)
        skillPathId = skillPathIdValue['_id']?.toString() ?? 
                     skillPathIdValue['id']?.toString();
        skillPath = SkillPath.fromJson(skillPathIdValue);
      }
    }

    // Handle id field variations: id, _id, or moduleId
    final id = json['id']?.toString() ?? 
               json['_id']?.toString() ?? 
               json['moduleId']?.toString() ?? 
               '';

    return Module(
      id: id,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      displayOrder: json['displayOrder'] as int?,
      skillPathId: skillPathId,
      skillPath: skillPath,
    );
  }
}

