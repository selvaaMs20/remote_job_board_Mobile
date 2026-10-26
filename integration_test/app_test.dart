// Integration test — Login Flow
//
// What is tested (end-to-end, on real device/emulator):
//   1. App launches and shows the Login page
//   2. Submitting empty form shows validation errors
//   3. Entering invalid email shows format error
//   4. Entering valid credentials submits and (when backend responds) navigates
//
// Key concepts:
//   • IntegrationTestWidgetsFlutterBinding.ensureInitialized() instead of
//     TestWidgetsFlutterBinding — this runs against the real app
//   • app.main() boots your full app, including DI and router
//   • pumpAndSettle() waits for all animations and async operations to finish
//
// HOW TO RUN:
//   flutter test integration_test/app_test.dart -d windows
//   flutter test integration_test/app_test.dart -d chrome
//
// NOTE: This test hits the real backend. Use a staging environment or add a
//       Dio interceptor in your DI container for CI environments.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';

import 'package:remote_job_board/main.dart' as app;

void main() {
  // IMPORTANT: Must be the first line in integration tests.
  // This replaces the standard WidgetsFlutterBinding with the integration-test
  // version that can communicate results to the test runner.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Integration Test — Login Flow', () {
    // -------------------------------------------------------------------------
    // Test 1: App launches and shows Login screen
    // -------------------------------------------------------------------------
    testWidgets('app launches and displays the login page', (tester) async {
      // Boot the full app — this runs main() which initialises DI, router, etc.
      app.main();

      // pumpAndSettle waits until all animations and pending frames resolve.
      // On first launch it waits for the splash/redirect to login.
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // The login page must be visible
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Test 2: Empty form shows validation errors
    // -------------------------------------------------------------------------
    testWidgets('shows validation errors on empty form submission',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Tap Sign in with no data entered
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Test 3: Invalid email shows format error
    // -------------------------------------------------------------------------
    testWidgets('shows error for invalid email format', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Enter a badly formatted email
      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'not-an-email');

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Test 4: Password visibility toggle
    // -------------------------------------------------------------------------
    testWidgets('password visibility toggle shows and hides password',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Enter a password
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'mySecret123');
      await tester.pumpAndSettle();

      // The eye icon is for visibility_outlined when password is hidden
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      // Tap the toggle
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();

      // Now it should show visibility_off_outlined
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Test 5: Navigate to Register
    // -------------------------------------------------------------------------
    testWidgets('tapping Sign up navigates to Register page', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      await tester.tap(find.text('Sign up'));
      await tester.pumpAndSettle();

      // Register page should be visible — look for its title text
      // (adjust this finder to match your actual RegisterPage headline)
      expect(find.text('Create account'), findsOneWidget);
    });

    // -------------------------------------------------------------------------
    // Test 6: Successful login navigates to Job Feed (LIVE — requires backend)
    //
    // NOTE: This test is commented out by default because it requires a live
    // backend and real credentials. Uncomment and replace credentials to run.
    // -------------------------------------------------------------------------
    //
    // testWidgets('valid credentials navigate to job feed', (tester) async {
    //   app.main();
    //   await tester.pumpAndSettle(const Duration(seconds: 3));
    //
    //   await tester.enterText(
    //       find.byType(TextFormField).first, 'testseeker@example.com');
    //   await tester.enterText(
    //       find.byType(TextFormField).last, 'TestPassword123!');
    //
    //   await tester.tap(find.text('Sign in'));
    //
    //   // Allow time for network request to complete
    //   await tester.pumpAndSettle(const Duration(seconds: 5));
    //
    //   // Should navigate to job feed
    //   expect(find.text('Jobs'), findsOneWidget);
    // });
  });
}

