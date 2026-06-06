import '../../../app/services/api_service.dart';
import '../models/profile_stats.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._apiService);

  final ApiService _apiService;

  Future<ProfileStats> fetchProfileStats(String userId) async {
    final response = await _apiService.get('/api/users/$userId/profile-stats');
    final json = response['data'] as Map<String, dynamic>;
    return ProfileStats.fromJson(json);
  }
}

