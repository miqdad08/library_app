import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

import 'core/network/dio_client.dart';
import 'features/book/data/datasources/book_remote_datasource.dart';
import 'features/book/data/repositories/book_repository_impl.dart';
import 'features/book/domain/repositories/book_repository.dart';
import 'features/book/domain/usecases/get_book_detail_usecase.dart';
import 'features/book/domain/usecases/get_books_usecase.dart';
import 'features/book/presentation/bloc/book_bloc.dart';
import 'features/borrowing/data/datasources/borrowing_remote_datasource.dart';
import 'features/borrowing/data/repositories/borrowing_repository_impl.dart';
import 'features/borrowing/domain/repositories/borrowing_repository.dart';
import 'features/borrowing/domain/usecases/create_borrowing_use_case.dart';
import 'features/borrowing/domain/usecases/get_borrowing_usecase.dart';
import 'features/borrowing/presentation/bloc/borrowing_bloc.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // ─── External ────────────────────────────────────────────────────────────
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
  sl.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);

  final dioClient = DioClient(secureStorage: secureStorage);
  sl.registerLazySingleton<Dio>(() => dioClient.dio);

  // ─── Auth Feature ────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dio: sl(), secureStorage: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerFactory(() => AuthBloc(loginUseCase: sl(), secureStorage: sl()));

  // ─── Buku Feature ────────────────────────────────────────────────────────
  sl.registerLazySingleton<BookRemoteDataSource>(
    () => BookRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<BookRepository>(
    () => BookRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetBooksUseCase(sl()));
  sl.registerLazySingleton(() => GetBookDetailUseCase(sl()));
  sl.registerFactory(
    () => BookBloc(getBooksUseCase: sl(), getBookDetailUseCase: sl()),
  );

  // ─── Peminjaman Feature ──────────────────────────────────────────────────
  sl.registerLazySingleton<BorrowingRemoteDataSource>(
    () => BorrowingRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<BorrowingRepository>(
    () => BorrowingRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetBorrowingUseCase(sl()));
  sl.registerLazySingleton(() => CreateBorrowingUseCase(sl()));
  sl.registerFactory(
    () =>
        BorrowingBloc(getBorrowingUseCase: sl(), createBorrowingUseCase: sl()),
  );
}
