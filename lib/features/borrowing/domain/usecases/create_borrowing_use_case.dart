import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/create_borrowing_entity.dart';
import '../repositories/borrowing_repository.dart';

class CreateBorrowingUseCase
    extends UseCase<CreatedBorrowingEntity, CreateBorrowingParams> {
  final BorrowingRepository _repository;

  CreateBorrowingUseCase(this._repository);

  @override
  Future<Either<Failure, CreatedBorrowingEntity>> call(
    CreateBorrowingParams params,
  ) => _repository.createBorrowing(
    CreateBorrowingEntity(
      memberId: params.memberId,
      borrowDate: params.borrowDate,
      dueDate: params.dueDate,
      collateral: params.collateral,
      details: params.bookIds
          .map((id) => BorrowingDetailItem(bookId: id))
          .toList(),
    ),
  );
}

class CreateBorrowingParams extends Equatable {
  final String memberId;
  final DateTime borrowDate;
  final DateTime dueDate;
  final String collateral;
  final List<String> bookIds;

  const CreateBorrowingParams({
    required this.memberId,
    required this.borrowDate,
    required this.dueDate,
    required this.collateral,
    required this.bookIds,
  });

  @override
  List<Object> get props => [
    memberId,
    borrowDate,
    dueDate,
    collateral,
    bookIds,
  ];
}
