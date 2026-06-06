import 'auth_controller.dart';

/// Binding for auth module - handles dependency injection
/// This can be used with GetX or as a simple factory
class AuthBinding {
  AuthBinding._();

  // Singleton instance to persist user across screens
  static AuthController? _instance;

  /// Creates and returns a singleton AuthController instance
  static AuthController createController() {
    _instance ??= AuthController();
    return _instance!;
  }

  /// Get the current singleton instance
  static AuthController? get instance => _instance;
}

