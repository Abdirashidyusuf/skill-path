import '../../../app/services/api_service.dart';
import '../models/login_request.dart';
import '../models/user.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final ApiService _client;

  Future<User> login(LoginRequest request) async {
    final response = await _client.post(
      '/api/users/login',
      body: request.toJson(),
    );
    return User.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<User> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      '/api/users/register',
      body: {
        'fullName': fullName,
        'email': email,
        'password': password,
      },
    );
    return User.fromJson(response['data'] as Map<String, dynamic>);
  }
}

