import 'package:equatable/equatable.dart';

class BorrowingDetailItem extends Equatable {
  final String bookId;

  const BorrowingDetailItem({required this.bookId});

  @override
  List<Object> get props => [bookId];
}

class CreateBorrowingEntity extends Equatable {
  final String memberId;
  final DateTime borrowDate;
  final DateTime dueDate;
  final String collateral;
  final List<BorrowingDetailItem> details;

  const CreateBorrowingEntity({
    required this.memberId,
    required this.borrowDate,
    required this.dueDate,
    required this.collateral,
    required this.details,
  });

  @override
  List<Object> get props =>
      [memberId, borrowDate, dueDate, collateral, details];
}

class CreatedBorrowingEntity extends Equatable {
  final String id;
  final String memberId;
  final DateTime borrowDate;
  final DateTime dueDate;
  final String collateral;
  final String status;
  final List<String> bookIds;

  const CreatedBorrowingEntity({
    required this.id,
    required this.memberId,
    required this.borrowDate,
    required this.dueDate,
    required this.collateral,
    required this.status,
    required this.bookIds,
  });

  @override
  List<Object> get props =>
      [id, memberId, borrowDate, dueDate, collateral, status, bookIds];
}
