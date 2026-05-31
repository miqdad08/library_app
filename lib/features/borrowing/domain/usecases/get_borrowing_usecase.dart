import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/borrowing_entity.dart';
import '../repositories/borrowing_repository.dart';

class GetBorrowingUseCase extends UseCase<List<BorrowingEntity>, NoParams> {
  final BorrowingRepository _repository;

  GetBorrowingUseCase(this._repository);

  @override
  Future<Either<Failure, List<BorrowingEntity>>> call(NoParams params) {
    return _repository.getAllBorrowing();
  }
}
