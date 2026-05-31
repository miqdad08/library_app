import '../../domain/entities/auth_entity.dart';

class AuthModel extends AuthEntity {
  const AuthModel({
    required super.username,
    required super.token,
    required super.refreshToken,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return AuthModel(
      username: data['username'] as String? ?? '',
      token: data['token'] as String? ?? '',
      refreshToken: data['refresh_token'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'token': token,
        'refresh_token': refreshToken,
      };

  AuthEntity toEntity() => AuthEntity(
        username: username,
        token: token,
        refreshToken: refreshToken,
      );
}
