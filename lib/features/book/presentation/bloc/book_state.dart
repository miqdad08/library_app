part of 'book_bloc.dart';

abstract class BookState extends Equatable {
  const BookState();

  @override
  List<Object?> get props => [];
}

class BookInitial extends BookState {
  const BookInitial();
}

class BookLoading extends BookState {
  const BookLoading();
}

class BookLoaded extends BookState {
  final List<BookEntity> books;
  final List<BookEntity> filteredBooks;
  final String searchQuery;

  const BookLoaded({
    required this.books,
    required this.filteredBooks,
    this.searchQuery = '',
  });

  BookLoaded copyWith({
    List<BookEntity>? books,
    List<BookEntity>? filteredBooks,
    String? searchQuery,
  }) {
    return BookLoaded(
      books: books ?? this.books,
      filteredBooks: filteredBooks ?? this.filteredBooks,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [books, filteredBooks, searchQuery];
}

class BookDetailLoaded extends BookState {
  final BookEntity book;

  const BookDetailLoaded({required this.book});

  @override
  List<Object?> get props => [book];
}

class BookError extends BookState {
  final String message;

  const BookError({required this.message});

  @override
  List<Object?> get props => [message];
}
