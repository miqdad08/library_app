part of 'book_bloc.dart';

abstract class BookEvent extends Equatable {
  const BookEvent();

  @override
  List<Object> get props => [];
}

class FetchAllBooks extends BookEvent {
  const FetchAllBooks();
}

class FetchBookDetail extends BookEvent {
  final String bookId;

  const FetchBookDetail({required this.bookId});

  @override
  List<Object> get props => [bookId];
}

class SearchBooksQuery extends BookEvent {
  final String query;

  const SearchBooksQuery({required this.query});

  @override
  List<Object> get props => [query];
}
