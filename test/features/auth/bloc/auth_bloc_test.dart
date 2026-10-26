// Unit tests for AuthBloc
//
// What is tested:
//   - Initial state is AuthInitial
//   - LoginRequested → AuthLoading → AuthAuthenticated (success)
//   - LoginRequested → AuthLoading → AuthError (failure)
//   - RegisterRequested → AuthLoading → AuthAuthenticated (success)
//   - RegisterRequested → AuthLoading → AuthError (failure)
//   - LogoutRequested → AuthUnauthenticated
//
// Key concepts used:
//   • mocktail's Mock + registerFallbackValue for stubbing use cases
//   • bloc_test's blocTest() to assert state sequences
//   • dartz's Right/Left to simulate success/failure from repository layer

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:remote_job_board/core/errors/failures.dart';
import 'package:remote_job_board/features/auth/domain/entities/auth_entity.dart';
import 'package:remote_job_board/features/auth/domain/usecases/login_usecase.dart';
import 'package:remote_job_board/features/auth/domain/usecases/logout_usecase.dart';
import 'package:remote_job_board/features/auth/domain/usecases/register_usecase.dart';
import 'package:remote_job_board/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:remote_job_board/features/auth/presentation/bloc/auth_event.dart';
import 'package:remote_job_board/features/auth/presentation/bloc/auth_state.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

/// Mock for LoginUseCase — replaces the real network call with a stub.
class MockLoginUseCase extends Mock implements LoginUseCase {}

/// Mock for RegisterUseCase
class MockRegisterUseCase extends Mock implements RegisterUseCase {}

/// Mock for LogoutUseCase
class MockLogoutUseCase extends Mock implements LogoutUseCase {}

// ---------------------------------------------------------------------------
// Test fixtures
// ---------------------------------------------------------------------------

/// A reusable AuthEntity returned by the stubs when login/register succeeds.
const tAuthEntity = AuthEntity(
  accessToken: 'access_token_test',
  refreshToken: 'refresh_token_test',
  name: 'Test User',
  email: 'test@example.com',
  role: 'JobSeeker',
);

void main() {
  // Declare mocks — initialised fresh for every test via setUp().
  late MockLoginUseCase mockLoginUseCase;
  late MockRegisterUseCase mockRegisterUseCase;
  late MockLogoutUseCase mockLogoutUseCase;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockRegisterUseCase = MockRegisterUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
  });

  /// Helper — creates a fresh AuthBloc wired to the mocks.
  AuthBloc buildBloc() => AuthBloc(
        loginUseCase: mockLoginUseCase,
        registerUseCase: mockRegisterUseCase,
        logoutUseCase: mockLogoutUseCase,
      );

  // -------------------------------------------------------------------------
  // Group: initial state
  // -------------------------------------------------------------------------
  group('AuthBloc — initial state', () {
    test('initial state is AuthInitial', () {
      expect(buildBloc().state, isA<AuthInitial>());
    });
  });

  // -------------------------------------------------------------------------
  // Group: LoginRequested
  // -------------------------------------------------------------------------
  group('AuthBloc — LoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] when login succeeds',
      // Concept: when() stubs the use-case call with a successful Right value.
      setUp: () {
        when(() => mockLoginUseCase(any(), any()))
            .thenAnswer((_) async => const Right(tAuthEntity));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        LoginRequested(email: 'test@example.com', password: 'password123'),
      ),
      // blocTest automatically verifies this exact state sequence.
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthAuthenticated>()
            .having((s) => s.auth, 'auth entity', tAuthEntity),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] when login fails',
      setUp: () {
        when(() => mockLoginUseCase(any(), any()))
            .thenAnswer((_) async =>
                const Left(ServerFailure('Invalid credentials')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        LoginRequested(email: 'bad@example.com', password: 'wrong'),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
            (s) => s.message, 'error message', 'Invalid credentials'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] on network failure',
      setUp: () {
        when(() => mockLoginUseCase(any(), any())).thenAnswer((_) async =>
            const Left(NetworkFailure('No internet connection')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        LoginRequested(email: 'test@example.com', password: 'password123'),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
            (s) => s.message, 'error message', 'No internet connection'),
      ],
    );
  });

  // -------------------------------------------------------------------------
  // Group: RegisterRequested
  // -------------------------------------------------------------------------
  group('AuthBloc — RegisterRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] when registration succeeds',
      setUp: () {
        when(() => mockRegisterUseCase(any(), any(), any(), any()))
            .thenAnswer((_) async => const Right(tAuthEntity));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        RegisterRequested(
          name: 'Test User',
          email: 'test@example.com',
          password: 'password123',
          role: 'JobSeeker',
        ),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthAuthenticated>(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] when email is already taken',
      setUp: () {
        when(() => mockRegisterUseCase(any(), any(), any(), any()))
            .thenAnswer((_) async =>
                const Left(ConflictFailure('Email already registered')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        RegisterRequested(
          name: 'Test User',
          email: 'existing@example.com',
          password: 'password123',
          role: 'JobSeeker',
        ),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
            (s) => s.message, 'error message', 'Email already registered'),
      ],
    );
  });

  // -------------------------------------------------------------------------
  // Group: LogoutRequested
  // -------------------------------------------------------------------------
  group('AuthBloc — LogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthUnauthenticated] after logout',
      // Concept: void stub — logoutUseCase returns nothing meaningful.
      setUp: () {
      when(() => mockLogoutUseCase())
          .thenAnswer((_) async => const Right<Failure, bool>(true));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(LogoutRequested()),
      expect: () => [isA<AuthUnauthenticated>()],
      // Verify the use case was actually called exactly once.
      verify: (_) => verify(() => mockLogoutUseCase()).called(1),
    );
  });
}
