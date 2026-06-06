import '../../../app/services/api_service.dart';
import '../models/dashboard_stats.dart';
import '../models/learner_progress.dart';

class DashboardRemoteDataSource {
  DashboardRemoteDataSource(this._client);

  final ApiService _client;

  /// Fetch dashboard statistics
  Future<DashboardStats> fetchDashboardStats() async {
    final response = await _client.get('/api/dashboard/stats');
    final data = response['data'] as Map<String, dynamic>;
    return DashboardStats.fromJson(data);
  }

  /// Fetch learner progress list with optional filter
  Future<List<LearnerProgress>> fetchLearnerProgress({String? filter}) async {
    final queryParam = filter != null ? '?filter=$filter' : '';
    final response = await _client.get('/api/dashboard/learner-progress$queryParam');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => LearnerProgress.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

