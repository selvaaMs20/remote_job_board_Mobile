import 'package:equatable/equatable.dart';

abstract class ApplicationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ApplicationSubmitted extends ApplicationEvent {
  final String jobPostId;
  final String? coverLetter;

  ApplicationSubmitted({
    required this.jobPostId,
    this.coverLetter,
  });

  @override
  List<Object?> get props => [jobPostId, coverLetter];
}

class MyApplicationsStarted extends ApplicationEvent {}

class MyApplicationsLoadMore extends ApplicationEvent {}
