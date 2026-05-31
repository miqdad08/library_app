import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  static String get baseUrl => dotenv.env['BASE_URL'] ?? 'http://localhost:8001/api/v1';

  //Endpoints
  static const String login = '/login';
  static const String refreshToken = '/refresh-token';

  static const String books = '/buku';
  static String bookDetail(dynamic id) => '/buku/$id';

  static const String borrowings = '/admin/peminjaman';
  static const String createBorrowing = '/admin/peminjaman/create';

  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String usernameKey = 'username';

  // Timeouts
  static const int connectTimeoutMs = 30000;
  static const int receiveTimeoutMs = 30000;
}
