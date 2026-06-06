/// Simple data model that mirrors the API SkillPath payload.
class SkillPath {
  const SkillPath({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.iconName,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? iconName;
  final bool isActive;

  factory SkillPath.fromJson(Map<String, dynamic> json) {
    return SkillPath(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String?,
      iconName: json['iconName'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'iconName': iconName,
      'isActive': isActive,
    };
  }
}

