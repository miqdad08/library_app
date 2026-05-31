import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';

class ApiInterceptor extends Interceptor {
  final FlutterSecureStorage _secureStorage;
  final Dio _dio;
  bool _isRefreshing = false;
  final List<Completer<String>> _tokenRefreshQueue = [];

  ApiInterceptor({
    required FlutterSecureStorage secureStorage,
    required Dio dio,
  })  : _secureStorage = secureStorage,
        _dio = dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.read(key: ApiConstants.accessTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    final requestOptions = err.requestOptions;

    // Prevent infinite refresh loop on the refresh endpoint itself
    if (requestOptions.path.contains(ApiConstants.refreshToken) ||
        requestOptions.extra['skipRefresh'] == true) {
      await _clearTokens();
      handler.next(err);
      return;
    }

    if (_isRefreshing) {
      // Wait until the ongoing refresh completes, then retry
      final completer = Completer<String>();
      _tokenRefreshQueue.add(completer);
      try {
        final newToken = await completer.future;
        final response = await _retryRequest(requestOptions, newToken);
        handler.resolve(response);
      } catch (_) {
        handler.next(err);
      }
      return;
    }

    _isRefreshing = true;
    try {
      final newToken = await _performTokenRefresh();
      if (newToken == null) {
        await _clearTokens();
        _resolveQueue(null);
        handler.next(err);
        return;
      }

      _resolveQueue(newToken);
      final response = await _retryRequest(requestOptions, newToken);
      handler.resolve(response);
    } catch (_) {
      await _clearTokens();
      _resolveQueue(null);
      handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }

  Future<String?> _performTokenRefresh() async {
    final refreshToken =
        await _secureStorage.read(key: ApiConstants.refreshTokenKey);
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final response = await _dio.post(
        ApiConstants.refreshToken,
        data: {'refresh_token': refreshToken},
        options: Options(
          extra: {'skipRefresh': true},
        ),
      );

      final data = response.data?['data'];
      final newAccessToken = data?['token'] as String?;
      final newRefreshToken = data?['refresh_token'] as String?;

      if (newAccessToken != null) {
        await _secureStorage.write(
          key: ApiConstants.accessTokenKey,
          value: newAccessToken,
        );
      }
      if (newRefreshToken != null) {
        await _secureStorage.write(
          key: ApiConstants.refreshTokenKey,
          value: newRefreshToken,
        );
      }
      return newAccessToken;
    } catch (_) {
      return null;
    }
  }

  Future<Response<dynamic>> _retryRequest(
    RequestOptions options,
    String newToken,
  ) async {
    options.headers['Authorization'] = 'Bearer $newToken';
    return _dio.fetch(options);
  }

  void _resolveQueue(String? token) {
    for (final completer in _tokenRefreshQueue) {
      if (token != null) {
        completer.complete(token);
      } else {
        completer.completeError(Exception('Token refresh failed'));
      }
    }
    _tokenRefreshQueue.clear();
  }

  Future<void> _clearTokens() async {
    await Future.wait([
      _secureStorage.delete(key: ApiConstants.accessTokenKey),
      _secureStorage.delete(key: ApiConstants.refreshTokenKey),
      _secureStorage.delete(key: ApiConstants.usernameKey),
    ]);
  }
}
