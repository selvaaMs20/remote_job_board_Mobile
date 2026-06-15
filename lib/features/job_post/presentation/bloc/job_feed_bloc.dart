import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_job_posts_usecase.dart';
import 'job_feed_event.dart';
import 'job_feed_state.dart';

class JobFeedBloc extends Bloc<JobFeedEvent, JobFeedState> {
  final GetJobPostsUseCase getJobPostsUseCase;
  static const int _pageSize = 10;

  JobFeedBloc({required this.getJobPostsUseCase})
      : super(const JobFeedState()) {
    on<JobFeedStarted>(_onStarted);
    on<JobFeedRefreshed>(_onRefreshed);
    on<JobFeedLoadMore>(_onLoadMore);
    on<JobFeedSearchChanged>(_onSearchChanged);
    on<JobFeedFilterChanged>(_onFilterChanged);
    on<JobFeedFiltersCleared>(_onFiltersCleared);
  }

  Future<void> _onStarted(
      JobFeedStarted event, Emitter<JobFeedState> emit) async {
    emit(state.copyWith(status: JobFeedStatus.loading));
    await _fetchJobs(emit, page: 1, replace: true);
  }

  Future<void> _onRefreshed(
      JobFeedRefreshed event, Emitter<JobFeedState> emit) async {
    emit(state.copyWith(status: JobFeedStatus.loading));
    await _fetchJobs(emit, page: 1, replace: true);
  }

  Future<void> _onLoadMore(
      JobFeedLoadMore event, Emitter<JobFeedState> emit) async {
    if (!state.hasMore || state.status == JobFeedStatus.loadingMore) return;
    emit(state.copyWith(status: JobFeedStatus.loadingMore));
    await _fetchJobs(emit, page: state.currentPage + 1, replace: false);
  }

  Future<void> _onSearchChanged(
      JobFeedSearchChanged event, Emitter<JobFeedState> emit) async {
    emit(state.copyWith(
      searchQuery: event.query,
      status: JobFeedStatus.loading,
    ));
    await _fetchJobs(emit, page: 1, replace: true);
  }

  Future<void> _onFilterChanged(
      JobFeedFilterChanged event, Emitter<JobFeedState> emit) async {
    emit(state.copyWith(
      workModeFilter: event.workMode,
      jobTypeFilter: event.jobType,
      experienceLevelFilter: event.experienceLevel,
      status: JobFeedStatus.loading,
    ));
    await _fetchJobs(emit, page: 1, replace: true);
  }

  Future<void> _onFiltersCleared(
      JobFeedFiltersCleared event, Emitter<JobFeedState> emit) async {
    emit(const JobFeedState(status: JobFeedStatus.loading));
    await _fetchJobs(emit, page: 1, replace: true);
  }

  Future<void> _fetchJobs(
    Emitter<JobFeedState> emit, {
    required int page,
    required bool replace,
  }) async {
    final result = await getJobPostsUseCase(GetJobPostsParams(
      pageNumber: page,
      pageSize: _pageSize,
      search: state.searchQuery,
      workMode: state.workModeFilter,
      jobType: state.jobTypeFilter,
      experienceLevel: state.experienceLevelFilter,
    ));

    result.fold(
      (failure) => emit(state.copyWith(
        status: JobFeedStatus.failure,
        errorMessage: failure.message,
      )),
      (pagedResult) {
        final updatedJobs =
            replace ? pagedResult.items : [...state.jobs, ...pagedResult.items];
        emit(state.copyWith(
          status: JobFeedStatus.success,
          jobs: updatedJobs,
          currentPage: page,
          hasMore: pagedResult.hasNextPage,
          totalCount: pagedResult.totalCount,
        ));
      },
    );
  }
}
