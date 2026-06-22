import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProfileStarted extends ProfileEvent {}

class ProfileUpdateRequested extends ProfileEvent {
  final String? title;
  final String? bio;
  final String? location;
  final int yearsOfExperience;
  final String? linkedInUrl;
  final String? gitHubUrl;
  final bool openToWork;
  final List<String> skillIds;

  ProfileUpdateRequested({
    this.title,
    this.bio,
    this.location,
    required this.yearsOfExperience,
    this.linkedInUrl,
    this.gitHubUrl,
    required this.openToWork,
    required this.skillIds,
  });

  @override
  List<Object?> get props => [
        title,
        bio,
        location,
        yearsOfExperience,
        linkedInUrl,
        gitHubUrl,
        openToWork,
        skillIds
      ];
}

class ProfileOpenToWorkToggled extends ProfileEvent {
  final bool value;
  ProfileOpenToWorkToggled(this.value);

  @override
  List<Object> get props => [value];
}
