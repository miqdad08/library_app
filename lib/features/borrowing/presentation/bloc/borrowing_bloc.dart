import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/borrowing_entity.dart';
import '../../domain/entities/create_borrowing_entity.dart';
import '../../domain/usecases/create_borrowing_use_case.dart';
import '../../domain/usecases/get_borrowing_usecase.dart';

part 'borrowing_event.dart';

part 'borrowing_state.dart';

class BorrowingBloc extends Bloc<BorrowingEvent, BorrowingState> {
  final GetBorrowingUseCase _getBorrowingUseCase;
  final CreateBorrowingUseCase _createBorrowing;

  BorrowingBloc({
    required GetBorrowingUseCase getBorrowingUseCase,
    required CreateBorrowingUseCase createBorrowingUseCase,
  }) : _getBorrowingUseCase = getBorrowingUseCase,
       _createBorrowing = createBorrowingUseCase,
       super(const BorrowingInitial()) {
    on<FetchAllBorrowing>(_onFetchAllBorrowing);
    on<SubmitBorrowing>(_onSubmitBorrowing);
  }

  Future<void> _onFetchAllBorrowing(
    FetchAllBorrowing event,
    Emitter<BorrowingState> emit,
  ) async {
    emit(const BorrowingLoading());

    final result = await _getBorrowingUseCase(const NoParams());

    result.fold(
      (failure) {
        final isUnauthorized = failure is UnauthorizedFailure;
        emit(
          BorrowingError(
            message: failure.message,
            isUnauthorized: isUnauthorized,
          ),
        );
      },
      (data) {
        final totalTerlambat = data.where((p) => p.isTerlambat).length;
        final totalAktif = data
            .where((p) => !p.isSudahKembali && !p.isTerlambat)
            .length;
        emit(
          BorrowingLoaded(
            peminjaman: data,
            totalTerlambat: totalTerlambat,
            totalAktif: totalAktif,
          ),
        );
      },
    );
  }

  Future<void> _onSubmitBorrowing(
    SubmitBorrowing event,
    Emitter<BorrowingState> emit,
  ) async {
    emit(const BorrowingLoading());

    final result = await _createBorrowing(
      CreateBorrowingParams(
        memberId: event.memberId,
        borrowDate: event.borrowDate,
        dueDate: event.dueDate,
        collateral: event.collateral,
        bookIds: event.bookIds,
      ),
    );

    result.fold(
      (failure) {
        final isUnauthorized = failure is UnauthorizedFailure;
        emit(
          BorrowingError(
            message: failure.message,
            isUnauthorized: isUnauthorized,
          ),
        );
      },
      (data) {
        emit(CreateBorrowingSuccess(result: data));
      },
    );
  }
}
