import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/usecases/get_book_detail_usecase.dart';
import '../../domain/usecases/get_books_usecase.dart';

part 'book_event.dart';
part 'book_state.dart';

class BookBloc extends Bloc<BookEvent, BookState> {
  final GetBooksUseCase _getBooksUseCase;
  final GetBookDetailUseCase _getBookDetailUseCase;

  BookBloc({
    required GetBooksUseCase getBooksUseCase,
    required GetBookDetailUseCase getBookDetailUseCase,
  })  : _getBooksUseCase = getBooksUseCase,
        _getBookDetailUseCase = getBookDetailUseCase,
        super(const BookInitial()) {
    on<FetchAllBooks>(_onFetchAllBooks);
    on<FetchBookDetail>(_onFetchBookDetail);
    on<SearchBooksQuery>(_onSearchBooksQuery);
  }

  Future<void> _onFetchAllBooks(
    FetchAllBooks event,
    Emitter<BookState> emit,
  ) async {
    emit(const BookLoading());
    final result = await _getBooksUseCase(const NoParams());
    result.fold(
      (failure) => emit(BookError(message: failure.message)),
      (books) => emit(BookLoaded(books: books, filteredBooks: books)),
    );
  }

  Future<void> _onFetchBookDetail(
    FetchBookDetail event,
    Emitter<BookState> emit,
  ) async {
    emit(const BookLoading());
    final result = await _getBookDetailUseCase(
      BookDetailParams(id: event.bookId),
    );
    result.fold(
      (failure) => emit(BookError(message: failure.message)),
      (book) => emit(BookDetailLoaded(book: book)),
    );
  }

  void _onSearchBooksQuery(
    SearchBooksQuery event,
    Emitter<BookState> emit,
  ) {
    final currentState = state;
    if (currentState is BookLoaded) {
      final query = event.query.toLowerCase().trim();
      if (query.isEmpty) {
        emit(currentState.copyWith(
          filteredBooks: currentState.books,
          searchQuery: '',
        ));
        return;
      }
      final filtered = currentState.books.where((book) {
        return book.judulBuku.toLowerCase().contains(query) ||
            book.isbn.toLowerCase().contains(query) ||
            book.rakBuku.toLowerCase().contains(query);
      }).toList();
      emit(currentState.copyWith(
        filteredBooks: filtered,
        searchQuery: event.query,
      ));
    }
  }
}
