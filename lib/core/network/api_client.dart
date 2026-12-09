import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient._();

  static final Dio _dio = _createDio();

  static Dio get dio => _dio;

  static Dio _createDio() {
    final client = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: const {
          'Accept': 'application/json',
        },
        responseType: ResponseType.json,
      ),
    );

    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.data is FormData) {
            options.headers.remove('Content-Type');
          } else {
            options.headers['Content-Type'] ??= 'application/json';
          }

          final token = await TokenStorage.getAccessToken();
          if (token != null &&
              token.isNotEmpty &&
              token != TokenStorage.offlineTokenValue) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final path = error.requestOptions.path;
          final isAuthRoute = path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/auth/otp') ||
              path.contains('/auth/forgot-password');

          if (error.response?.statusCode == 401 && !isAuthRoute) {
            await TokenStorage.clearTokens();
          }
          handler.next(error);
        },
      ),
    );

    return client;
  }

  /// Extracts a clean user-facing error message from Dio/backend responses.
  static String extractErrorMessage(
      Object error, {
        String fallback = 'Something went wrong. Please try again.',
      }) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final message = data['message'] ?? data['error'];
        if (message is String && message.trim().isNotEmpty) {
          return message.trim();
        }
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'Server timeout. Please check your internet or backend connection.';
      }
      if (error.type == DioExceptionType.connectionError) {
        return 'Cannot connect to server. Please verify backend is running.';
      }
    }
    return fallback;
  }
}