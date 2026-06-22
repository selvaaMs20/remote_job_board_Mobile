import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/profile_model.dart';
import '../models/skill_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getMyProfile();
  Future<ProfileModel> updateProfile(Map<String, dynamic> data);
  Future<List<SkillModel>> getAllSkills();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final Dio dio;

  ProfileRemoteDataSourceImpl(this.dio);

  @override
  Future<ProfileModel> getMyProfile() async {
    try {
      final response = await dio.get(ApiConstants.profile);
      return ProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? 'Failed to load profile',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<ProfileModel> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await dio.put(
        ApiConstants.profile,
        data: data,
      );
      return ProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? 'Failed to update profile',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<SkillModel>> getAllSkills() async {
    try {
      final response = await dio.get(ApiConstants.skills);
      return (response.data as List)
          .map((e) => SkillModel.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? 'Failed to load skills',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
