import 'package:dio/dio.dart';

import '../models/product.dart';
import '../models/user.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const _pageSize = 30;

  // Token lưu tạm trong bộ nhớ (tắt app là mất). Muốn giữ đăng nhập thì lưu
  // bằng flutter_secure_storage.
  static String? _accessToken;

  // Tạo Dio MỘT LẦN, cấu hình chung ở đây nên các hàm bên dưới chỉ cần
  // ghi đường dẫn ngắn như '/products' (không cần ghép baseUrl, timeout, header).
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  )..interceptors.add(
      // Interceptor chạy trước MỌI request: có token thì tự gắn vào header,
      // các hàm bên dưới không cần tự viết header Authorization nữa.
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );

  /// Chờ request, trả về JSON dạng Map. Mọi lỗi đều đổi thành ApiException
  /// để UI chỉ cần catch một loại lỗi.
  static Future<Map<String, dynamic>> _run(
    Future<Response<dynamic>> request,
    String fallbackError,
  ) async {
    try {
      final res = await request;
      final data = res.data; // dio đã tự jsonDecode sẵn
      if (data is! Map<String, dynamic>) throw ApiException(fallbackError);
      return data;  
    } on DioException catch (e) {
      // dio tự ném DioException khi mất mạng, timeout, hoặc status 4xx/5xx
      throw _toApiException(e, fallbackError);
    }
  }

  static ApiException _toApiException(DioException e, String fallbackError) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Kết nối quá chậm, thử lại sau');
      case DioExceptionType.connectionError:
        return const ApiException(
          'Không thể kết nối. Kiểm tra mạng và thử lại.',
        );
      case DioExceptionType.badResponse:
        // Server trả 4xx/5xx: ưu tiên câu thông báo của server
        // (ví dụ "Invalid credentials")
        final body = e.response?.data;
        if (body is Map && body['message'] is String) {
          return ApiException(body['message'] as String);
        }
        return ApiException(fallbackError);
      default:
        return ApiException(fallbackError);
    }
  }

  /// POST /auth/login. Tài khoản thử: emilys / emilyspass
  static Future<User> login(String username, String password) async {
    final data = await _run(
      _dio.post(
        '/auth/login',
        // Truyền Map thẳng, dio tự jsonEncode
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 60,
        },
      ),
      'Đăng nhập thất bại',
    );
    _accessToken = data['accessToken'] as String;
    return User.fromJson(data);
  }

  /// GET /auth/me (cần token, interceptor đã tự gắn)
  static Future<User> getCurrentUser() async {
    if (_accessToken == null) throw const ApiException('Bạn chưa đăng nhập');

    final data = await _run(
      _dio.get('/auth/me'),
      'Không lấy được thông tin tài khoản',
    );
    return User.fromJson(data);
  }

  /// GET /products hoặc /products/search?q=...
  static Future<List<Product>> getProducts({
    String query = '',
    int skip = 0, // dùng khi làm phân trang
  }) async {
    final q = query.trim();

    final data = await _run(
      _dio.get(
        q.isEmpty ? '/products' : '/products/search',
        // dio tự ghép thành ?limit=30&skip=0&q=... và tự mã hóa ký tự đặc biệt
        queryParameters: {
          'limit': _pageSize,
          'skip': skip,
          if (q.isNotEmpty) 'q': q,
        },
      ),
      'Không tải được danh sách sản phẩm',
    );
    return (data['products'] as List)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static void logout() => _accessToken = null;
}