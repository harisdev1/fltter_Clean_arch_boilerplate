import 'package:dio/dio.dart';

import '../../utils/device_info_service.dart';

class DeviceInfoInterceptor extends Interceptor {
  DeviceInfoInterceptor(this._details);
  final DeviceDetails _details;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-Client-Platform'] = _details.platform;
    if (_details.model case final model?) {
      options.headers['X-Device-Model'] = model;
    }
    handler.next(options);
  }
}
