
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:saampark_student/features/auth/screens/login_screen.dart';
import 'package:saampark_student/features/auth/screens/register_screen.dart';
import 'package:saampark_student/features/dashboard/screens/dashboard_screen.dart';
import 'package:saampark_student/features/onboarding/screens/onboarding_screen.dart';
import 'package:saampark_student/features/shared/screens/student_feature_screen.dart';
import 'package:saampark_student/features/shared/screens/student_screen_catalog.dart';

void main() {
  testWidgets('Login screen displays its main controls', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: StudentLoginScreen()),
    );

    expect(find.text('Saampark'), findsOneWidget);
    expect(find.text('Student Learning Portal'), findsOneWidget);
    expect(find.text('Institute Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Register Now'), findsOneWidget);
  });

  testWidgets('Registration screen displays required fields', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: StudentRegisterScreen()),
    );

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Institute Email'), findsOneWidget);
    expect(find.text('Course / Batch Code'), findsOneWidget);
    expect(find.text('Create Student Account'), findsOneWidget);
  });

  testWidgets('Onboarding provides a path to login', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/login': (_) => const Scaffold(
            body: Text('Login destination'),
          ),
        },
        home: const OnboardingScreen(),
      ),
    );

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Login destination'), findsOneWidget);
  });

  testWidgets(
    'Dashboard displays home content, tabs and bottom navigation',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(home: StudentDashboardScreen()),
      );

      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Saampark Student'), findsOneWidget);
      expect(find.text('Explore Courses'), findsOneWidget);
      expect(find.text('My Courses'), findsAtLeastNWidgets(1));
      expect(find.text('Popular Courses'), findsOneWidget);

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Learning'), findsOneWidget);
      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('Updates'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      await tester.tap(find.text('Learning'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Study Resources'), findsOneWidget);
      expect(find.text('Study Materials'), findsOneWidget);
      expect(find.text('Quick Access'), findsOneWidget);

      await tester.tap(find.text('Schedule'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('All Student Services'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  test('Student app has 28 planned screens', () {
    expect(StudentScreenCatalog.all.length + 5, 28);

    expect(
      StudentScreenCatalog.byRoute('/payment-history'),
      isNotNull,
    );

    expect(
      StudentScreenCatalog.byRoute('/ticket-details'),
      isNotNull,
    );
  });

  testWidgets(
    'Feature screen renders a real empty state rather than demo records',
        (tester) async {
      final definition = StudentScreenCatalog.byRoute('/courses')!;

      await tester.pumpWidget(
        MaterialApp(
          home: StudentFeatureScreen(
            definition: definition,
            initialItems: const [],
          ),
        ),
      );

      await tester.pump();

      expect(find.text('No courses yet'), findsOneWidget);
      expect(
        find.textContaining('will appear here'),
        findsOneWidget,
      );
    },
  );

  final dashboardScreenSizes = <String, Size>{
    'small mobile': const Size(360, 800),
    'standard mobile': const Size(390, 844),
    'large mobile': const Size(430, 932),
    'tablet': const Size(800, 1280),
  };

  for (final entry in dashboardScreenSizes.entries) {
    testWidgets(
      'Dashboard renders without layout exceptions on ${entry.key}',
          (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;

        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const MaterialApp(home: StudentDashboardScreen()),
        );

        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(StudentDashboardScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets(
      'Dashboard renders in ${themeMode.name} theme',
          (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;

        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            themeMode: themeMode,
            home: const StudentDashboardScreen(),
          ),
        );

        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(StudentDashboardScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Dashboard drawer opens and displays its menu items',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(home: StudentDashboardScreen()),
      );

      await tester.pump(const Duration(milliseconds: 300));

      final scaffoldState = tester.state<ScaffoldState>(
        find.byType(Scaffold).first,
      );

      scaffoldState.openDrawer();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(Drawer), findsOneWidget);
      expect(find.text('Student Learning Portal'), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('My Courses'), findsAtLeastNWidgets(1));
      expect(find.text('Study Materials'), findsAtLeastNWidgets(1));
      expect(find.text('Assignments'), findsAtLeastNWidgets(1));

      final drawerScrollable = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      );

      await tester.scrollUntilVisible(
        find.text('Sign Out'),
        200,
        scrollable: drawerScrollable,
      );

      expect(find.text('Sign Out'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
