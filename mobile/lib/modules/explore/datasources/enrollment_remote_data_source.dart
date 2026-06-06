import '../../../app/services/api_service.dart';
import '../models/enrollment.dart';

class EnrollmentRemoteDataSource {
  EnrollmentRemoteDataSource(this._client);

  final ApiService _client;

  Future<List<Enrollment>> fetchUserEnrollments(String userId) async {
    final response = await _client.get('/api/user-skill-enrollments?userId=$userId');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => Enrollment.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

