import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/usecases/login_usecase.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final FlutterSecureStorage _secureStorage;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required FlutterSecureStorage secureStorage,
  }) : _loginUseCase = loginUseCase,
       _secureStorage = secureStorage,
       super(const AuthInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<AuthCheckRequested>(_onAuthCheckRequested);
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _loginUseCase(
      LoginParams(username: event.username, password: event.password),
    );

    result.fold(
      (failure) => emit(AuthFailure(message: failure.message)),
      (authEntity) => emit(AuthSuccess(authEntity: authEntity)),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthUnauthenticated());
    await Future.wait([
      _secureStorage.delete(key: ApiConstants.accessTokenKey),
      _secureStorage.delete(key: ApiConstants.refreshTokenKey),
      _secureStorage.delete(key: ApiConstants.usernameKey),
    ]);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final token = await _secureStorage.read(key: ApiConstants.accessTokenKey);
    if (token != null && token.isNotEmpty) {
      final username =
          await _secureStorage.read(key: ApiConstants.usernameKey) ?? '';
      final refreshToken =
          await _secureStorage.read(key: ApiConstants.refreshTokenKey) ?? '';
      emit(
        AuthSuccess(
          authEntity: AuthEntity(
            username: username,
            token: token,
            refreshToken: refreshToken,
          ),
        ),
      );
    } else {
      emit(const AuthUnauthenticated());
    }
  }
}
