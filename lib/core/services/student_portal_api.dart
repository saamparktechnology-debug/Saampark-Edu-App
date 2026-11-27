import 'package:dio/dio.dart';

import '../network/api_client.dart';
import '../storage/token_storage.dart';

class StudentPortalApi {
  StudentPortalApi._();

  static Future<bool> _isOffline() => TokenStorage.isOfflineSession();

  static List<Map<String, dynamic>> _asList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (raw is Map) {
      for (final key in [
        'items',
        'records',
        'notifications',
        'referrals',
        'redemptions',
        'data',
      ]) {
        if (raw[key] is List) {
          return (raw[key] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
      return [Map<String, dynamic>.from(raw)];
    }
    return const [];
  }

  static Future<List<Map<String, dynamic>>> fetchRouteData(String route) async {
    try {
      if (await _isOffline()) return const [];
      final token = await TokenStorage.getAccessToken();
      if (token == null || token.isEmpty) return const [];
    } catch (_) {
      return const [];
    }

    switch (route) {
      case '/courses':
      case '/course-details':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/courses');
        return _asList(res.data?['data']);

      case '/enrollments':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/enrollments');
        return _asList(res.data?['data']);

      case '/materials':
        final enrRes =
            await ApiClient.dio.get<Map<String, dynamic>>('/enrollments');
        final enrollments = _asList(enrRes.data?['data']);
        if (enrollments.isEmpty) return const [];
        final firstCourseId = enrollments.first['courseId'] ??
            (enrollments.first['course'] is Map
                ? enrollments.first['course']['id']
                : null);
        if (firstCourseId == null) return const [];
        final matRes = await ApiClient.dio
            .get<Map<String, dynamic>>('/materials/courses/$firstCourseId');
        return _asList(matRes.data?['data']);

      case '/live-classes':
      case '/class-details':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/live-classes');
        return _asList(res.data?['data']);

      case '/recorded-classes':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/recordings');
        return _asList(res.data?['data']);

      case '/attendance':
        final res = await ApiClient.dio
            .get<Map<String, dynamic>>('/attendance/sessions');
        return _asList(res.data?['data']);

      case '/assignments':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/assignments');
        return _asList(res.data?['data']);

      case '/exams':
      case '/exam-results':
        final res = await ApiClient.dio.get<Map<String, dynamic>>('/exams');
        return _asList(res.data?['data']);

      case '/performance':
        final res = await ApiClient.dio
            .get<Map<String, dynamic>>('/exams/performance');
        return _asList(res.data?['data']);

      case '/certificates':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/certificates');
        return _asList(res.data?['data']);

      case '/wallet':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/wallets/me');
        return _asList(res.data?['data']);

      case '/redeem-wallet':
        final res = await ApiClient.dio
            .get<Map<String, dynamic>>('/wallets/redemptions');
        return _asList(res.data?['data']);

      case '/payment-history':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/payments');
        return _asList(res.data?['data']);

      case '/referrals':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/referrals');
        return _asList(res.data?['data']);

      case '/calendar':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/calendar/events');
        return _asList(res.data?['data']);

      case '/notifications':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/notifications');
        return _asList(res.data?['data']);

      case '/profile':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/calendar/profile');
        return _asList(res.data?['data']);

      case '/support':
      case '/ticket-details':
        final res =
            await ApiClient.dio.get<Map<String, dynamic>>('/support/tickets');
        return _asList(res.data?['data']);

      default:
        return const [];
    }
  }

  static Future<void> submitAttendanceCode(
    String sessionId,
    String code,
  ) async {
    await ApiClient.dio.post<Map<String, dynamic>>(
      '/attendance/sessions/$sessionId/submit-code',
      data: {'code': code.trim()},
    );
  }

  static Future<void> createSupportTicket({
    required String subject,
    required String description,
    String category = 'TECHNICAL',
    String priority = 'MEDIUM',
  }) async {
    await ApiClient.dio.post<Map<String, dynamic>>(
      '/support/tickets',
      data: {
        'category': category,
        'priority': priority,
        'subject': subject.trim(),
        'description': description.trim(),
      },
    );
  }

  static Future<void> requestUpiRedemption({
    required double amount,
    required String upiId,
  }) async {
    await ApiClient.dio.post<Map<String, dynamic>>(
      '/wallets/redemptions',
      data: {
        'amount': amount,
        'upiId': upiId.trim(),
        'idempotencyKey': 'mob_${DateTime.now().millisecondsSinceEpoch}',
      },
    );
  }

  static Future<void> markAllNotificationsRead() async {
    await ApiClient.dio
        .post<Map<String, dynamic>>('/notifications/read-all');
  }

  static String errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }
      if (error.response == null) {
        return 'Unable to reach server. Please check your internet connection.';
      }
      return 'Request failed (HTTP ${error.response?.statusCode ?? 'unknown'}).';
    }
    return 'Something went wrong. Please try again.';
  }
}
