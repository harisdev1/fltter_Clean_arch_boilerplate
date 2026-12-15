import 'package:alice/alice.dart';
import 'package:alice_dio/alice_dio_adapter.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../router/navigation_key.dart';

@Environment('staging')
@lazySingleton
class HttpInspector {
  final _adapter = AliceDioAdapter();
  late final _alice = Alice(
    configuration: AliceConfiguration(
      navigatorKey: rootNavigatorKey,
      showInspectorOnShake: false,
      showShareButton: false,
    ),
  )..addAdapter(_adapter);

  void attach(Dio dio) {
    _alice.setNavigatorKey(rootNavigatorKey);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_canInspect(options)) {
            _adapter.onRequest(options, handler);
          } else {
            handler.next(options);
          }
        },
        onResponse: (response, handler) {
          if (_canInspect(response.requestOptions)) {
            _adapter.onResponse(response, handler);
          } else {
            handler.next(response);
          }
        },
        onError: (error, handler) {
          if (_canInspect(error.requestOptions)) {
            _adapter.onError(error, handler);
          } else {
            handler.next(error);
          }
        },
      ),
    );
  }

  bool _canInspect(RequestOptions options) =>
      options.extra['inspect'] == true &&
      options.extra['public'] == true &&
      !options.headers.keys.any(
        (name) => const {
          'x-api-key',
          'authorization',
          'cookie',
        }.contains(name.toLowerCase()),
      );

  void show() => _alice.showInspector();
}
