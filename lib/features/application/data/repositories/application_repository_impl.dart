import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/paged_result.dart';
import '../../domain/entities/application_entity.dart';
import '../../domain/repositories/application_repository.dart';
import '../datasources/application_remote_datasource.dart';

class ApplicationRepositoryImpl implements ApplicationRepository {
  final ApplicationRemoteDataSource remoteDataSource;

  ApplicationRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, ApplicationEntity>> submitApplication(
      String jobPostId, String? coverLetter) async {
    try {
      final result =
          await remoteDataSource.submitApplication(jobPostId, coverLetter);
      return Right(result);
    } on ServerException catch (e) {
      if (e.statusCode == 409) {
        return Left(ConflictFailure(e.message));
      }
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, PagedResult<ApplicationEntity>>> getMyApplications(
      int pageNumber, int pageSize) async {
    try {
      final result =
          await remoteDataSource.getMyApplications(pageNumber, pageSize);
      return Right(result as PagedResult<ApplicationEntity>);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
