import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import '../env/env.dart';
import '../utils/device_info_service.dart';
import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit(ignoreUnregisteredTypes: [AppConfig, DeviceDetails])
void configureDependencies(String env) => getIt.init(environment: env);
