import 'package:equatable/equatable.dart';
import '../../domain/entities/application_entity.dart';

enum ApplicationStatus {
  initial,
  submitting,
  submitSuccess,
  submitFailure,
  loadingMyApps,
  myAppsLoaded,
  myAppsFailure,
  loadingMore,
}

class ApplicationState extends Equatable {
  final ApplicationStatus status;
  final ApplicationEntity? submittedApplication;
  final List<ApplicationEntity> myApplications;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;
  final int totalCount;

  const ApplicationState({
    this.status = ApplicationStatus.initial,
    this.submittedApplication,
    this.myApplications = const [],
    this.errorMessage,
    this.currentPage = 1,
    this.hasMore = true,
    this.totalCount = 0,
  });

  ApplicationState copyWith({
    ApplicationStatus? status,
    ApplicationEntity? submittedApplication,
    List<ApplicationEntity>? myApplications,
    String? errorMessage,
    int? currentPage,
    bool? hasMore,
    int? totalCount,
  }) {
    return ApplicationState(
      status: status ?? this.status,
      submittedApplication: submittedApplication ?? this.submittedApplication,
      myApplications: myApplications ?? this.myApplications,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  @override
  List<Object?> get props => [
        status,
        submittedApplication,
        myApplications,
        errorMessage,
        currentPage,
        hasMore,
        totalCount,
      ];
}
