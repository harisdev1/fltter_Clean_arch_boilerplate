import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

import '../env/env.dart';

@lazySingleton
class AppLogger {
  AppLogger(AppConfig config)
    : _logger = Logger(
        level: config.flavor == Flavor.prod && kReleaseMode
            ? Level.off
            : Level.warning,
      );

  final Logger _logger;
  void warning(String message) => _logger.w(message);
}
