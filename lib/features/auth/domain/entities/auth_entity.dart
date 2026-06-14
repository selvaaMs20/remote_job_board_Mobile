import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String name;
  final String email;
  final String role;

  const AuthEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.name,
    required this.email,
    required this.role,
  });

  @override
  List<Object> get props => [accessToken, refreshToken, name, email, role];
}
