import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/profile_entity.dart';
import '../../data/models/skill_model.dart';

abstract class ProfileRepository {
  Future<Either<Failure, ProfileEntity>> getMyProfile();
  Future<Either<Failure, ProfileEntity>> updateProfile(
      Map<String, dynamic> data);
  Future<Either<Failure, List<SkillModel>>> getAllSkills();
}
