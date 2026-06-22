import '../../domain/entities/profile_entity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.id,
    required super.name,
    super.avatarUrl,
    super.title,
    super.bio,
    super.resumeUrl,
    super.location,
    required super.yearsOfExperience,
    super.linkedInUrl,
    super.gitHubUrl,
    required super.openToWork,
    required super.skills,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      avatarUrl: json['avatarUrl'],
      title: json['title'],
      bio: json['bio'],
      resumeUrl: json['resumeUrl'],
      location: json['location'],
      yearsOfExperience: json['yearsOfExperience'] ?? 0,
      linkedInUrl: json['linkedInUrl'],
      gitHubUrl: json['gitHubUrl'],
      openToWork: json['openToWork'] ?? true,
      skills: json['skills'] != null ? List<String>.from(json['skills']) : [],
    );
  }
}
