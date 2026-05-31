part of 'borrowing_bloc.dart';

abstract class BorrowingEvent extends Equatable {
  const BorrowingEvent();

  @override
  List<Object> get props => [];
}

class FetchAllBorrowing extends BorrowingEvent {
  const FetchAllBorrowing();
}

final class SubmitBorrowing extends BorrowingEvent {
  final String memberId;
  final DateTime borrowDate;
  final DateTime dueDate;
  final String collateral;
  final List<String> bookIds;

  const SubmitBorrowing({
    required this.memberId,
    required this.borrowDate,
    required this.dueDate,
    required this.collateral,
    required this.bookIds,
  });

  @override
  List<Object> get props =>
      [memberId, borrowDate, dueDate, collateral, bookIds];
}
