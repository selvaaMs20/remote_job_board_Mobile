import 'package:dio/dio.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/models/paged_result.dart';
import '../models/job_post_model.dart';

abstract class JobPostRemoteDataSource {
  Future<PagedResult<JobPostModel>> getJobPosts({
    int pageNumber = 1,
    int pageSize = 10,
    String? search,
    String? workMode,
    String? jobType,
    String? experienceLevel,
    double? minSalary,
    double? maxSalary,
  });

  Future<JobPostModel> getJobPostById(String id);
}

class JobPostRemoteDataSourceImpl implements JobPostRemoteDataSource {
  final Dio dio;

  JobPostRemoteDataSourceImpl(this.dio);

  @override
  Future<PagedResult<JobPostModel>> getJobPosts({
    int pageNumber = 1,
    int pageSize = 10,
    String? search,
    String? workMode,
    String? jobType,
    String? experienceLevel,
    double? minSalary,
    double? maxSalary,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'pageNumber': pageNumber,
        'pageSize': pageSize,
        if (search != null && search.isNotEmpty) 'search': search,
        if (workMode != null) 'workMode': workMode,
        if (jobType != null) 'jobType': jobType,
        if (experienceLevel != null) 'experienceLevel': experienceLevel,
        if (minSalary != null) 'minSalary': minSalary,
        if (maxSalary != null) 'maxSalary': maxSalary,
      };

      final response = await dio.get(
        ApiConstants.jobPosts,
        queryParameters: queryParams,
      );

      return PagedResult.fromJson(
        response.data,
        (json) => JobPostModel.fromJson(json),
      );
    } on DioException catch (e) {
      FirebaseCrashlytics.instance
          .recordError(e, e.stackTrace, reason: 'fetchJobs failed');
      throw ServerException(
        e.response?.data?['message'] ?? 'Failed to fetch jobs',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<JobPostModel> getJobPostById(String id) async {
    try {
      final response = await dio.get('${ApiConstants.jobPosts}/$id');
      return JobPostModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? 'Job post not found',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
