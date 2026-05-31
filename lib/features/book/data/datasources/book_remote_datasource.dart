import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/book_model.dart';

abstract class BookRemoteDataSource {
  Future<List<BookModel>> getAllBooks();

  Future<BookModel> getBookDetail(String id);
}

class BookRemoteDataSourceImpl implements BookRemoteDataSource {
  final Dio _dio;

  BookRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<List<BookModel>> getAllBooks() async {
    try {
      final res = await _dio.get(ApiConstants.books);
      final rawList = res.data is List
          ? res.data as List
          : (res.data?['data'] as List? ?? const []);

      return rawList
          .map((e) => BookModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['msg'] ?? e.message ?? 'Terjadi kesalahan',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<BookModel> getBookDetail(String id) async {
    try {
      final res = await _dio.get(ApiConstants.bookDetail(id));

      if (res.data is! Map<String, dynamic>) {
        throw const ServerException(message: 'Format respons tidak valid');
      }

      final dataField = res.data['data'];
      final bookJson = (dataField is Map<String, dynamic>)
          ? dataField
          : res.data as Map<String, dynamic>;

      return BookModel.fromJson(bookJson);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const ServerException(
          message: 'Buku tidak ditemukan',
          statusCode: 404,
        );
      }
      throw ServerException(
        message: e.response?.data?['msg'] ?? e.message ?? 'Terjadi kesalahan',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
