import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;

  ProfileBloc({required this.repository}) : super(const ProfileState()) {
    on<ProfileStarted>(_onStarted);
    on<ProfileUpdateRequested>(_onUpdateRequested);
  }

  Future<void> _onStarted(
      ProfileStarted event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.loading));

    // Load profile and skills in parallel
    final results = await Future.wait([
      repository.getMyProfile(),
      repository.getAllSkills(),
    ]);

    final profileResult = results[0];
    final skillsResult = results[1];

    // Handle results
    profileResult.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.failure,
        errorMessage: failure.message,
      )),
      (profile) {
        skillsResult.fold(
          (_) => emit(state.copyWith(
            status: ProfileStatus.loaded,
            profile: profile as dynamic,
          )),
          (skills) => emit(state.copyWith(
            status: ProfileStatus.loaded,
            profile: profile as dynamic,
            availableSkills: skills as dynamic,
          )),
        );
      },
    );
  }

  Future<void> _onUpdateRequested(
      ProfileUpdateRequested event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.updating));

    final result = await repository.updateProfile({
      'title': event.title,
      'bio': event.bio,
      'location': event.location,
      'yearsOfExperience': event.yearsOfExperience,
      'linkedInUrl': event.linkedInUrl,
      'gitHubUrl': event.gitHubUrl,
      'openToWork': event.openToWork,
      'skillIds': event.skillIds,
    });

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.failure,
        errorMessage: failure.message,
      )),
      (profile) => emit(state.copyWith(
        status: ProfileStatus.updateSuccess,
        profile: profile as dynamic,
      )),
    );
  }
}
