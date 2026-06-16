import '../../domain/entities/application_entity.dart';

class ApplicationModel extends ApplicationEntity {
  const ApplicationModel({
    required super.id,
    required super.jobPostId,
    required super.jobTitle,
    required super.companyName,
    required super.applicantName,
    super.applicantAvatarUrl,
    super.coverLetter,
    required super.status,
    required super.appliedAt,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'] ?? '',
      jobPostId: json['jobPostId'] ?? '',
      jobTitle: json['jobTitle'] ?? '',
      companyName: json['companyName'] ?? '',
      applicantName: json['applicantName'] ?? '',
      applicantAvatarUrl: json['applicantAvatarUrl'],
      coverLetter: json['coverLetter'],
      status: json['status'] ?? 'Submitted',
      appliedAt:
          DateTime.parse(json['appliedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
