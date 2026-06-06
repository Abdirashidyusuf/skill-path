import 'dart:async';

import '../../app/services/api_service.dart';
import 'datasources/auth_remote_data_source.dart';
import 'models/login_request.dart';
import 'models/user.dart';

/// Controller for authentication logic
class AuthController {
  AuthController({ApiService? apiService})
    : _dataSource = AuthRemoteDataSource(apiService ?? ApiService());

  final AuthRemoteDataSource _dataSource;

  bool _isLoading = false;
  String? _error;
  User? _currentUser;

  bool get isLoading => _isLoading;
  String? get error => _error;
  User? get currentUser => _currentUser;

  /// Login with email and password
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;

    try {
      final request = LoginRequest(email: email, password: password);
      _currentUser = await _dataSource.login(request);
      return true;
    } on TimeoutException {
      _error =
          'Connection timeout. Please check if the server is running and try again.';
      return false;
    } catch (e) {
      String errorMessage = 'An error occurred';

      if (e is ApiException) {
        errorMessage = e.message;
      } else {
        final errorString = e.toString();
        if (errorString.contains('TimeoutException')) {
          errorMessage =
              'Connection timeout. Please check if the server is running and try again.';
        } else if (errorString.contains('SocketException') ||
            errorString.contains('Failed host lookup')) {
          errorMessage =
              'Cannot connect to server. Please check your internet connection and ensure the backend is running.';
        } else if (errorString.contains('ApiException')) {
          final match = RegExp(
            r'ApiException\([^)]*\):\s*(.+)$',
          ).firstMatch(errorString);
          if (match != null && match.groupCount >= 1) {
            errorMessage = match.group(1) ?? errorString;
          } else {
            errorMessage = errorString;
          }
        } else {
          errorMessage = errorString;
        }
      }
      _error = errorMessage;
      return false;
    } finally {
      _isLoading = false;
    }
  }

  /// Register a new user
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;

    try {
      _currentUser = await _dataSource.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      String errorMessage = 'An error occurred';

      if (e is ApiException) {
        errorMessage = e.message;
      } else {
        errorMessage = e.toString();
      }
      _error = errorMessage;
      return false;
    } finally {
      _isLoading = false;
    }
  }

  /// Logout the current user
  void logout() {
    _currentUser = null;
    _error = null;
  }
}
