import 'package:dio/dio.dart';

abstract final class RequestMetadata {
  static const publicRequest = 'public';
  static const inspect = 'inspect';

  static bool isPublic(RequestOptions options) =>
      options.extra[publicRequest] == true;

  static bool canInspect(RequestOptions options) =>
      isPublic(options) &&
      options.extra[inspect] == true &&
      options.queryParameters.isEmpty &&
      !options.headers.keys.any(
        (name) => const {
          'x-api-key',
          'authorization',
          'cookie',
        }.contains(name.toLowerCase()),
      );
}
