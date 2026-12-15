import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceDetails {
  const DeviceDetails({required this.platform, this.model});
  final String platform;
  final String? model;
}

class DeviceInfoService {
  Future<DeviceDetails> load() async {
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    try {
      final data = (await DeviceInfoPlugin().deviceInfo).data;
      final model = data['model'];
      return DeviceDetails(
        platform: platform,
        model: model is String ? model : null,
      );
    } on Exception {
      return DeviceDetails(platform: platform, model: null);
    }
  }
}
