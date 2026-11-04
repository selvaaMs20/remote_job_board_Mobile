import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_my_applications_usecase.dart';
import '../../domain/usecases/submit_application_usecase.dart';
import 'application_event.dart';
import 'application_state.dart';
import 'package:remote_job_board/core/analytics/analytics_service.dart';

class ApplicationBloc extends Bloc<ApplicationEvent, ApplicationState> {
  final AnalyticsService analytics;
  final SubmitApplicationUseCase submitApplicationUseCase;
  final GetMyApplicationsUseCase getMyApplicationsUseCase;
  static const int _pageSize = 10;

  ApplicationBloc({
    required this.submitApplicationUseCase,
    required this.getMyApplicationsUseCase,
    required this.analytics,
  }) : super(const ApplicationState()) {
    on<ApplicationSubmitted>(_onSubmitted);
    on<MyApplicationsStarted>(_onMyApplicationsStarted);
    on<MyApplicationsLoadMore>(_onLoadMore);
  }

  Future<void> _onSubmitted(
      ApplicationSubmitted event, Emitter<ApplicationState> emit) async {
    emit(state.copyWith(status: ApplicationStatus.submitting));

    final result =
        await submitApplicationUseCase(event.jobPostId, event.coverLetter);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ApplicationStatus.submitFailure,
          errorMessage: failure.message,
        ),
      ),
      (application) {
        analytics.logJobApplied(event.jobPostId);
        emit(
          state.copyWith(
            status: ApplicationStatus.submitSuccess,
            submittedApplication: application,
          ),
        );
      },
    );
  }

  Future<void> _onMyApplicationsStarted(
      MyApplicationsStarted event, Emitter<ApplicationState> emit) async {
    emit(state.copyWith(status: ApplicationStatus.loadingMyApps));

    final result = await getMyApplicationsUseCase(1, _pageSize);

    result.fold(
      (failure) => emit(state.copyWith(
        status: ApplicationStatus.myAppsFailure,
        errorMessage: failure.message,
      )),
      (paged) => emit(state.copyWith(
        status: ApplicationStatus.myAppsLoaded,
        myApplications: paged.items,
        currentPage: 1,
        hasMore: paged.hasNextPage,
        totalCount: paged.totalCount,
      )),
    );
  }

  Future<void> _onLoadMore(
      MyApplicationsLoadMore event, Emitter<ApplicationState> emit) async {
    if (!state.hasMore || state.status == ApplicationStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(status: ApplicationStatus.loadingMore));

    final result =
        await getMyApplicationsUseCase(state.currentPage + 1, _pageSize);

    result.fold(
      (failure) => emit(state.copyWith(
        status: ApplicationStatus.myAppsLoaded,
      )),
      (paged) => emit(state.copyWith(
        status: ApplicationStatus.myAppsLoaded,
        myApplications: [...state.myApplications, ...paged.items],
        currentPage: state.currentPage + 1,
        hasMore: paged.hasNextPage,
        totalCount: paged.totalCount,
      )),
    );
  }
}
