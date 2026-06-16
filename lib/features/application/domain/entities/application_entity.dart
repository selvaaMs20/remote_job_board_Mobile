import 'package:equatable/equatable.dart';

class ApplicationEntity extends Equatable {
  final String id;
  final String jobPostId;
  final String jobTitle;
  final String companyName;
  final String applicantName;
  final String? applicantAvatarUrl;
  final String? coverLetter;
  final String status;
  final DateTime appliedAt;

  const ApplicationEntity({
    required this.id,
    required this.jobPostId,
    required this.jobTitle,
    required this.companyName,
    required this.applicantName,
    this.applicantAvatarUrl,
    this.coverLetter,
    required this.status,
    required this.appliedAt,
  });

  @override
  List<Object?> get props => [id, jobPostId, status];
}
