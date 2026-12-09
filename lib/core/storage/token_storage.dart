import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userNameKey = 'offline_user_name';
  static const _userEmailKey = 'offline_user_email';

  static const String offlineTokenValue = 'offline_demo_token';

  static Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
  }

  static Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    }
  }

  static Future<void> saveUserProfile({
    required String fullName,
    String? email,
  }) async {
    if (fullName.trim().isNotEmpty) {
      await _storage.write(key: _userNameKey, value: fullName.trim());
    }
    if (email != null && email.trim().isNotEmpty) {
      await _storage.write(key: _userEmailKey, value: email.trim());
    }
  }

  static Future<void> saveOfflineSession({
    required String fullName,
    String? email,
  }) async {
    await _storage.write(key: _accessTokenKey, value: offlineTokenValue);
    await saveUserProfile(fullName: fullName, email: email);
  }

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  static Future<bool> isOfflineSession() async {
    final token = await getAccessToken();
    return token == offlineTokenValue;
  }

  static Future<String?> getSavedUserName() async {
    return await _storage.read(key: _userNameKey);
  }

  static Future<String?> getSavedUserEmail() async {
    return await _storage.read(key: _userEmailKey);
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  static Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userNameKey);
    await _storage.delete(key: _userEmailKey);
  }
}
