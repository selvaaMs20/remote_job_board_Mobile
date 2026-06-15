import 'package:equatable/equatable.dart';

class JobPostEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String jobType;
  final String workMode;
  final String experienceLevel;
  final double? salaryMin;
  final double? salaryMax;
  final String currency;
  final bool isActive;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final String companyName;
  final String? companyLogoUrl;
  final String? companyLocation;
  final List<String> requiredSkills;

  const JobPostEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.jobType,
    required this.workMode,
    required this.experienceLevel,
    this.salaryMin,
    this.salaryMax,
    required this.currency,
    required this.isActive,
    this.expiresAt,
    required this.createdAt,
    required this.companyName,
    this.companyLogoUrl,
    this.companyLocation,
    required this.requiredSkills,
  });

  @override
  List<Object?> get props => [id, title, companyName];
}
