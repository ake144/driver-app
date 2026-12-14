import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

final logger = Logger();

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logger.i('➤ REQUEST: ${options.method} ${options.path}');
    logger.i('Parameters: ${options.queryParameters}');
    final safeHeaders = Map<String, dynamic>.from(options.headers)
      ..remove('Authorization');
    logger.i('Headers: $safeHeaders');
    if (options.data != null && options.path != 'users/login') {
      logger.i('Data: ${options.data}');
    }
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    logger.i(
        '✓ RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
    logger.i('Data: ${response.data}');
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger
        .e('✗ ERROR: ${err.requestOptions.method} ${err.requestOptions.path}');
    logger.e('Status: ${err.response?.statusCode}');
    logger.e('Error: ${err.error}');
    logger.e('Message: ${err.message}');
    return super.onError(err, handler);
  }
}

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Token will be added by the auth controller if user is logged in
    return super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Handle unauthorized - redirect to login
      logger.w('⚠ Unauthorized access - redirecting to login');
    }
    return super.onError(err, handler);
  }
}
