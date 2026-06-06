class DashboardStats {
  const DashboardStats({
    required this.totalLearners,
    required this.activeNow,
  });

  final int totalLearners;
  final int activeNow;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalLearners: json['totalLearners'] as int? ?? 0,
      activeNow: json['activeNow'] as int? ?? 0,
    );
  }
}

