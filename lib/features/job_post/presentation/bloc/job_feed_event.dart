import 'package:equatable/equatable.dart';

abstract class JobFeedEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class JobFeedStarted extends JobFeedEvent {}

class JobFeedRefreshed extends JobFeedEvent {}

class JobFeedLoadMore extends JobFeedEvent {}

class JobFeedSearchChanged extends JobFeedEvent {
  final String query;
  JobFeedSearchChanged(this.query);

  @override
  List<Object> get props => [query];
}

class JobFeedFilterChanged extends JobFeedEvent {
  final String? workMode;
  final String? jobType;
  final String? experienceLevel;

  JobFeedFilterChanged({
    this.workMode,
    this.jobType,
    this.experienceLevel,
  });

  @override
  List<Object?> get props => [workMode, jobType, experienceLevel];
}

class JobFeedFiltersCleared extends JobFeedEvent {}
