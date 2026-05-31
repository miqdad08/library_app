import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/borrowing_entity.dart';
import '../entities/create_borrowing_entity.dart';

abstract class BorrowingRepository {
  Future<Either<Failure, List<BorrowingEntity>>> getAllBorrowing();

  Future<Either<Failure, CreatedBorrowingEntity>> createBorrowing(
    CreateBorrowingEntity request,
  );
}
