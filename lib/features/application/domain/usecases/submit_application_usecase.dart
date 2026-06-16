import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/application_entity.dart';
import '../repositories/application_repository.dart';

class SubmitApplicationUseCase {
  final ApplicationRepository repository;
  SubmitApplicationUseCase(this.repository);

  Future<Either<Failure, ApplicationEntity>> call(
      String jobPostId, String? coverLetter) {
    return repository.submitApplication(jobPostId, coverLetter);
  }
}
