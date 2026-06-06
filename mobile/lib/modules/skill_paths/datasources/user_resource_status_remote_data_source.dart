import '../../../app/services/api_service.dart';

class UserResourceStatusRemoteDataSource {
  UserResourceStatusRemoteDataSource(this._client);

  final ApiService _client;

  /// Mark a resource as done and update skill path progress
  Future<Map<String, dynamic>> markResourceDone(String userId, String resourceId) async {
    final response = await _client.post(
      '/api/user-resource-statuses/mark-done',
      body: {
        'userId': userId,
        'resourceId': resourceId,
      },
    );
    return response['data'] as Map<String, dynamic>;
  }

  /// Fetch user resource statuses
  Future<List<Map<String, dynamic>>> fetchUserResourceStatuses({
    String? userId,
    String? resourceId,
  }) async {
    final queryParams = <String, String>{};
    if (userId != null) queryParams['userId'] = userId;
    if (resourceId != null) queryParams['resourceId'] = resourceId;

    final queryString = queryParams.isEmpty
        ? ''
        : '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';

    final response = await _client.get('/api/user-resource-statuses$queryString');
    final data = response['data'] as List<dynamic>? ?? [];
    return data.map((item) => item as Map<String, dynamic>).toList();
  }
}

