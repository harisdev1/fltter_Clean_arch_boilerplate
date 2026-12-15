import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/env/env.dart';
import 'core/network/dio_client.dart';
import 'core/network/interceptors/http_inspector.dart';
import 'core/utils/app_logger.dart';
import 'core/utils/device_info_service.dart';

Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  getIt.registerSingleton(config);
  getIt.registerSingleton<DeviceDetails>(await DeviceInfoService().load());
  configureDependencies(config.flavor.name);

  final logger = getIt<AppLogger>();
  final previousErrorHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    if (kDebugMode) previousErrorHandler?.call(details);
    logger.warning('Flutter reported an uncaught framework error.');
  };

  HttpInspector? inspector;
  if (kDebugMode && !kIsWeb && getIt.isRegistered<HttpInspector>()) {
    inspector = getIt<HttpInspector>();
    getIt<DioClient>().attachInspector(inspector);
  }
  runApp(TasklineApp(showInspector: inspector?.show));
}
