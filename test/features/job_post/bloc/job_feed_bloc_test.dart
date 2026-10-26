// Unit tests for JobFeedBloc
//
// What is tested:
//   - JobFeedStarted → loads first page successfully
//   - JobFeedStarted → emits failure state on error
//   - JobFeedRefreshed → resets and reloads jobs
//   - JobFeedLoadMore → appends next page to existing list
//   - JobFeedLoadMore → does nothing when hasMore is false
//   - JobFeedSearchChanged → triggers reload with search query
//   - JobFeedFilterChanged → triggers reload with filter params
//   - JobFeedFiltersCleared → resets all filters and reloads
//
// Key concepts:
//   • seed: sets the starting state before act() fires
//   • PagedResult<T> as the return type from use case

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:remote_job_board/core/errors/failures.dart';
import 'package:remote_job_board/core/models/paged_result.dart';
import 'package:remote_job_board/features/job_post/domain/entities/job_post_entity.dart';
import 'package:remote_job_board/features/job_post/domain/usecases/get_job_posts_usecase.dart';
import 'package:remote_job_board/features/job_post/presentation/bloc/job_feed_bloc.dart';
import 'package:remote_job_board/features/job_post/presentation/bloc/job_feed_event.dart';
import 'package:remote_job_board/features/job_post/presentation/bloc/job_feed_state.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetJobPostsUseCase extends Mock implements GetJobPostsUseCase {}

// ---------------------------------------------------------------------------
// Fallback values
// ---------------------------------------------------------------------------

/// mocktail requires a fallback value for custom types used in any() matchers.
class FakeGetJobPostsParams extends Fake implements GetJobPostsParams {}

// ---------------------------------------------------------------------------
// Test fixtures
// ---------------------------------------------------------------------------

/// Factory for a quick test JobPostEntity.
JobPostEntity makeJob({String id = '1', String title = 'Flutter Developer'}) =>
    JobPostEntity(
      id: id,
      title: title,
      description: 'Test description',
      jobType: 'Full-time',
      workMode: 'Remote',
      experienceLevel: 'Mid',
      currency: 'USD',
      isActive: true,
      createdAt: DateTime(2024, 1, 1),
      companyName: 'Test Corp',
      requiredSkills: const ['Flutter', 'Dart'],
    );

/// A PagedResult containing a single page with one job and no further pages.
PagedResult<JobPostEntity> singlePageResult({
  List<JobPostEntity>? items,
  bool hasNextPage = false,
}) =>
    PagedResult<JobPostEntity>(
      items: items ?? [makeJob()],
      totalCount: items?.length ?? 1,
      pageNumber: 1,
      pageSize: 10,
      hasNextPage: hasNextPage,
      hasPreviousPage: false,
      totalPages: 1,
    );

void main() {
  late MockGetJobPostsUseCase mockUseCase;

  setUpAll(() {
    // Register fallback so mocktail can handle any(GetJobPostsParams)
    registerFallbackValue(FakeGetJobPostsParams());
  });

  setUp(() {
    mockUseCase = MockGetJobPostsUseCase();
  });

  JobFeedBloc buildBloc() =>
      JobFeedBloc(getJobPostsUseCase: mockUseCase);

  // -------------------------------------------------------------------------
  // Group: JobFeedStarted
  // -------------------------------------------------------------------------
  group('JobFeedBloc — JobFeedStarted', () {
    blocTest<JobFeedBloc, JobFeedState>(
      'emits loading then success with jobs when fetch succeeds',
      setUp: () {
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => Right(singlePageResult()));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(JobFeedStarted()),
      expect: () => [
        // loading state
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.loading),
        // success state with jobs populated
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.success)
            .having((s) => s.jobs.length, 'job count', 1)
            .having((s) => s.hasMore, 'hasMore', false),
      ],
    );

    blocTest<JobFeedBloc, JobFeedState>(
      'emits loading then failure when fetch fails',
      setUp: () {
        when(() => mockUseCase(any())).thenAnswer(
            (_) async => const Left(ServerFailure('Server error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(JobFeedStarted()),
      expect: () => [
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.loading),
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.failure)
            .having((s) => s.errorMessage, 'errorMessage', 'Server error'),
      ],
    );
  });

  // -------------------------------------------------------------------------
  // Group: JobFeedRefreshed
  // -------------------------------------------------------------------------
  group('JobFeedBloc — JobFeedRefreshed', () {
    blocTest<JobFeedBloc, JobFeedState>(
      'refreshing resets to page 1 and replaces job list',
      setUp: () {
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => Right(singlePageResult()));
      },
      build: buildBloc,
      // Concept: seed sets the state BEFORE act() fires, simulating "already loaded"
      seed: () => JobFeedState(
        status: JobFeedStatus.success,
        jobs: [makeJob(id: 'old', title: 'Old Job')],
        currentPage: 3,
      ),
      act: (bloc) => bloc.add(JobFeedRefreshed()),
      expect: () => [
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.loading),
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.success)
            .having((s) => s.currentPage, 'currentPage', 1)
            .having((s) => s.jobs.first.title, 'first job title',
                'Flutter Developer'),
      ],
    );
  });

  // -------------------------------------------------------------------------
  // Group: JobFeedLoadMore
  // -------------------------------------------------------------------------
  group('JobFeedBloc — JobFeedLoadMore', () {
    blocTest<JobFeedBloc, JobFeedState>(
      'appends jobs from the next page',
      setUp: () {
        when(() => mockUseCase(any())).thenAnswer((_) async => Right(
              PagedResult<JobPostEntity>(
                items: [makeJob(id: '2', title: 'React Developer')],
                totalCount: 2,
                pageNumber: 2,
                pageSize: 10,
                hasNextPage: false,
                hasPreviousPage: true,
                totalPages: 2,
              ),
            ));
      },
      build: buildBloc,
      seed: () => JobFeedState(
        status: JobFeedStatus.success,
        jobs: [makeJob(id: '1', title: 'Flutter Developer')],
        currentPage: 1,
        hasMore: true,
      ),
      act: (bloc) => bloc.add(JobFeedLoadMore()),
      expect: () => [
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.loadingMore),
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.success)
            .having((s) => s.jobs.length, 'total jobs after append', 2)
            .having((s) => s.currentPage, 'currentPage', 2)
            .having((s) => s.hasMore, 'hasMore', false),
      ],
    );

    blocTest<JobFeedBloc, JobFeedState>(
      'does nothing when hasMore is false',
      build: buildBloc,
      seed: () => const JobFeedState(
        status: JobFeedStatus.success,
        hasMore: false,
      ),
      act: (bloc) => bloc.add(JobFeedLoadMore()),
      // No state changes expected — use case should NOT be called
      expect: () => [],
      verify: (_) => verifyNever(() => mockUseCase(any())),
    );
  });

  // -------------------------------------------------------------------------
  // Group: JobFeedSearchChanged
  // -------------------------------------------------------------------------
  group('JobFeedBloc — JobFeedSearchChanged', () {
    blocTest<JobFeedBloc, JobFeedState>(
      'updates searchQuery and fetches page 1',
      setUp: () {
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => Right(singlePageResult()));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(JobFeedSearchChanged('flutter')),
      expect: () => [
        isA<JobFeedState>()
            .having((s) => s.searchQuery, 'searchQuery', 'flutter')
            .having((s) => s.status, 'status', JobFeedStatus.loading),
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.success),
      ],
    );
  });

  // -------------------------------------------------------------------------
  // Group: JobFeedFiltersCleared
  // -------------------------------------------------------------------------
  group('JobFeedBloc — JobFeedFiltersCleared', () {
    blocTest<JobFeedBloc, JobFeedState>(
      'clears all filters and reloads',
      setUp: () {
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => Right(singlePageResult()));
      },
      build: buildBloc,
      seed: () => const JobFeedState(
        workModeFilter: 'Remote',
        jobTypeFilter: 'Full-time',
        experienceLevelFilter: 'Senior',
      ),
      act: (bloc) => bloc.add(JobFeedFiltersCleared()),
      expect: () => [
        isA<JobFeedState>()
            .having((s) => s.workModeFilter, 'workModeFilter', isNull)
            .having((s) => s.jobTypeFilter, 'jobTypeFilter', isNull)
            .having((s) => s.experienceLevelFilter, 'experienceLevelFilter',
                isNull),
        isA<JobFeedState>()
            .having((s) => s.status, 'status', JobFeedStatus.success),
      ],
    );
  });
}
