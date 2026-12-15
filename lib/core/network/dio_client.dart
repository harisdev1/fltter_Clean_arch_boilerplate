import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../env/env.dart';
import '../storage/secure_storage.dart';
import '../utils/app_logger.dart';
import '../utils/device_info_service.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/device_info_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/http_inspector.dart';
import 'interceptors/logging_interceptor.dart';

@lazySingleton
class DioClient {
  DioClient(
    AppConfig config,
    SecureStorage storage,
    AppLogger logger,
    DeviceDetails device,
  ) : dio = Dio(
        BaseOptions(
          baseUrl: config.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          headers: {if (config.apiKey.isNotEmpty) 'X-API-Key': config.apiKey},
        ),
      ) {
    dio.interceptors.addAll([
      AuthInterceptor(storage, logger),
      DeviceInfoInterceptor(device),
      ErrorInterceptor(),
    ]);
    if (kDebugMode && config.flavor == Flavor.staging) {
      dio.interceptors.add(createLoggingInterceptor());
    }
  }

  final Dio dio;

  void attachInspector(HttpInspector inspector) => inspector.attach(dio);
}
