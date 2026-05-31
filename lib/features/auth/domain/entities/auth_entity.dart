import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  final String username;
  final String token;
  final String refreshToken;

  const AuthEntity({
    required this.username,
    required this.token,
    required this.refreshToken,
  });

  @override
  List<Object> get props => [username, token, refreshToken];
}
