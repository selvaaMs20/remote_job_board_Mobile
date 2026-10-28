import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String id;
  final String name;
  final String? avatarUrl;
  final String? title;
  final String? bio;
  final String? resumeUrl;
  final String? location;
  final int yearsOfExperience;
  final String? linkedInUrl;
  final String? gitHubUrl;
  final bool openToWork;
  final List<String> skills;

  const ProfileEntity({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.title,
    this.bio,
    this.resumeUrl,
    this.location,
    required this.yearsOfExperience,
    this.linkedInUrl,
    this.gitHubUrl,
    required this.openToWork,
    required this.skills,
  });

  @override
  List<Object?> get props => [id, name, openToWork, skills];
}
