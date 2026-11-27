import 'package:material_ui/material_ui.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/courses/screens/courses_screen.dart';
import '../features/courses/screens/course_details_screen.dart';
import '../features/materials/screens/materials_screen.dart';
import '../features/assignments/screens/assignments_screen.dart';
import '../features/exams/screens/exams_screen.dart';
import '../features/exams/screens/exam_results_screen.dart';
import '../features/attendance/screens/attendance_screen.dart';
import '../features/calendar/screens/calendar_screen.dart';
import '../features/calendar/screens/class_details_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/wallet/screens/wallet_screen.dart';
import '../features/wallet/screens/payment_history_screen.dart';
import '../features/certificates/screens/certificates_screen.dart';
import '../features/referrals/screens/referrals_screen.dart';
import '../features/support/screens/support_screen.dart';
import '../features/support/screens/ticket_details_screen.dart';
import '../features/profile/screens/settings_screen.dart';
import '../features/shared/screens/student_feature_screen.dart';
import '../features/shared/screens/student_screen_catalog.dart';

class AppRouter {
  AppRouter._();

  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings, {
    ValueChanged<ThemeMode>? onThemeModeChanged,
  }) {
    final name = settings.name ?? login;
    Widget page;
    switch (name) {
      case onboarding:
        page = OnboardingScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case login:
        page = StudentLoginScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case register:
        page = const StudentRegisterScreen();
        break;
      case dashboard:
        page = StudentDashboardScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/courses':
        page = CoursesScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/course-details':
        page = CourseDetailsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/materials':
        page = MaterialsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/assignments':
        page = AssignmentsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/exams':
        page = ExamsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/exam-results':
        page = ExamResultsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/attendance':
        page = AttendanceScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/calendar':
        page = CalendarScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/class-details':
        page = ClassDetailsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/notifications':
        page = NotificationsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/profile':
        page = ProfileScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/wallet':
        page = WalletScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/payment-history':
        page = PaymentHistoryScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/certificates':
        page = CertificatesScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/referrals':
        page = ReferralsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/support':
        page = SupportScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/ticket-details':
        page = TicketDetailsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      case '/live-classes':
      case '/recorded-classes':
      case '/enrollments':
      case '/performance':
      case '/redeem-wallet':
        page = StudentFeatureScreen(
          definition: StudentScreenCatalog.byRoute(name)!,
          onThemeModeChanged: onThemeModeChanged,
        );
        break;
      case '/settings':
        page = SettingsScreen(onThemeModeChanged: onThemeModeChanged);
        break;
      default:
        page = StudentLoginScreen(onThemeModeChanged: onThemeModeChanged);
    }
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }
}
