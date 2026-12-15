import 'package:dio/dio.dart';

import '../../error/exceptions.dart';
import '../../storage/secure_storage.dart';
import '../../utils/app_logger.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage, this._logger);
  final SecureStorage _storage;
  final AppLogger _logger;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      if (options.extra['public'] != true) {
        final token = await _storage.readToken();
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    } on Exception {
      handler.reject(
        DioException(requestOptions: options, error: const CacheException()),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        err.requestOptions.extra['public'] != true) {
      try {
        final token = await _storage.readToken();
        if (token != null &&
            err.requestOptions.headers['Authorization'] == 'Bearer $token') {
          await _storage.clearToken();
        }
      } on Exception {
        _logger.warning('Could not clear an expired session.');
      }
    }
    handler.next(err);
  }
}
