import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/paged_result.dart';
import '../entities/job_post_entity.dart';

abstract class JobPostRepository {
  Future<Either<Failure, PagedResult<JobPostEntity>>> getJobPosts({
    int pageNumber = 1,
    int pageSize = 10,
    String? search,
    String? workMode,
    String? jobType,
    String? experienceLevel,
    double? minSalary,
    double? maxSalary,
  });

  Future<Either<Failure, JobPostEntity>> getJobPostById(String id);
}
