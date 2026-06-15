import '../../domain/entities/job_post_entity.dart';

class JobPostModel extends JobPostEntity {
  const JobPostModel({
    required super.id,
    required super.title,
    required super.description,
    required super.jobType,
    required super.workMode,
    required super.experienceLevel,
    super.salaryMin,
    super.salaryMax,
    required super.currency,
    required super.isActive,
    super.expiresAt,
    required super.createdAt,
    required super.companyName,
    super.companyLogoUrl,
    super.companyLocation,
    required super.requiredSkills,
  });

  factory JobPostModel.fromJson(Map<String, dynamic> json) {
    return JobPostModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      jobType: json['jobType'] ?? '',
      workMode: json['workMode'] ?? '',
      experienceLevel: json['experienceLevel'] ?? '',
      salaryMin: json['salaryMin']?.toDouble(),
      salaryMax: json['salaryMax']?.toDouble(),
      currency: json['currency'] ?? 'USD',
      isActive: json['isActive'] ?? true,
      expiresAt:
          json['expiresAt'] != null ? DateTime.parse(json['expiresAt']) : null,
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      companyName: json['companyName'] ?? '',
      companyLogoUrl: json['companyLogoUrl'],
      companyLocation: json['companyLocation'],
      requiredSkills: json['requiredSkills'] != null
          ? List<String>.from(json['requiredSkills'])
          : [],
    );
  }
}
