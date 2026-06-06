import '../../../app/services/api_service.dart';
import '../../auth/models/user.dart';

class UserRemoteDataSource {
  UserRemoteDataSource(this._client);

  final ApiService _client;

  Future<List<User>> fetchUsers() async {
    final response = await _client.get('/api/users');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => User.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<User> fetchUser(String userId) async {
    final response = await _client.get('/api/users/$userId');
    return User.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<User> createUser(Map<String, dynamic> data) async {
    final response = await _client.post('/api/users/register', body: data);
    return User.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<User> updateUser(String id, Map<String, dynamic> data) async {
    final response = await _client.patch('/api/users/$id', body: data);
    return User.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteUser(String id) async {
    await _client.delete('/api/users/$id');
  }
}
