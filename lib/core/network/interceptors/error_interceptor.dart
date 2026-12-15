import 'package:dio/dio.dart';

import '../../error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final normalized = switch (err) {
      DioException(error: final DataException exception) => exception,
      DioException(response: Response(statusCode: 401)) =>
        const UnauthorizedException(),
      DioException(response: Response(statusCode: 422)) =>
        const InvalidCodeException(),
      DioException(
        type: DioExceptionType.connectionError ||
            DioExceptionType.connectionTimeout ||
            DioExceptionType.receiveTimeout ||
            DioExceptionType.sendTimeout ||
            DioExceptionType.badCertificate,
      ) =>
        const NetworkException(),
      DioException(type: DioExceptionType.badResponse) =>
        const ServerException(),
      _ => const UnexpectedException(),
    };
    handler.next(err.copyWith(error: normalized));
  }
}
