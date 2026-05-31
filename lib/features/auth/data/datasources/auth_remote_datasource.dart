import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/auth_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthModel> login({required String username, required String password});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  AuthRemoteDataSourceImpl({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  }) : _dio = dio,
       _secureStorage = secureStorage;

  @override
  Future<AuthModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        ApiConstants.login,
        data: {'username': username, 'password': password},
      );

      if (res.data['error'] as bool? ?? true) {
        throw ServerException(
          message: res.data['msg'] ?? 'Login gagal',
          statusCode: res.statusCode,
        );
      }

      final authModel = AuthModel.fromJson(res.data as Map<String, dynamic>);

      await Future.wait([
        _secureStorage.write(
          key: ApiConstants.accessTokenKey,
          value: authModel.token,
        ),
        _secureStorage.write(
          key: ApiConstants.refreshTokenKey,
          value: authModel.refreshToken,
        ),
        _secureStorage.write(
          key: ApiConstants.usernameKey,
          value: authModel.username,
        ),
      ]);

      return authModel;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const AuthException(message: 'Username atau password salah');
      }
      throw ServerException(
        message:
            e.response?.data?['msg'] ??
            e.message ??
            'Terjadi kesalahan jaringan',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
