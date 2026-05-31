part of 'borrowing_bloc.dart';

abstract class BorrowingState extends Equatable {
  const BorrowingState();

  @override
  List<Object?> get props => [];
}

class BorrowingInitial extends BorrowingState {
  const BorrowingInitial();
}

class BorrowingLoading extends BorrowingState {
  const BorrowingLoading();
}

class BorrowingLoaded extends BorrowingState {
  final List<BorrowingEntity> peminjaman;
  final int totalTerlambat;
  final int totalAktif;

  const BorrowingLoaded({
    required this.peminjaman,
    required this.totalTerlambat,
    required this.totalAktif,
  });

  @override
  List<Object?> get props => [peminjaman, totalTerlambat, totalAktif];
}

class BorrowingError extends BorrowingState {
  final String message;
  final bool isUnauthorized;

  const BorrowingError({required this.message, this.isUnauthorized = false});

  @override
  List<Object?> get props => [message, isUnauthorized];
}



final class CreateBorrowingLoading extends BorrowingState {
  const CreateBorrowingLoading();
}

final class CreateBorrowingSuccess extends BorrowingState {
  final CreatedBorrowingEntity result;
  const CreateBorrowingSuccess({required this.result});

  @override
  List<Object?> get props => [result];
}

final class CreateBorrowingError extends BorrowingState {
  final String message;
  final bool isUnauthorized;

  const CreateBorrowingError({
    required this.message,
    this.isUnauthorized = false,
  });

  @override
  List<Object?> get props => [message, isUnauthorized];
}
