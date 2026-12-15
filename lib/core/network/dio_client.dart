import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../env/env.dart';
import '../error/exceptions.dart';
import '../storage/secure_storage.dart';
import '../utils/app_logger.dart';
import '../utils/device_info_service.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/device_info_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/http_inspector.dart';
import 'interceptors/logging_interceptor.dart';
import 'request_metadata.dart';

enum HttpMethod { get, post, put, patch, delete }

@lazySingleton
class DioClient {
  DioClient(
    AppConfig config,
    SecureStorage storage,
    AppLogger logger,
    DeviceDetails device,
  ) : _dio = Dio(
        BaseOptions(
          baseUrl: config.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          followRedirects: false,
          headers: {
            'Accept': Headers.jsonContentType,
            if (config.apiKey.isNotEmpty) 'X-API-Key': config.apiKey,
          },
        ),
      ) {
    _dio.interceptors.addAll([
      AuthInterceptor(storage, logger),
      DeviceInfoInterceptor(device),
      ErrorInterceptor(),
    ]);
    if (kDebugMode && config.flavor == Flavor.staging) {
      _dio.interceptors.add(createLoggingInterceptor());
    }
  }

  final Dio _dio;

  /// Sends a request through the shared interceptors and decodes its payload.
  /// Feature datasources provide paths, DTOs and endpoint-specific status rules.
  Future<T> request<T>({
    required HttpMethod method,
    required String path,
    required T Function(Object? json) decode,
    Map<String, Object?>? body,
    Map<String, Object?>? queryParameters,
    bool requiresAuth = true,
    bool inspect = false,
    CancelToken? cancelToken,
    DataException? Function(int statusCode)? mapStatusError,
  }) async {
    final endpoint = Uri.tryParse(path);
    if (endpoint == null ||
        !path.startsWith('/') ||
        endpoint.hasAuthority ||
        endpoint.hasQuery ||
        endpoint.hasFragment ||
        path.contains(r'\')) {
      throw const UnexpectedException();
    }
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(
          method: method.name.toUpperCase(),
          contentType: body == null ? null : Headers.jsonContentType,
          extra: {
            RequestMetadata.publicRequest: !requiresAuth,
            RequestMetadata.inspect: inspect,
          },
        ),
      );
      return decode(response.data);
    } on FormatException {
      throw const ServerException();
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      final endpointError = status == null
          ? null
          : mapStatusError?.call(status);
      if (endpointError != null) throw endpointError;

      final cause = error.error;
      throw cause is DataException ? cause : const UnexpectedException();
    }
  }

  void attachInspector(HttpInspector inspector) => inspector.attach(_dio);

  @visibleForTesting
  set httpClientAdapter(HttpClientAdapter adapter) {
    _dio.httpClientAdapter.close(force: true);
    _dio.httpClientAdapter = adapter;
  }

  @disposeMethod
  void close() => _dio.close(force: true);
}
