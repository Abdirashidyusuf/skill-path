class ProfileStats {
  const ProfileStats({
    required this.userId,
    required this.level,
    required this.skillsMastered,
    required this.activeCourses,
    required this.weeksStreak,
    required this.newAchievements,
    required this.totalAchievements,
  });

  final String userId;
  final int level;
  final int skillsMastered;
  final int activeCourses;
  final int weeksStreak;
  final int newAchievements;
  final int totalAchievements;

  factory ProfileStats.fromJson(Map<String, dynamic> json) {
    return ProfileStats(
      userId: json['userId']?.toString() ?? '',
      level: json['level'] as int? ?? 1,
      skillsMastered: json['skillsMastered'] as int? ?? 0,
      activeCourses: json['activeCourses'] as int? ?? 0,
      weeksStreak: json['weeksStreak'] as int? ?? 0,
      newAchievements: json['newAchievements'] as int? ?? 0,
      totalAchievements: json['totalAchievements'] as int? ?? 0,
    );
  }
}

