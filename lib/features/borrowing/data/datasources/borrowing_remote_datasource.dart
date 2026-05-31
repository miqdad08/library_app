import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/create_borrowing_entity.dart';
import '../models/borrowing_model.dart';
import '../models/create_borrowing_model.dart';

abstract class BorrowingRemoteDataSource {
  Future<List<BorrowingModel>> getAllBorrowing();

  Future<CreatedBorrowingModel> createBorrowing(CreateBorrowingEntity request);
}

class BorrowingRemoteDataSourceImpl implements BorrowingRemoteDataSource {
  final Dio _dio;

  BorrowingRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<BorrowingModel>> getAllBorrowing() async {
    try {
      final res = await _dio.get(ApiConstants.borrowings);

      final rawList = res.data is List
          ? res.data as List
          : (res.data?['data'] as List? ?? const []);

      return rawList
          .map((e) => BorrowingModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const UnauthorizedException(
          message: 'Sesi telah berakhir. Silahkan login kembali.',
        );
      }
      throw ServerException(
        message:
            e.response?.data?['msg'] ?? e.message ?? 'Terjadi kesalahan server',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<CreatedBorrowingModel> createBorrowing(
    CreateBorrowingEntity request,
  ) async {
    try {
      final payload = CreateBorrowingRequestModel.fromEntity(request).toJson();
      final res = await _dio.post(ApiConstants.createBorrowing, data: payload);
      final resData = res.data as Map<String, dynamic>;

      if (resData['error'] as bool? ?? false) {
        throw ServerException(
          message: resData['msg'] ?? 'Failed to create borrowing',
          statusCode: res.statusCode,
        );
      }

      return CreatedBorrowingModel.fromJson(resData);

    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const UnauthorizedException(
          message: 'Session expired. Please log in again.',
        );
      }
      throw ServerException(
        message:
            e.response?.data?['msg'] ??
            e.message ??
            'Failed to create borrowing',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
