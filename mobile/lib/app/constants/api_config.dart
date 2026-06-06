import 'package:flutter/foundation.dart' show kIsWeb;

/// API configuration used across the app. Automatically detects platform and sets appropriate base URL.
///
/// **Important Network Configuration:**
/// - Android Emulator: Use `http://10.0.2.2:5000` (default for Android)
/// - iOS Simulator: Use `http://localhost:5000` (default for iOS)
/// - Physical Device (Mobile Hotspot): Use your computer's IP address (e.g., `http://192.168.231.15:5000`)
/// - Web: Use `http://localhost:5000` (default for web)
///
/// **Finding Your IP Address (Windows):**
/// Run: `ipconfig` and look for "Wireless LAN adapter Wi-Fi" -> "IPv4 Address"
/// Common hotspot ranges: 192.168.43.x (Android), 192.168.137.x (Windows), 192.168.x.x
///
/// **Quick Setup for Mobile Hotspot:**
/// 1. Connect computer to phone's mobile hotspot
/// 2. Find IP: Run `ipconfig` (look for Wi-Fi adapter IPv4 address)
/// 3. Run Flutter: `flutter run --dart-define=API_BASE_URL=http://YOUR_IP:5000`
///
/// **Troubleshooting TimeoutException:**
/// If you get a TimeoutException, ensure your phone/emulator and computer are on the same network.
/// For physical devices, connect your computer to the same WiFi network or use mobile hotspot.
class ApiConfig {
  /// Gets the base URL for the API, automatically detecting the platform
  static String get baseUrl {
    // Check if explicitly set via environment variable (highest priority)
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) {
      return envUrl;
    }

    // Auto-detect platform and use appropriate default
    if (kIsWeb) {
      // Web platform - use localhost
      return 'http://localhost:5000';
    }

    // For mobile platforms (Android/iOS), default to Android emulator address
    // Users can override with --dart-define=API_BASE_URL for iOS or physical devices
    return 'http://10.0.2.2:5000';
  }

  static const Duration defaultTimeout = Duration(seconds: 15);
}
