import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/borrowing_entity.dart';
import '../../domain/entities/create_borrowing_entity.dart';
import '../../domain/repositories/borrowing_repository.dart';
import '../datasources/borrowing_remote_datasource.dart';

class BorrowingRepositoryImpl implements BorrowingRepository {
  final BorrowingRemoteDataSource _remoteDataSource;

  BorrowingRepositoryImpl({required BorrowingRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, List<BorrowingEntity>>> getAllBorrowing() async {
    try {
      final data = await _remoteDataSource.getAllBorrowing();
      return Right(data.map((m) => m.toEntity()).toList());
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CreatedBorrowingEntity>> createBorrowing(
    CreateBorrowingEntity request,
  ) async {
    try {
      final model = await _remoteDataSource.createBorrowing(request);
      return Right(model.toEntity());
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
