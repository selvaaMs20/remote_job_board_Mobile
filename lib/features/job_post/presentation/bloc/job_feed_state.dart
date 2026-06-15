import 'package:equatable/equatable.dart';
import '../../domain/entities/job_post_entity.dart';

enum JobFeedStatus { initial, loading, success, failure, loadingMore }

class JobFeedState extends Equatable {
  final JobFeedStatus status;
  final List<JobPostEntity> jobs;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;
  final int totalCount;
  final String? searchQuery;
  final String? workModeFilter;
  final String? jobTypeFilter;
  final String? experienceLevelFilter;

  const JobFeedState({
    this.status = JobFeedStatus.initial,
    this.jobs = const [],
    this.errorMessage,
    this.currentPage = 1,
    this.hasMore = true,
    this.totalCount = 0,
    this.searchQuery,
    this.workModeFilter,
    this.jobTypeFilter,
    this.experienceLevelFilter,
  });

  JobFeedState copyWith({
    JobFeedStatus? status,
    List<JobPostEntity>? jobs,
    String? errorMessage,
    int? currentPage,
    bool? hasMore,
    int? totalCount,
    String? searchQuery,
    String? workModeFilter,
    String? jobTypeFilter,
    String? experienceLevelFilter,
  }) {
    return JobFeedState(
      status: status ?? this.status,
      jobs: jobs ?? this.jobs,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      totalCount: totalCount ?? this.totalCount,
      searchQuery: searchQuery ?? this.searchQuery,
      workModeFilter: workModeFilter ?? this.workModeFilter,
      jobTypeFilter: jobTypeFilter ?? this.jobTypeFilter,
      experienceLevelFilter:
          experienceLevelFilter ?? this.experienceLevelFilter,
    );
  }

  bool get hasActiveFilters =>
      workModeFilter != null ||
      jobTypeFilter != null ||
      experienceLevelFilter != null ||
      (searchQuery != null && searchQuery!.isNotEmpty);

  @override
  List<Object?> get props => [
        status,
        jobs,
        errorMessage,
        currentPage,
        hasMore,
        totalCount,
        searchQuery,
        workModeFilter,
        jobTypeFilter,
        experienceLevelFilter,
      ];
}
