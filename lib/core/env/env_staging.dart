import 'package:envied/envied.dart';
part 'env_staging.g.dart';

@Envied(path: '.env.staging', obfuscate: true)
abstract class StagingEnv {
  @EnviedField(varName: 'BASE_URL')
  static final String baseUrl = _StagingEnv.baseUrl;
  @EnviedField(varName: 'API_KEY', defaultValue: '')
  static final String apiKey = _StagingEnv.apiKey;
  @EnviedField(varName: 'DEMO_MODE', obfuscate: false)
  static const bool demoMode = _StagingEnv.demoMode;
}
