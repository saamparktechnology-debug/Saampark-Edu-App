import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';

class AuthService {
  AuthService._();

  static String _nameFromEmail(String email) {
    final local = email.trim().split('@').first;
    if (local.isEmpty) return 'Gopal Chandra';
    final parts = local
        .split(RegExp(r'[._-]+'))
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .toList();
    return parts.isEmpty ? 'Gopal Chandra' : parts.join(' ');
  }

  /// Logs in via live backend if reachable, otherwise automatically falls back
  /// to Offline Mode so the app works even when the server is turned off.
  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
          'rolePanel': 'STUDENT',
        },
      );

      final body = response.data ?? <String, dynamic>{};
      final data = body['data'];
      final accessToken = data is Map ? data['accessToken'] : null;
      final refreshToken = data is Map ? data['refreshToken'] : null;

      if (accessToken is! String || accessToken.trim().isEmpty) {
        throw const FormatException(
          'The login API response does not contain data.accessToken.',
        );
      }

      await TokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken is String ? refreshToken : null,
      );
      return false; // online login
    } on DioException catch (error) {
      // Backend server is offline or unreachable -> seamless offline fallback
      if (error.response == null) {
        await TokenStorage.saveOfflineSession(
          fullName: _nameFromEmail(email),
          email: email,
        );
        return true; // offline fallback used
      }
      rethrow;
    }
  }

  /// Registers via live backend if reachable, otherwise creates a local
  /// offline session so users can explore the full app without a server.
  static Future<bool> registerStudent({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post<Map<String, dynamic>>(
        '/auth/student/register',
        data: {
          'fullName': fullName.trim(),
          'email': email.trim(),
          'password': password,
        },
      );

      final body = response.data ?? <String, dynamic>{};
      final data = body['data'];
      final accessToken = data is Map ? data['accessToken'] : null;

      if (body['success'] != true ||
          accessToken is! String ||
          accessToken.trim().isEmpty) {
        final message = body['message'];
        throw StateError(message is String ? message : 'Registration failed.');
      }

      await TokenStorage.saveTokens(accessToken: accessToken);
      return false; // online registration
    } on DioException catch (error) {
      if (error.response == null) {
        await TokenStorage.saveOfflineSession(
          fullName: fullName.trim().isEmpty ? _nameFromEmail(email) : fullName,
          email: email,
        );
        return true; // offline fallback used
      }
      rethrow;
    }
  }

  /// Direct 1-tap Offline Mode login without typing credentials.
  static Future<void> loginOffline() async {
    await TokenStorage.saveOfflineSession(
      fullName: 'Gopal Chandra',
      email: 'gopal@saampark.edu',
    );
  }

  static Future<void> logout() async {
    try {
      final offline = await TokenStorage.isOfflineSession();
      if (!offline) {
        await ApiClient.dio.post('/auth/logout');
      }
    } finally {
      await TokenStorage.clearTokens();
    }
  }

  static String errorMessage(Object error) {
    if (error is DioException) {
      final responseData = error.response?.data;
      if (responseData is Map && responseData['message'] is String) {
        return responseData['message'] as String;
      }
      if (error.response == null) {
        return 'Server offline — continuing in Offline Mode.';
      }
      return 'Request failed (HTTP ${error.response?.statusCode ?? 'unknown'}).';
    }
    if (error is FormatException || error is StateError) {
      return error
          .toString()
          .replaceFirst('FormatException: ', '')
          .replaceFirst('Bad state: ', '');
    }
    return 'Something went wrong. Please try again.';
  }
}
