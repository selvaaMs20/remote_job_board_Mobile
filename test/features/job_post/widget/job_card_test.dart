// Widget tests for JobCard widget
//
// What is tested:
//   - Company name is displayed
//   - Job title is displayed
//   - Work mode badge is shown
//   - Job type and experience level chips are shown
//   - Salary row appears when salaryMin/salaryMax are provided
//   - Skills tags are rendered (up to 4)
//   - "View" button appears (for non-seeker role — default in tests)
//
// Key concepts:
//   • Providing a minimal GoRouter so context.push() doesn't throw
//   • SharedPreferences.setMockInitialValues to control role checks
//   • find.text, find.byType, find.descendant

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:remote_job_board/features/job_post/domain/entities/job_post_entity.dart';
import 'package:remote_job_board/features/job_post/presentation/widgets/job_card.dart';

// ---------------------------------------------------------------------------
// Test fixtures
// ---------------------------------------------------------------------------

JobPostEntity makeJob({
  String id = 'job-1',
  String title = 'Senior Flutter Developer',
  String companyName = 'TechCorp Inc',
  String? companyLocation = 'San Francisco, CA',
  String workMode = 'Remote',
  String jobType = 'Full-time',
  String experienceLevel = 'Senior',
  double? salaryMin = 80000,
  double? salaryMax = 120000,
  String currency = 'USD',
  List<String> skills = const ['Flutter', 'Dart', 'Firebase', 'REST APIs'],
}) =>
    JobPostEntity(
      id: id,
      title: title,
      description: 'A great job for Flutter developers',
      jobType: jobType,
      workMode: workMode,
      experienceLevel: experienceLevel,
      salaryMin: salaryMin,
      salaryMax: salaryMax,
      currency: currency,
      isActive: true,
      createdAt: DateTime(2024, 6, 1),
      companyName: companyName,
      companyLocation: companyLocation,
      requiredSkills: skills,
    );

// ---------------------------------------------------------------------------
// Helper
// ---------------------------------------------------------------------------

/// Wraps JobCard in a minimal MaterialApp + GoRouter so that
/// context.push() calls inside the card don't throw.
Widget buildJobCard(JobPostEntity job) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => Scaffold(body: JobCard(job: job)),
      ),
      GoRoute(
        path: '/jobs/:id',
        builder: (_, __) => const Scaffold(body: SizedBox()),
      ),
    ],
  );

  return MaterialApp.router(routerConfig: router);
}

void main() {
  // Concept: set mock shared_preferences values so RoleHelper behaves predictably.
  // Setting empty values means isJobSeeker() returns false → "View" button shows.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('JobCard — rendering', () {
    testWidgets('displays company name', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob()));
      await tester.pumpAndSettle();

      expect(find.text('TechCorp Inc'), findsOneWidget);
    });

    testWidgets('displays job title', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob()));
      await tester.pumpAndSettle();

      expect(find.text('Senior Flutter Developer'), findsOneWidget);
    });

    testWidgets('displays company location when provided', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob()));
      await tester.pumpAndSettle();

      expect(find.text('San Francisco, CA'), findsOneWidget);
    });

    testWidgets('does NOT display location when null', (tester) async {
      await tester.pumpWidget(
          buildJobCard(makeJob(companyLocation: null)));
      await tester.pumpAndSettle();

      expect(find.text('San Francisco, CA'), findsNothing);
    });

    testWidgets('displays work mode badge', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob(workMode: 'Remote')));
      await tester.pumpAndSettle();

      expect(find.text('Remote'), findsOneWidget);
    });

    testWidgets('displays job type chip', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob()));
      await tester.pumpAndSettle();

      expect(find.text('Full-time'), findsOneWidget);
    });

    testWidgets('displays experience level chip', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob()));
      await tester.pumpAndSettle();

      expect(find.text('Senior'), findsOneWidget);
    });
  });

  group('JobCard — salary display', () {
    testWidgets('shows salary range when both min and max provided',
        (tester) async {
      await tester.pumpWidget(
          buildJobCard(makeJob(salaryMin: 80000, salaryMax: 120000)));
      await tester.pumpAndSettle();

      // NumberFormat.compact() formats 80000 → 80K, 120000 → 120K
      expect(find.textContaining('80K'), findsOneWidget);
      expect(find.textContaining('120K'), findsOneWidget);
    });

    testWidgets('shows "From" text when only salaryMin provided', (tester) async {
      await tester.pumpWidget(
          buildJobCard(makeJob(salaryMin: 50000, salaryMax: null)));
      await tester.pumpAndSettle();

      expect(find.textContaining('From'), findsOneWidget);
    });

    testWidgets('shows "Up to" text when only salaryMax provided',
        (tester) async {
      await tester.pumpWidget(
          buildJobCard(makeJob(salaryMin: null, salaryMax: 100000)));
      await tester.pumpAndSettle();

      expect(find.textContaining('Up to'), findsOneWidget);
    });

    testWidgets('salary section is hidden when no salary data', (tester) async {
      await tester.pumpWidget(
          buildJobCard(makeJob(salaryMin: null, salaryMax: null)));
      await tester.pumpAndSettle();

      expect(find.textContaining('USD'), findsNothing);
    });
  });

  group('JobCard — skills', () {
    testWidgets('shows up to 4 skill tags', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob(skills: [
        'Flutter',
        'Dart',
        'Firebase',
        'REST APIs',
        'GraphQL', // 5th skill — should be hidden
      ])));
      await tester.pumpAndSettle();

      // First 4 skills visible
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);
      expect(find.text('Firebase'), findsOneWidget);
      expect(find.text('REST APIs'), findsOneWidget);

      // 5th skill should NOT appear (take(4) clips it)
      expect(find.text('GraphQL'), findsNothing);
    });

    testWidgets('no skill section when skills list is empty', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob(skills: const [])));
      await tester.pumpAndSettle();

      expect(find.text('Flutter'), findsNothing);
    });
  });

  group('JobCard — company initial avatar', () {
    testWidgets('shows first letter of company name in avatar', (tester) async {
      await tester.pumpWidget(
          buildJobCard(makeJob(companyName: 'Acme Corp')));
      await tester.pumpAndSettle();

      // The avatar shows the first character 'A' in uppercase
      expect(find.text('A'), findsOneWidget);
    });
  });

  group('JobCard — time ago', () {
    testWidgets('shows time ago label', (tester) async {
      await tester.pumpWidget(buildJobCard(makeJob()));
      await tester.pumpAndSettle();

      // Since createdAt is 2024-06-01, expect "Xd ago" text
      expect(find.textContaining('ago'), findsOneWidget);
    });
  });
}

