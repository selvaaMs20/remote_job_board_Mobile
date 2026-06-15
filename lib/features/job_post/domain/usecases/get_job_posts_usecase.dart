import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/paged_result.dart';
import '../entities/job_post_entity.dart';
import '../repositories/job_post_repository.dart';

class GetJobPostsParams {
  final int pageNumber;
  final int pageSize;
  final String? search;
  final String? workMode;
  final String? jobType;
  final String? experienceLevel;
  final double? minSalary;
  final double? maxSalary;

  GetJobPostsParams({
    this.pageNumber = 1,
    this.pageSize = 10,
    this.search,
    this.workMode,
    this.jobType,
    this.experienceLevel,
    this.minSalary,
    this.maxSalary,
  });
}

class GetJobPostsUseCase {
  final JobPostRepository repository;
  GetJobPostsUseCase(this.repository);

  Future<Either<Failure, PagedResult<JobPostEntity>>> call(
      GetJobPostsParams params) {
    return repository.getJobPosts(
      pageNumber: params.pageNumber,
      pageSize: params.pageSize,
      search: params.search,
      workMode: params.workMode,
      jobType: params.jobType,
      experienceLevel: params.experienceLevel,
      minSalary: params.minSalary,
      maxSalary: params.maxSalary,
    );
  }
}
