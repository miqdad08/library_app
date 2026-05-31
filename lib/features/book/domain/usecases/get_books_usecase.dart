import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/book_entity.dart';
import '../repositories/book_repository.dart';

class GetBooksUseCase extends UseCase<List<BookEntity>, NoParams> {
  final BookRepository _repository;

  GetBooksUseCase(this._repository);

  @override
  Future<Either<Failure, List<BookEntity>>> call(NoParams params) {
    return _repository.getAllBooks();
  }
}
