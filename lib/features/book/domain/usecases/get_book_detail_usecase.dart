import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/book_entity.dart';
import '../repositories/book_repository.dart';

class GetBookDetailUseCase extends UseCase<BookEntity, BookDetailParams> {
  final BookRepository _repository;

  GetBookDetailUseCase(this._repository);

  @override
  Future<Either<Failure, BookEntity>> call(BookDetailParams params) {
    return _repository.getBookDetail(params.id);
  }
}

class BookDetailParams extends Equatable {
  final String id;

  const BookDetailParams({required this.id});

  @override
  List<Object> get props => [id];
}
