import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/paged_result.dart';
import '../entities/application_entity.dart';
import '../repositories/application_repository.dart';

class GetMyApplicationsUseCase {
  final ApplicationRepository repository;
  GetMyApplicationsUseCase(this.repository);

  Future<Either<Failure, PagedResult<ApplicationEntity>>> call(
      int pageNumber, int pageSize) {
    return repository.getMyApplications(pageNumber, pageSize);
  }
}
