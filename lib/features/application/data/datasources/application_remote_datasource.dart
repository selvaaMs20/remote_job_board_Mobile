import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/models/paged_result.dart';
import '../models/application_model.dart';

abstract class ApplicationRemoteDataSource {
  Future<ApplicationModel> submitApplication(
      String jobPostId, String? coverLetter);
  Future<PagedResult<ApplicationModel>> getMyApplications(
      int pageNumber, int pageSize);
}

class ApplicationRemoteDataSourceImpl implements ApplicationRemoteDataSource {
  final Dio dio;

  ApplicationRemoteDataSourceImpl(this.dio);

  @override
  Future<ApplicationModel> submitApplication(
      String jobPostId, String? coverLetter) async {
    try {
      final response = await dio.post(
        ApiConstants.applications,
        data: {
          'jobPostId': jobPostId,
          if (coverLetter != null && coverLetter.isNotEmpty)
            'coverLetter': coverLetter,
        },
      );
      return ApplicationModel.fromJson(response.data);
    } on DioException catch (e) {
      final message = e.response?.data?['message'];
      if (e.response?.statusCode == 409) {
        throw ServerException(
            message ?? 'You have already applied for this job.',
            statusCode: 409);
      }
      throw ServerException(message ?? 'Failed to submit application',
          statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<PagedResult<ApplicationModel>> getMyApplications(
      int pageNumber, int pageSize) async {
    try {
      final response = await dio.get(
        ApiConstants.myApplications,
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
        },
      );
      return PagedResult.fromJson(
        response.data,
        (json) => ApplicationModel.fromJson(json),
      );
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data?['message'] ?? 'Failed to fetch applications',
          statusCode: e.response?.statusCode);
    }
  }
}
