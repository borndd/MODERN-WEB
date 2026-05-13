import 'dart:io' show Platform;

class ApiConfig {
  /// Base URL берётся из --dart-define=API_URL=...
  /// Если не задан — выбирается разумный дефолт по платформе:
  ///   - Android emulator → 10.0.2.2 (loopback хоста)
  ///   - iOS simulator / desktop → localhost
  ///   - реальное устройство → ставь LAN-IP через --dart-define
  static const String _override = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (Platform.isAndroid) return 'http://10.0.2.2:8000/api';
    return 'http://127.0.0.1:8000/api';
  }

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}

class StorageKeys {
  static const String authToken = 'auth_token';
  static const String userPayload = 'user_payload';
}
