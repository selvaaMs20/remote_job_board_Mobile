import 'package:equatable/equatable.dart';
import '../../domain/entities/profile_entity.dart';
import '../../data/models/skill_model.dart';

enum ProfileStatus {
  initial,
  loading,
  loaded,
  updating,
  updateSuccess,
  failure
}

class ProfileState extends Equatable {
  final ProfileStatus status;
  final ProfileEntity? profile;
  final List<SkillModel> availableSkills;
  final String? errorMessage;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile,
    this.availableSkills = const [],
    this.errorMessage,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    ProfileEntity? profile,
    List<SkillModel>? availableSkills,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      availableSkills: availableSkills ?? this.availableSkills,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, profile, availableSkills, errorMessage];
}
