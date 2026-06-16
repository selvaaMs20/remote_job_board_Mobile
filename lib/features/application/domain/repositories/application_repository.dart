import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/paged_result.dart';
import '../entities/application_entity.dart';

abstract class ApplicationRepository {
  Future<Either<Failure, ApplicationEntity>> submitApplication(
      String jobPostId, String? coverLetter);
  Future<Either<Failure, PagedResult<ApplicationEntity>>> getMyApplications(
      int pageNumber, int pageSize);
}
