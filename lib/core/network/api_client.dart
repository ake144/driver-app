import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import '../../config/app_config.dart';
import 'interceptors.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();

  late dio.Dio _dio;

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    _dio = dio.Dio(
      dio.BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: AppConfig.connectionTimeout,
        receiveTimeout: AppConfig.apiTimeout,
        sendTimeout: AppConfig.apiTimeout,
        contentType: dio.Headers.jsonContentType,
        responseType: dio.ResponseType.json,
        followRedirects: true,
        maxRedirects: 5,
      ),
    );

    // Add interceptors
    _dio.interceptors.add(LoggingInterceptor());
    _dio.interceptors.add(AuthInterceptor());
  }

  dio.Dio get dioInstance => _dio;

  // GET Request
  Future<dio.Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // POST Request
  Future<dio.Response> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // PUT Request
  Future<dio.Response> put(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // DELETE Request
  Future<dio.Response> delete(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // PATCH Request
  Future<dio.Response> patch(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dio.Options? options,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on dio.DioException catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // Error handling
  void _handleError(dio.DioException error) {
    switch (error.type) {
      case dio.DioExceptionType.connectionTimeout:
        Get.showSnackbar(const GetSnackBar(
          message: 'Connection timeout. Please try again.',
          duration: Duration(seconds: 3),
        ));
        break;
      case dio.DioExceptionType.receiveTimeout:
        Get.showSnackbar(const GetSnackBar(
          message: 'Request timeout. Please try again.',
          duration: Duration(seconds: 3),
        ));
        break;
      case dio.DioExceptionType.badResponse:
        _handleResponseError(error.response?.statusCode);
        break;
      case dio.DioExceptionType.cancel:
        break;
      case dio.DioExceptionType.unknown:
        Get.showSnackbar(const GetSnackBar(
          message: 'An error occurred. Please try again.',
          duration: Duration(seconds: 3),
        ));
        break;
      default:
        break;
    }
  }

  void _handleResponseError(int? statusCode) {
    String message = 'An error occurred';
    switch (statusCode) {
      case 400:
        message = 'Bad request';
        break;
      case 401:
        message = 'Unauthorized. Please login again.';
        break;
      case 403:
        message = 'Forbidden';
        break;
      case 404:
        message = 'Not found';
        break;
      case 500:
        message = 'Server error. Please try again later.';
        break;
    }
    Get.showSnackbar(GetSnackBar(
      message: message,
      duration: const Duration(seconds: 3),
    ));
  }

  // Set authorization header
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // Remove authorization header
  void removeAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  /// Restores the persisted session before any protected request is made.
  Future<void> restoreAuthToken() async {
    final token = await AppConfig.getToken();
    if (token == null || token.isEmpty) {
      removeAuthToken();
      return;
    }
    setAuthToken(token);
  }
}
