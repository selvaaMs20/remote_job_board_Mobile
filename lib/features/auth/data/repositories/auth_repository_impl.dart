import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/storage_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SharedPreferences sharedPreferences;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.sharedPreferences,
  });

  @override
  Future<Either<Failure, AuthEntity>> login(
      String email, String password) async {
    try {
      final result = await remoteDataSource.login(email, password);
      await _saveAuthData(result);
      return Right(result);
    } on ServerException catch (e) {
      if (e.statusCode == 401) {
        return const Left(UnauthorizedFailure('Invalid email or password.'));
      }
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> register(
      String name, String email, String password, String role) async {
    try {
      final result =
          await remoteDataSource.register(name, email, password, role);
      await _saveAuthData(result);
      return Right(result);
    } on ServerException catch (e) {
      if (e.statusCode == 409) {
        return const Left(
            ConflictFailure('An account with this email already exists.'));
      }
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> logout() async {
    await sharedPreferences.remove(StorageConstants.accessToken);
    await sharedPreferences.remove(StorageConstants.refreshToken);
    await sharedPreferences.remove(StorageConstants.userRole);
    await sharedPreferences.remove(StorageConstants.userId);
    await sharedPreferences.remove(StorageConstants.userName);
    await sharedPreferences.remove(StorageConstants.userEmail);
    return const Right(true);
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = sharedPreferences.getString(StorageConstants.accessToken);
    return token != null && token.isNotEmpty;
  }

  @override
  Future<String?> getRole() async {
    return sharedPreferences.getString(StorageConstants.userRole);
  }

  Future<void> _saveAuthData(AuthEntity auth) async {
    await sharedPreferences.setString(
        StorageConstants.accessToken, auth.accessToken);
    await sharedPreferences.setString(
        StorageConstants.refreshToken, auth.refreshToken);
    await sharedPreferences.setString(StorageConstants.userRole, auth.role);
    await sharedPreferences.setString(StorageConstants.userName, auth.name);
    await sharedPreferences.setString(StorageConstants.userEmail, auth.email);
  }
}
