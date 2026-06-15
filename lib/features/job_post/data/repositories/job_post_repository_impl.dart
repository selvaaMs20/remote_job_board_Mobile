import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/paged_result.dart';
import '../../domain/entities/job_post_entity.dart';
import '../../domain/repositories/job_post_repository.dart';
import '../datasources/job_post_remote_datasource.dart';

class JobPostRepositoryImpl implements JobPostRepository {
  final JobPostRemoteDataSource remoteDataSource;

  JobPostRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, PagedResult<JobPostEntity>>> getJobPosts({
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
      final result = await remoteDataSource.getJobPosts(
        pageNumber: pageNumber,
        pageSize: pageSize,
        search: search,
        workMode: workMode,
        jobType: jobType,
        experienceLevel: experienceLevel,
        minSalary: minSalary,
        maxSalary: maxSalary,
      );
      return Right(result as PagedResult<JobPostEntity>);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, JobPostEntity>> getJobPostById(String id) async {
    try {
      final result = await remoteDataSource.getJobPostById(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
